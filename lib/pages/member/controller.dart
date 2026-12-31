import 'package:PiliFocus/http/loading_state.dart';
import 'package:PiliFocus/http/member.dart';
import 'package:PiliFocus/http/user.dart';
import 'package:PiliFocus/http/video.dart';
import 'package:PiliFocus/models_new/space/space/data.dart';
import 'package:PiliFocus/models_new/space/space/setting.dart';
import 'package:PiliFocus/models_new/space/space/tab2.dart';
import 'package:PiliFocus/pages/common/common_data_controller.dart';
import 'package:PiliFocus/utils/accounts.dart';
import 'package:PiliFocus/utils/extension/nested_scroll_ext.dart';
import 'package:PiliFocus/utils/request_utils.dart';
import 'package:PiliFocus/utils/share_utils.dart';
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart'
    show ExtendedNestedScrollViewState;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MemberController extends CommonDataController<SpaceData, SpaceData?>
    with GetTickerProviderStateMixin {
  MemberController({required this.mid});
  int mid;
  String? username;
  String? userAvatar;

  late final account = Accounts.main;

  int? silence;

  int? isFollowed; // 被关注
  RxInt relation = 0.obs;
  bool get isFollow {
    final relation = this.relation.value;
    return relation != 0 && relation != 128 && relation != -1;
  }

  SpaceSetting? spaceSetting;
  List<SpaceTab2>? tab2;
  late List<Tab> tabs;
  TabController? tabController;
  RxInt contributeInitialIndex = 0.obs;

  bool? hasSeasonOrSeries;

  final fromViewAid = Get.parameters['from_view_aid'];

  final nestedKey = GlobalKey<ExtendedNestedScrollViewState>();

  @override
  void onInit() {
    super.onInit();
    queryData();
  }

  @override
  bool customHandleResponse(bool isRefresh, Success<SpaceData> response) {
    final data = response.response;
    final card = data.card;
    username = card?.name ?? '';
    userAvatar = card?.face;

    isFollowed = card?.relation?.isFollowed;

    switch (data.relation) {
      case -1:
        relation.value = 128;
      case -999:
        if (data.guestRelation == -1) {
          relation.value = -1;
        }
      default:
        relation.value = card?.relation?.isFollow == 1
            ? data.relSpecial == 1
                  ? -10
                  : card?.relation?.status ?? 2
            : data.relation ?? 0;
    }
    silence = card?.silence;
    hasSeasonOrSeries =
        (data.ugcSeason?.count ?? 0) > 0 ||
        data.series?.item?.isNotEmpty == true;
    _setVideoTabs(data.tab2, hasHome: data.hasItem == true);
    if (mid == account.mid) {
      spaceSetting = data.setting;
    }
    loadingState.value = response;
    return true;
  }

  // Never trust the server's default tab or restore a legacy feed on error.
  static List<SpaceTab2> videoTabs(List<SpaceTab2>? source) {
    final items = source
        ?.where((tab) => tab.param == 'contribute')
        .firstOrNull
        ?.items;
    final videos = [
      for (final item in items ?? const <SpaceTab2Item>[])
        if (const {
          'video',
          'charging_video',
          'season_video',
          'series',
        }.contains(item.param))
          item,
    ];
    final videoIndex = videos.indexWhere((item) => item.param == 'video');
    final main = videoIndex < 0
        ? const SpaceTab2Item(title: '视频', param: 'video')
        : videos.removeAt(videoIndex);
    videos.insert(0, main);
    return [SpaceTab2(title: '投稿', param: 'contribute', items: videos)];
  }

  static List<SpaceTab2> spaceTabs(
    List<SpaceTab2>? source, {
    required bool hasHome,
  }) {
    final contributions = videoTabs(source).single;
    final available = {
      for (final item in source ?? const <SpaceTab2>[]) item.param: item,
    };
    contributions.items!.removeWhere(
      (e) => switch (e.param) {
        'video' => !Pref.focusSpaceVideo,
        'charging_video' => !Pref.focusSpacePaid,
        'series' || 'season_video' => !Pref.focusSpaceSeries,
        _ => true,
      },
    );
    for (final e in available['contribute']?.items ?? const <SpaceTab2Item>[]) {
      if (switch (e.param) {
        'comic' => Pref.focusSpaceComic,
        'audio' => Pref.focusSpaceAudio,
        'article' => Pref.focusSpaceArticle,
        'opus' => Pref.focusSpaceOpus,
        _ => false,
      })
        contributions.items!.add(e);
    }
    return [
      if (Pref.focusHome && hasHome && available.containsKey('home'))
        const SpaceTab2(title: '主页', param: 'home'),
      if (Pref.focusDynamics && available.containsKey('dynamic'))
        const SpaceTab2(title: '动态', param: 'dynamic'),
      contributions,
      if (Pref.focusCourses && available.containsKey('cheese'))
        available['cheese']!,
      if (Pref.focusFavorites && available.containsKey('favorite'))
        available['favorite']!,
      if (Pref.focusBangumi && available.containsKey('bangumi'))
        available['bangumi']!,
      if (Pref.focusSpaceShop && available.containsKey('shop'))
        const SpaceTab2(title: '小店', param: 'shop'),
    ];
  }

  static int initialSpaceIndex(List<SpaceTab2> tabs) =>
      tabs.indexWhere((tab) => tab.param == 'contribute');

  void _setVideoTabs(List<SpaceTab2>? source, {bool hasHome = false}) {
    tab2 = spaceTabs(source, hasHome: hasHome);
    tabs = [for (final tab in tab2!) Tab(text: tab.title ?? tab.param ?? "")];
    tabController?.dispose();
    tabController = TabController(
      vsync: this,
      length: tabs.length,
      initialIndex: initialSpaceIndex(tab2!),
    );
  }

  @override
  bool handleError(String? errMsg) {
    _setVideoTabs(null);
    username = errMsg;
    loadingState.value = const Success(null);
    return true;
  }

  @override
  Future<LoadingState<SpaceData>> customGetData() => MemberHttp.space(
    mid: mid,
    fromViewAid: fromViewAid,
  );

  void blockUser(BuildContext context) {
    if (!account.isLogin) {
      Pref.setBlackMid(mid);
      SmartDialog.showToast('屏蔽成功');
      return;
    }
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('提示'),
        content: Text(relation.value != 128 ? '确定拉黑UP主?' : '从黑名单移除UP主'),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              Pref.setBlackMid(mid);
            },
            child: const Text('本地屏蔽'),
          ),
          TextButton(
            onPressed: Get.back,
            child: Text(
              '取消',
              style: TextStyle(color: Theme.of(context).colorScheme.outline),
            ),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              _onBlock();
            },
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }

  void shareUser() {
    ShareUtils.shareText('https://space.bilibili.com/$mid');
  }

  Future<void> _onBlock() async {
    final isBlocked = relation.value == 128;
    final res = await VideoHttp.relationMod(
      mid: mid,
      act: isBlocked ? 6 : 5,
      reSrc: 11,
    );
    if (res.isSuccess) {
      relation.value = isBlocked ? 0 : 128;
    }
  }

  void onFollow(BuildContext context) {
    if (mid == account.mid) {
      Get.toNamed('/editProfile');
    } else if (relation.value == 128) {
      _onBlock();
    } else {
      if (!account.isLogin) {
        SmartDialog.showToast('账号未登录');
        return;
      }
      RequestUtils.actionRelationMod(
        context: context,
        mid: mid,
        isFollow: isFollow,
        afterMod: (attribute) => relation.value = attribute,
      );
    }
  }

  @override
  void onClose() {
    tabController?.dispose();
    super.onClose();
  }

  Future<void> onRemoveFan() async {
    final res = await VideoHttp.relationMod(mid: mid, act: 7, reSrc: 11);
    if (res.isSuccess) {
      isFollowed = null;
      if (relation.value == 4) {
        relation.value = 2;
      }
      SmartDialog.showToast('移除成功');
    } else {
      res.toast();
    }
  }

  void onTapTab(int value) {
    if (tabController?.indexIsChanging == false) {
      nestedKey.currentState?.animToTop();
    }
  }

  Future<void> vipExpAdd() async {
    final res = await UserHttp.vipExpAdd();
    if (res.isSuccess) {
      SmartDialog.showToast('领取成功');
    } else {
      res.toast();
    }
  }
}
