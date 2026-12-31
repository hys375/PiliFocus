import 'package:PiliFocus/utils/login_utils.dart';
import 'package:PiliFocus/utils/accounts.dart';
import 'package:PiliFocus/common/widgets/image_viewer/gallery_viewer.dart';
import 'package:PiliFocus/common/widgets/image_viewer/hero_dialog_route.dart';
import 'package:PiliFocus/common/widgets/modal_bottom_sheet_layout.dart';
import 'package:PiliFocus/grpc/im.dart';
import 'package:PiliFocus/http/loading_state.dart';
import 'package:PiliFocus/http/search.dart';
import 'package:PiliFocus/models/common/image_preview_type.dart';
import 'package:PiliFocus/models/common/video/video_type.dart';
import 'package:PiliFocus/models/dynamics/result.dart';
import 'package:PiliFocus/models_new/pgc/pgc_info_model/episode.dart';
import 'package:PiliFocus/models_new/video/video_detail/dimension.dart';
import 'package:PiliFocus/pages/common/common_intro_controller.dart';
import 'package:PiliFocus/pages/common/publish/publish_route.dart';
import 'package:PiliFocus/pages/contact/view.dart';
import 'package:PiliFocus/pages/article/view.dart';
import 'package:PiliFocus/pages/dynamics_detail/view.dart';
import 'package:PiliFocus/pages/fav_panel/view.dart';
import 'package:PiliFocus/pages/share/view.dart';
import 'package:PiliFocus/pages/video/widgets/video_bottom_sheet_layout.dart';
import 'package:PiliFocus/utils/android/android_helper.dart';
import 'package:PiliFocus/utils/app_scheme.dart';
import 'package:PiliFocus/utils/extension/get_ext.dart';
import 'package:PiliFocus/utils/global_data.dart';
import 'package:PiliFocus/utils/id_utils.dart';
import 'package:PiliFocus/utils/platform_utils.dart';
import 'package:PiliFocus/utils/reply_scheme_helper.dart';
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:PiliFocus/utils/utils.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

abstract final class PageUtils {
  static RelativeRect menuPosition(Offset offset) {
    return .fromLTRB(offset.dx, offset.dy, offset.dx, 0);
  }

  static Future<void> imageView({
    int initialPage = 0,
    required List<SourceModel> imgList,
    int? quality,
    ValueChanged<int>? onPageChanged,
    String tag = '',
  }) {
    return Get.key.currentState!.push<void>(
      HeroDialogRoute(
        pageBuilder: (context, animation, secondaryAnimation) => GalleryViewer(
          sources: imgList,
          initIndex: initialPage,
          quality: quality ?? GlobalData().imgQuality,
          onPageChanged: onPageChanged,
          tag: tag,
        ),
      ),
    );
  }

  static Future<void> pmShare(
    BuildContext context, {
    required Map content,
  }) async {
    if (!Pref.focusMessages) {
      SmartDialog.showToast('已关闭消息');
      return;
    }

    List<UserModel> userList = <UserModel>[];

    final res = await ImGrpc.shareList(size: 5);
    if (res case Success(:final response)) {
      if (response.sessionList.isNotEmpty) {
        userList.addAll(
          response.sessionList.map<UserModel>(
            (item) => UserModel(
              mid: item.talkerId.toInt(),
              name: item.talkerUname,
              avatar: item.talkerIcon,
            ),
          ),
        );
      }
    }

    if (userList.isEmpty && context.mounted) {
      final UserModel? userModel = await Navigator.of(context).push(
        GetPageRoute(page: () => const ContactPage()),
      );
      if (userModel != null) {
        userList.add(userModel);
      }
    }

    if (context.mounted) {
      showModalBottomSheet(
        context: context,
        builder: (context) => SharePanel(
          content: content,
          userList: userList,
        ),
        useSafeArea: true,
        enableDrag: false,
        isScrollControlled: true,
      );
    }
  }

