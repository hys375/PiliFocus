import 'package:PiliFocus/pages/live_room/live_events.dart';

import 'dart:async' show Timer, StreamSubscription;
import 'dart:convert' show jsonDecode;
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:PiliFocus/common/widgets/dialog/report.dart';
import 'package:PiliFocus/common/widgets/flutter/text_field/controller.dart';
import 'package:PiliFocus/http/constants.dart';
import 'package:PiliFocus/http/live.dart';
import 'package:PiliFocus/http/loading_state.dart';
import 'package:PiliFocus/http/video.dart';
import 'package:PiliFocus/models/common/super_chat_type.dart';
import 'package:PiliFocus/models/common/video/base_quality.dart';
import 'package:PiliFocus/models/model_owner.dart';
import 'package:PiliFocus/models_new/live/live_danmaku/danmaku_msg.dart';
import 'package:PiliFocus/models_new/live/live_danmaku/live_emote.dart';
import 'package:PiliFocus/models_new/live/live_dm_info/data.dart';
import 'package:PiliFocus/models_new/live/live_info_by_user/medal.dart';
import 'package:PiliFocus/models_new/live/live_medal_wall/uinfo_medal.dart';
import 'package:PiliFocus/models_new/live/live_room_info_h5/data.dart';
import 'package:PiliFocus/models_new/live/live_room_play_info/codec.dart';
import 'package:PiliFocus/models_new/live/live_room_play_info/stream.dart';
import 'package:PiliFocus/models_new/live/live_superchat/item.dart';
import 'package:PiliFocus/models_new/live/live_trace/data.dart';
import 'package:PiliFocus/pages/common/publish/publish_route.dart';
import 'package:PiliFocus/pages/danmaku/danmaku_model.dart';
import 'package:PiliFocus/pages/fans_medal/controller.dart';
import 'package:PiliFocus/pages/live_room/send_danmaku/view.dart';
import 'package:PiliFocus/plugin/pl_player/controller.dart';
import 'package:PiliFocus/plugin/pl_player/models/data_source.dart';
import 'package:PiliFocus/plugin/pl_player/utils/danmaku_options.dart';
import 'package:PiliFocus/services/logger.dart' show logger;
import 'package:PiliFocus/services/service_locator.dart';
import 'package:PiliFocus/tcp/live.dart';
import 'package:PiliFocus/utils/accounts.dart';
import 'package:PiliFocus/utils/accounts/account.dart';
import 'package:PiliFocus/utils/android/bindings.g.dart';
import 'package:PiliFocus/utils/connectivity_utils.dart';
import 'package:PiliFocus/utils/danmaku_utils.dart';
import 'package:PiliFocus/utils/duration_utils.dart';
import 'package:PiliFocus/utils/extension/get_ext.dart';
import 'package:PiliFocus/utils/extension/iterable_ext.dart';
import 'package:PiliFocus/utils/extension/rx_ext.dart';
import 'package:PiliFocus/utils/global_data.dart';
import 'package:PiliFocus/utils/num_utils.dart';
import 'package:PiliFocus/utils/platform_utils.dart';
import 'package:PiliFocus/utils/storage.dart';
import 'package:PiliFocus/utils/storage_key.dart';
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:PiliFocus/utils/theme_utils.dart';
import 'package:PiliFocus/utils/utils.dart';
import 'package:PiliFocus/utils/video_utils.dart';
import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:collection/collection.dart';
import 'package:easy_debounce/easy_throttle.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kReleaseMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

part 'package:PiliFocus/pages/live_room/controller_mixin/block.dart';
part 'package:PiliFocus/pages/live_room/controller_mixin/data.dart';
part 'package:PiliFocus/pages/live_room/controller_mixin/dm.dart';
part 'package:PiliFocus/pages/live_room/controller_mixin/dm_stream.dart';
part 'package:PiliFocus/pages/live_room/controller_mixin/dm_trim.dart';
part 'package:PiliFocus/pages/live_room/controller_mixin/like.dart';
part 'package:PiliFocus/pages/live_room/controller_mixin/medal.dart';
part 'package:PiliFocus/pages/live_room/controller_mixin/sc.dart';
part 'package:PiliFocus/pages/live_room/controller_mixin/size.dart';
part 'package:PiliFocus/pages/live_room/controller_mixin/time.dart';
part 'package:PiliFocus/pages/live_room/controller_mixin/trace.dart';

const int _kMaxChatCount = 500;
const int _kTrimCount = _kMaxChatCount + 50;
const int _kSafeTrimIndex = 200;

class LiveRoomController extends GetxController
    with
        _LiveDataMixin,
        _LiveSCMixin,
        _LiveTimeMixin,
        _LiveTraceMixin,
        _LiveMedalMixin,
        _LiveBlockMixin,
        _LiveDMMixin,
        _LiveDMTrimMixin,
        _LiveDMStreamMixin,
        _LiveSizeMixin,
        _LiveLikeMixin {
  LiveRoomController(this.heroTag, this.roomId);
  final String heroTag;

  @override
  int roomId;
  @override
  final plPlayerController = PlPlayerController.getInstance(isLive: true);

  void startService({bool startTrace = true, bool startDM = true}) {
    if (!Pref.focusLive || isClosed) return;
    _startLiveTimeTimer();
    if (startTrace) _startLiveTraceTimer();
    if (startDM) startLiveMsgStream();
  }

  void stopService({bool stopTrace = true, bool stopDM = true}) {
    _stopLiveTimeTimer();
    if (stopTrace) _stopLiveTraceTimer();
    if (stopDM) stopLiveMsgStream();
  }

  @override
  void onInit() {
    super.onInit();
    Future.wait(
      [queryLiveUrl(autoFullScreenFlag: true), queryLiveInfoH5()],
    ).whenComplete(_initLiveTraceIfNeeded);
    if (heartbeat.isLogin && !Pref.historyPause) {
      VideoHttp.roomEntryAction(roomId: roomId);
    }
  }

  Timer? _retry;
  Timer? _startup;
  final _tried = <String>{};
  void _retryStream(String source) {
    if (isClosed ||
        source != videoUrl ||
        !Pref.focusLive ||
        _retry?.isActive == true)
      return;
    _retry = Timer(const Duration(milliseconds: 700), () {
      if (isClosed ||
          !Pref.focusLive ||
          !plPlayerController.isLive ||
          source != videoUrl ||
          plPlayerController.dataSource.videoSource != source)
        return;
      _startup?.cancel();
      if (_tried.length < 3) {
        for (final (si, st) in stream.indexed) {
          for (final (fi, f) in st.format.indexed) {
            for (final (ci, c) in f.codec.indexed) {
              for (var i = 0; i < c.urlInfo.length; i++) {
                final url = VideoUtils.getLiveCdnUrl(c, index: i);
                if (_tried.contains(url)) continue;
                initLiveUrl(
                  streamIndex: si,
                  formatIndex: fi,
                  codecIndex: ci,
                  liveUrlIndex: i,
                  retrying: true,
                );
                return;
              }
            }
          }
        }
      }
      SmartDialog.showToast('直播线路不可用，请刷新或手动换源');
    });
  }

  Future<void>? playerInit({
    bool autoplay = true,
    bool autoFullScreenFlag = false,
  }) {
    if (!Pref.focusLive || isClosed || videoUrl == null) {
      return null;
    }
    _retry?.cancel();
    _startup?.cancel();
    plPlayerController.onLiveFailure = _retryStream;
    final source = videoUrl!;
    if (autoplay && !plPlayerController.onlyPlayAudio.value) {
      _startup = Timer(const Duration(seconds: 12), () {
        if ((plPlayerController.videoPlayerController?.state.width ?? 0) == 0)
          _retryStream(source);
      });
    }
    return plPlayerController.setDataSource(
      NetworkSource(videoSource: videoUrl!, audioSource: null),
      isLive: true,
      autoplay: autoplay,
      isVertical: isVertical.value,
      autoFullScreenFlag: autoFullScreenFlag,
    );
  }

  Future<void> queryLiveUrl({bool autoFullScreenFlag = false}) async {
    if (!Pref.focusLive || isClosed) return;
    currentQn.value ??= .fromCode(
      await ConnectivityUtils.isWiFi
          ? Pref.liveQuality
          : Pref.liveQualityCellular,
    );
    final res = await LiveHttp.liveRoomInfo(
      roomId: roomId,
      qn: currentQn.value!.code,
      onlyAudio: plPlayerController.onlyPlayAudio.value,
    );
    if (!Pref.focusLive || isClosed) return;
    if (res case Success(:final response)) {
      if (response.liveStatus != 1) {
        _showDialog('当前直播间未开播');
        return;
      }
      final playurl = response.playurlInfo?.playurl;
      if (playurl == null) {
        _showDialog('无法获取播放地址');
        return;
      }

      // uid
      ruid = response.uid;

      // roomId
      if (response.roomId case final roomId?) {
        this.roomId = roomId;
      }

      // live time
      liveTime.value = response.liveTime;
      _startLiveTimeTimer();

      isVertical.value = response.isPortrait ?? false;
      stream = playurl.stream;
      _initStreamIndex();
      await Future.wait([
        ?initLiveUrl(
          streamIndex: streamIndex,
          formatIndex: formatIndex,
          codecIndex: codecIndex,
          liveUrlIndex: liveUrlIndex,
        ),
        if (!isLoaded.value && isMainLogin) _fetchBlockRules(),
      ]);
      if (!isClosed && Pref.focusLive) isLoaded.value = true;
    } else {
      _showDialog(res.toString());
    }
  }

  late List<Stream> stream;
  int streamIndex = 0;
  int formatIndex = 0;
  int codecIndex = 0;
  int liveUrlIndex = 0;

  void _initStreamIndex() {
    final pref = Pref.liveStream;
    if (pref != null) {
      try {
        final String protocolName = pref[0];
        final String formatName = pref[1];
        final String codecName = pref[2];
        for (var (i, s) in stream.indexed) {
          if (s.protocolName == protocolName) {
            streamIndex = i;
            for (var (j, f) in s.format.indexed) {
              if (f.formatName == formatName) {
                formatIndex = j;
                for (var (k, c) in f.codec.indexed) {
                  if (c.codecName == codecName) {
                    codecIndex = k;
                    return;
                  }
                }
              }
            }
          }
        }
      } catch (_) {}
    }
  }

  Future<void>? initLiveUrl({
    int streamIndex = 0,
    int formatIndex = 0,
    int codecIndex = 0,
    int liveUrlIndex = 0,
    bool retrying = false,
  }) {
    if (!Pref.focusLive || isClosed) return null;
    this.streamIndex = streamIndex;
    this.formatIndex = formatIndex;
    this.codecIndex = codecIndex;
    this.liveUrlIndex = liveUrlIndex;

    final CodecItem item = stream
        .getOrFirst(streamIndex)
        .format
        .getOrFirst(formatIndex)
        .codec
        .getOrFirst(codecIndex);
    if (item.urlInfo.isEmpty) {
      SmartDialog.showToast('暂无可用线路');
      return null;
    }
    if (liveUrlIndex >= item.urlInfo.length)
      this.liveUrlIndex = liveUrlIndex = 0;
    acceptQnList = item.acceptQn;
    // 以服务端返回的码率为准
    currentQn.value = item.currentQn;
    videoUrl = VideoUtils.getLiveCdnUrl(item, index: liveUrlIndex);
    if (!retrying) _tried.clear();
    _tried.add(videoUrl!);
    return playerInit()?.whenComplete(() {
      if (!isClosed) _startSizeSub();
    });
  }

  Future<void> queryLiveInfoH5() async {
    final res = await LiveHttp.liveRoomInfoH5(roomId: roomId);
    if (!Pref.focusLive || isClosed) return;
    if (res case Success(:final response)) {
      roomInfoH5.value = response;
      title.value = response.roomInfo?.title ?? '';
      watchedShow.value = response.watchedShow?.textLarge;
      videoPlayerServiceHandler?.onVideoDetailChange(response, roomId, heroTag);
    } else {
      res.toast();
    }
  }

  void _showDialog(String title) {
    showDialog(
      context: Get.context!,
      builder: (_) => AlertDialog(
        title: Text(title),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text(
              '关闭',
              style: TextStyle(color: ThemeUtils.theme.colorScheme.outline),
            ),
          ),
          TextButton(
            onPressed: () {
              if (plPlayerController.isDesktopPip) {
                plPlayerController.exitDesktopPip();
              }
              Get
                ..back()
                ..back();
            },
            child: const Text('退出'),
          ),
        ],
      ),
    );
  }

  @override
  void onClose() {
    _retry?.cancel();
    _startup?.cancel();
    if (plPlayerController.onLiveFailure == _retryStream)
      plPlayerController.onLiveFailure = null;
    stopService();
    super.onClose();
  }

  // 修改画质
  Future<void>? changeQn(LiveQuality qn) {
    if (currentQn.value == qn) {
      return null;
    }
    currentQn.value = qn;
    return queryLiveUrl();
  }

  void toastNotLogin() {
    SmartDialog.showToast('账号未登录');
  }

  void onSendDanmaku([bool fromEmote = false]) {
    if (!Pref.focusDanmaku || !Pref.focusLive) return;
    if (kReleaseMode && !isMainLogin) {
      toastNotLogin();
      return;
    }
    getUserMedal();
    Get.key.currentState!.push(
      PublishRoute(
        barrierColor: Colors.transparent,
        pageBuilder: (context, animation, secondaryAnimation) {
          return Theme(
            data: ThemeUtils.darkTheme,
            child: LiveSendDmPanel(
              liveRoomController: this,
              items: savedDanmaku,
              autofocus: !fromEmote,
              panelType: fromEmote ? .emoji : .none,
              onSave: (msg) {
                if (msg.isEmpty) {
                  savedDanmaku?.clear();
                  savedDanmaku = null;
                } else {
                  savedDanmaku = msg.toList();
                }
              },
            ),
          );
        },
        transitionDuration: fromEmote
            ? const Duration(milliseconds: 400)
            : PlatformUtils.isDesktop
            ? const Duration(milliseconds: 350)
            : const Duration(milliseconds: 400),
      ),
    );
  }

  void onAtUser(DanmakuMsg item) {
    savedDanmaku = [
      RichTextItem.fromStart(
        '@${item.name} ',
        rawText: item.extra.mid.toString(),
        type: .at,
        id: item.extra.id.toString(),
      ),
    ];
    onSendDanmaku();
  }

  void reportSC(SuperChatItem item) {
    if (!isMainLogin) {
      toastNotLogin();
      return;
    }
    autoWrapReportDialog(
      Get.context!,
      ReportOptions.liveDanmakuReport,
      withContent: ReportOptions.liveDanmakuReportCheck,
      contentRequired: ReportOptions.liveDanmakuReportCheck,
      (reasonType, reasonDesc, banUid) {
        return LiveHttp.superChatReport(
          id: item.id,
          roomId: roomId,
          uid: item.uid,
          msg: item.message,
          reason: ReportOptions.liveDanmakuReport['']![reasonType]!,
          ts: item.ts,
          token: item.token,
        );
      },
    );
  }

  void toggleDanmaku() {
    if (!Pref.focusDanmaku || !Pref.focusLive) return;
    final newVal = !plPlayerController.enableShowLiveDanmaku.rawValue;
    plPlayerController.enableShowLiveDanmaku.value = newVal;
    if (!plPlayerController.tempPlayerConf) {
      GStorage.setting.put(
        SettingBoxKey.enableShowLiveDanmaku,
        newVal,
      );
    }
  }
}