  static Future<void> pushDynFromId({
    String? id,
    Object? rid,
    bool off = false,
    Object? type,
    int? rootRpId,
    int? secondRpId,
  }) async {
    PiliScheme.discoveryClosed();
  }

  static void showFavBottomSheet({
    required BuildContext context,
    required FavMixin ctr,
  }) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(),
      builder: (BuildContext context) {
        final maxChildSize =
            PlatformUtils.isMobile && !MediaQuery.isPortraitOf(context)
            ? 1.0
            : 0.7;
        final child = DraggableScrollableSheet(
          minChildSize: 0,
          maxChildSize: 1,
          snap: true,
          expand: false,
          snapSizes: [maxChildSize],
          initialChildSize: maxChildSize,
          builder: (BuildContext context, ScrollController scrollController) {
            return FavPanel(
              ctr: ctr,
              scrollController: scrollController,
            );
          },
        );
        return ModalBottomSheetLayout.width(child: child);
      },
    );
  }

  static void reportVideo(Object aid) {
    Get.toNamed(
      '/webview',
      parameters: {'url': 'https://www.bilibili.com/appeal/?avid=$aid'},
    );
  }

  static bool _fitsInAndroidRequirements(int width, int height) {
    final aspectRatio = width / height;
    const min = 1 / 2.39;
    const max = 2.39;
    return (min <= aspectRatio) && (aspectRatio <= max);
  }

  static void enterPip({
    int? width,
    int? height,
    bool autoEnter = false,
    required bool isLive,
    required bool isPlaying,
  }) {
    if (width != null &&
        height != null &&
        !_fitsInAndroidRequirements(width, height)) {
      if (height > width) {
        width = 9;
        height = 16;
      } else {
        width = 16;
        height = 9;
      }
    }
    PiliAndroidHelper.enterPip(
      width ?? 16,
      height ?? 9,
      autoEnter: autoEnter,
      isLive: isLive,
      isPlaying: isPlaying,
    );
  }

  static final spacePosts = Expando<int>();

  static Future<void> pushDynDetail(
    DynamicItemModel item, {
    bool isPush = false,
    bool viewComment = false,
  }) async {
    final mid = spacePosts[item];
    if (!Pref.focusDynamics ||
        mid == null ||
        mid != item.modules.moduleAuthor?.mid) {
      PiliScheme.discoveryClosed();
      return;
    }
    if (!isPush && !viewComment) {
      final major = item.modules.moduleDynamic?.major;
      if (major?.archive?.bvid case final bvid?) {
        await PiliScheme.videoPush(null, bvid);
        return;
      }
      if (major?.ugcSeason?.aid case final aid?) {
        await PiliScheme.videoPush(aid, null);
        return;
      }
      if (major?.pgc?.epid case final ep?) {
        viewPgc(epId: ep);
        return;
      }
    }
    if (item.basic?.commentType == 12 || item.type == 'DYNAMIC_TYPE_ARTICLE') {
      ArticlePage.toArticlePage(
        id: item.idStr,
        type: .opus,
        viewComment: viewComment,
      );
      return;
    }
    Get.to(
      () => const DynamicDetailPage(),
      arguments: {'item': item, 'viewComment': viewComment},
    );
  }

  static void inAppWebview(
    String url, {
    bool off = false,
  }) {
    if (PiliScheme.blockDiscovery(Uri.tryParse(url))) return;
    if (Pref.openInBrowser) {
      launchURL(url);
    } else {
      Get.offOrToNamed(
        '/webview',
        parameters: {'url': url},
        arguments: const {'inApp': true},
        off: off,
      );
    }
  }

  static Uri supportUrl(int mid) => Uri.https(
    'member.bilibili.com',
    '/mall/upower-pay',
    {'mid': mid.toString(), 'oid': mid.toString()},
  );

  static Future<void> supportCreator(int mid) async {
    if (mid <= 0) return;
    final account = Accounts.main;
    if (!account.isLogin) {
      Get.toNamed('/loginPage');
      return;
    }
    try {
      await LoginUtils.setWebCookie(account);
      if (!account.isLogin || account.mid != Accounts.main.mid) return;
      Get.toNamed(
        '/webview',
        parameters: {'url': supportUrl(mid).toString()},
        arguments: const {'inApp': true},
      );
    } catch (_) {
      SmartDialog.showToast('无法同步登录状态，请重新登录后重试');
    }
  }

  static Future<void> launchURL(
    String url, {
    LaunchMode mode = LaunchMode.externalApplication,
  }) async {
    try {
      final uri = Uri.parse(url);
      if (PiliScheme.blockDiscovery(uri)) return;
      if (!await launchUrl(uri, mode: mode)) {
        SmartDialog.showToast('Could not launch $url');
      }
    } catch (e) {
      SmartDialog.showToast(e.toString());
    }
  }

  static Future<void> handleWebview(
    String url, {
    bool inApp = false,
    Map? parameters,
  }) async {
    if (!inApp && Pref.openInBrowser) {
      if (!await PiliScheme.routePushFromUrl(url, selfHandle: true)) {
        launchURL(url);
      }
    } else {
      PiliScheme.routePushFromUrl(url, parameters: parameters);
    }
  }

  static Future<void>? showVideoBottomSheet(
    BuildContext context, {
    required Widget child,
    double padding = 0,
    double maxWidth = 500,
  }) {
    if (!context.mounted) {
      return null;
    }
    return Get.key.currentState!.push(
      PublishRoute(
        pageBuilder: (_, _, _) => SafeArea(
          child: VideoSheetLayout(
            maxWidth: maxWidth,
            padding: padding,
            child: child,
          ),
        ),
        transitionDuration: const Duration(milliseconds: 350),
        transitionBuilder: (context, animation, secondaryAnimation, child) {
          final begin = MediaQuery.isPortraitOf(context)
              ? const Offset(0.0, 1.0)
              : const Offset(1.0, 0.0);
          return SlideTransition(
            position: animation.drive(
              Tween<Offset>(
                begin: begin,
                end: Offset.zero,
              ).chain(CurveTween(curve: Curves.easeInOut)),
            ),
            child: child,
          );
        },
        settings: RouteSettings(arguments: Get.arguments),
      ),
    );
  }

  static void toLiveRoom(
    int? roomId, {
    bool off = false,
  }) {
    PiliScheme.discoveryClosed();
  }

  static Future<void>? toVideoPage({
    VideoType videoType = VideoType.ugc,
    int? aid,
    String? bvid,
    required int cid,
    int? seasonId,
    int? epId,
    int? pgcType,
    String? cover,
    String? title,
    int? progress, // milliseconds
    Map? extraArguments,
    bool off = false,
    required Dimension? dimension,
    int? rootRpId,
    int? secondRpId,
  }) {
    final arguments = {
      'aid': aid ?? IdUtils.bv2av(bvid!),
      'bvid': bvid ?? IdUtils.av2bv(aid!),
      'cid': cid,
      'seasonId': ?seasonId,
      'epId': ?epId,
      'pgcType': ?pgcType,
      'cover': ?cover,
      'title': ?title,
      'progress': ?progress,
      'videoType': videoType,
      'dimension': ?dimension,
      'heroTag': Utils.makeHeroTag(cid),
      rootRpIdKey: ?rootRpId,
      secondRpIdKey: ?secondRpId,
      ...?extraArguments,
    };
    return PageUtils.toDupNamed('/videoV', arguments: arguments, off: off);
  }

  static final _pgcRegex = RegExp(r'(ep|ss)(\d+)');
  static bool viewPgcFromUri(
    String uri, {
    bool isPgc = true,
    int? progress, // milliseconds
    int? aid,
    bool off = false,
    bool viewLater = false,
  }) {
    RegExpMatch? match = _pgcRegex.firstMatch(uri);
    if (match != null) {
      bool isSeason = match.group(1) == 'ss';
      String id = match.group(2)!;
      if (isPgc) {
        viewPgc(
          seasonId: isSeason ? id : null,
          epId: isSeason ? null : .parse(id),
          progress: progress,
          off: off,
          viewLater: viewLater,
        );
      } else {
        viewPugv(
          seasonId: isSeason ? id : null,
          epId: isSeason ? null : .parse(id),
          aid: aid,
          progress: progress,
          off: off,
          viewLater: viewLater,
        );
      }
      return true;
    }
    return false;
  }

  static EpisodeItem findEpisode(
    List<EpisodeItem> episodes, {
    dynamic epId,
    bool isPgc = true,
  }) {
    // epId episode -> progress episode -> first episode
    EpisodeItem? episode;
    if (epId != null) {
      epId = epId.toString();
      episode = episodes.firstWhereOrNull(
        (item) => (isPgc ? item.epId : item.id).toString() == epId,
      );
    }
    return episode ?? episodes.first;
  }

  static Future<void> viewPgc({
    Object? seasonId,
    int? epId,
    int? progress, // milliseconds
    bool off = false,
    bool viewLater = false,
  }) async {
    try {
      SmartDialog.showLoading(msg: '资源获取中');
      final res = await SearchHttp.pgcInfo(seasonId: seasonId, epId: epId);
      SmartDialog.dismiss();
      if (res case Success(:final response)) {
        final (EpisodeItem? episode, int? sectionIndex) = response.findEpisode(
          epId,
        );

        if (episode != null) {
          toVideoPage(
            videoType: .pgc,
            bvid: episode.bvid!,
            cid: episode.cid!,
            seasonId: response.seasonId!,
            epId: episode.epId!,
            cover: episode.cover,
            title: episode.title,
            progress: progress,
            dimension: episode.dimension,
            extraArguments: {
              'pgcItem': response,
              if (viewLater) 'viewLater': true,
              'sectionIndex': ?sectionIndex,
            },
            off: off,
          );
        } else {
          SmartDialog.showToast('剧集为空');
        }
      } else {
        res.toast();
      }
    } catch (e) {
      SmartDialog.dismiss();
      SmartDialog.showToast('$e');
      if (kDebugMode) debugPrint('$e');
    }
  }

  static Future<void> viewPugv({
    Object? seasonId,
    int? epId,
    int? aid,
    int? progress, // milliseconds
    bool off = false,
    bool viewLater = false,
  }) async {
    try {
      SmartDialog.showLoading(msg: '资源获取中');
      final res = await SearchHttp.pugvInfo(seasonId: seasonId, epId: epId);
      SmartDialog.dismiss();
      if (res case Success(:final response)) {
        final episodes = response.episodes;
        if (episodes != null && episodes.isNotEmpty) {
          EpisodeItem? episode;
          if (aid != null) {
            episode = episodes.firstWhereOrNull((e) => e.aid == aid);
          } else {
            epId ??= response.userStatus?.progress?.lastEpId;
            if (epId != null) {
              episode = episodes.firstWhereOrNull((e) => e.id == epId);
            }
          }
          episode ??= episodes.first;

          toVideoPage(
            videoType: .pugv,
            aid: episode.aid!,
            cid: episode.cid!,
            seasonId: response.seasonId!,
            epId: episode.id!,
            cover: episode.cover,
            progress: progress,
            dimension: episode.dimension,
            extraArguments: {
              'pgcItem': response,
              if (viewLater) 'viewLater': true,
            },
            off: off,
          );
        } else {
          SmartDialog.showToast('资源加载失败');
        }
      } else {
        res.toast();
      }
    } catch (e) {
      SmartDialog.dismiss();
      SmartDialog.showToast(e.toString());
    }
  }

  @pragma('vm:prefer-inline')
  static Future<T?>? toDupNamed<T>(
    String page, {
    dynamic arguments,
    Map<String, String>? parameters,
    bool off = false,
  }) => Get.offOrToNamed(
    page,
    arguments: arguments,
    parameters: parameters,
    preventDuplicates: false,
    off: off,
  );
}
