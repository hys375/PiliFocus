import 'package:PiliFocus/common/style.dart';
import 'package:PiliFocus/common/widgets/button/icon_button.dart';
import 'package:PiliFocus/common/widgets/gesture/tap_gesture_recognizer.dart';
import 'package:PiliFocus/common/widgets/modal_bottom_sheet_layout.dart';
import 'package:PiliFocus/http/live.dart';
import 'package:PiliFocus/models_new/live/live_medal_wall/data.dart';
import 'package:PiliFocus/models_new/space/space/reservation_card_list.dart';
import 'package:PiliFocus/pages/member/widget/medal_wall.dart';
import 'package:PiliFocus/pages/member/widget/reserve_button.dart';
import 'package:PiliFocus/pages/member_shop/view.dart';
import 'package:PiliFocus/utils/extension/context_ext.dart';
import 'package:PiliFocus/utils/num_utils.dart';
import 'package:PiliFocus/pages/fans_medal/view.dart';

import 'dart:io' show Platform;

import 'package:PiliFocus/common/widgets/button/style.dart';
import 'package:PiliFocus/common/widgets/dialog/report_member.dart';
import 'package:PiliFocus/common/widgets/dynamic_sliver_app_bar/dynamic_sliver_app_bar.dart';
import 'package:PiliFocus/common/widgets/loading_widget/loading_widget.dart';
import 'package:PiliFocus/common/widgets/scroll_behavior.dart';
import 'package:PiliFocus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliFocus/pages/member_cheese/view.dart';
import 'package:PiliFocus/pages/member_dynamics/view.dart';
import 'package:PiliFocus/pages/member_favorite/view.dart';
import 'package:PiliFocus/pages/member_home/view.dart';
import 'package:PiliFocus/pages/member_pgc/view.dart';
import 'package:PiliFocus/common/widgets/view_safe_area.dart';
import 'package:PiliFocus/http/loading_state.dart';
import 'package:PiliFocus/http/user.dart';
import 'package:PiliFocus/models_new/space/space/data.dart';
import 'package:PiliFocus/pages/coin_log/controller.dart';
import 'package:PiliFocus/pages/exp_log/controller.dart';
import 'package:PiliFocus/pages/log_table/view.dart';
import 'package:PiliFocus/pages/login_devices/view.dart';
import 'package:PiliFocus/pages/login_log/controller.dart';
import 'package:PiliFocus/pages/member/controller.dart';
import 'package:PiliFocus/pages/search_panel/live/lookup.dart';
import 'package:PiliFocus/pages/search_panel/live/player.dart';
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:PiliFocus/pages/member/widget/user_info_card.dart';
import 'package:PiliFocus/pages/member_contribute/controller.dart';
import 'package:PiliFocus/pages/member_contribute/view.dart';
import 'package:PiliFocus/pages/member_video_web/archive/view.dart';
import 'package:PiliFocus/pages/member_video_web/season_series/view.dart';
import 'package:PiliFocus/utils/android/android_helper.dart';
import 'package:PiliFocus/utils/cache_manager.dart';
import 'package:PiliFocus/utils/date_utils.dart';
import 'package:PiliFocus/utils/extension/string_ext.dart';
import 'package:PiliFocus/utils/page_utils.dart';
import 'package:PiliFocus/utils/platform_utils.dart';
import 'package:PiliFocus/utils/utils.dart';
import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MemberPage extends StatefulWidget {
  const MemberPage({super.key});

  @override
  State<MemberPage> createState() => _MemberPageState();
}

class _MemberPageState extends State<MemberPage> {
  late final int _mid;
  late final String _heroTag;
  late final MemberController _userController;
  PageController? _headerController;
  PageController getHeaderController() =>
      _headerController ??= PageController();

  late ColorScheme colorScheme;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    colorScheme = ColorScheme.of(context);
  }

  @override
  void initState() {
    super.initState();
    _mid = int.tryParse(Get.parameters['mid']!) ?? -1;
    _heroTag = Utils.makeHeroTag(_mid);
    _userController = Get.put(
      MemberController(mid: _mid),
      tag: _heroTag,
    );
  }

  @override
  void dispose() {
    _headerController?.dispose();
    _headerController = null;
    _cacheFollowTime = null;
    super.dispose();
  }

  double? _appBarHeight;
  void _layoutCallback(double height, double topPadding) {
    _appBarHeight = height;
  }

  List<Widget> _headerSliverBuilder(SpaceData? response) {
    if (response != null) {
      return [
        DynamicSliverAppBar.medium(
          actions: _actions(response),
          maxExtent: _appBarHeight,
          layoutCallback: _layoutCallback,
          title: Text(_userController.username ?? ''),
          flexibleSpace: Obx(
            () => UserInfoCard(
              isOwner: _userController.mid == _userController.account.mid,
              relation: _userController.relation.value,
              card: response.card!,
              live: Pref.focusSpaceLive ? response.live : null,
              liveBadge: Pref.focusSpaceLive && _mid > 0
                  ? _CreatorLiveButton(
                      mid: _mid,
                      name: _userController.username ?? '',
                      data: response,
                    )
                  : null,
              showLiveMedalWall: _showLiveMedalWall,
              hasMedal: Pref.focusSpaceMedal && response.medal == 1,
              images: response.images!,
              onFollow: () => _userController.onFollow(context),
              silence: _userController.silence,
              headerControllerBuilder: getHeaderController,
            ),
          ),
        ),
      ];
    }
    return [
      SliverAppBar(
        pinned: true,
        actions: _actions(response),
        title: GestureDetector(
          onTap: _userController.onReload,
          behavior: .opaque,
          child: Text(_userController.username ?? ''),
        ),
      ),
    ];
  }

  double _pinnedHeaderSliverHeightBuilder(double viewportDimension) {
    return kToolbarHeight + MediaQuery.viewPaddingOf(context).top;
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: colorScheme.surface,
      child: Obx(
        () => switch (_userController.loadingState.value) {
          Loading() => m3eLoading,
          Success(:final response) => ExtendedNestedScrollView(
            onlyOneScrollInBody: true,
            key: _userController.nestedKey,
            controller: _userController.scrollController,
            scrollBehavior: const NoOverscrollIndicator(),
            pinnedHeaderSliverHeightBuilder: _pinnedHeaderSliverHeightBuilder,
            headerSliverBuilder: (_, _) => _headerSliverBuilder(response),
            body: ViewSafeArea.horizontal(
              child: Column(
                children: [
                  if (_userController.tabs.length > 1)
                    TabBar(
                      controller: _userController.tabController,
                      tabs: _userController.tabs,
                      onTap: _userController.onTapTab,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      labelPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  Expanded(child: _buildBody),
                ],
              ),
            ),
          ),
          Error(:final errMsg) => scrollErrorWidget(
            errMsg: errMsg,
            onReload: _userController.onReload,
          ),
        },
      ),
    );
  }

  Widget _reserveBtn(List<ReservationCardItem> list) {
    return IconButton(
      tooltip: '预约',
      onPressed: () => _showReserveList(list),
      icon: ReserveButton(
        count: list.length,
        color: colorScheme.onSurfaceVariant,
        child: const Icon(Icons.notifications_none),
      ),
    );
  }

  void _showReserveList(List<ReservationCardItem> list) {
    showModalBottomSheet(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(),
      builder: (context) {
        final scheme = ColorScheme.of(context);
        final child = ViewSafeArea.bottom(
          minBottom: 30,
          child: Column(
            mainAxisSize: .min,
            children: [
              InkWell(
                onTap: Get.back,
                borderRadius: Style.bottomSheetRadius,
                child: SizedBox(
                  height: 35,
                  child: Center(
                    child: Container(
                      width: 32,
                      height: 3,
                      decoration: BoxDecoration(
                        color: scheme.outline,
                        borderRadius: const .all(.circular(1.5)),
                      ),
                    ),
                  ),
                ),
              ),
              ...list.map((e) {
                return Builder(
                  builder: (context) {
                    Widget trailing = FilledButton.tonal(
                      onPressed: () async {
                        final isFollow = e.isFollow;
                        final res = await UserHttp.spaceReserve(
                          sid: e.sid!,
                          isFollow: isFollow,
                        );
                        if (res.isSuccess) {
                          e
                            ..total += isFollow ? -1 : 1
                            ..isFollow = !isFollow;
                          // ignore: use_build_context_synchronously
                          context.refresh();
                        } else {
                          res.toast();
                        }
                      },
                      style: ButtonStyle(
                        tapTargetSize: .shrinkWrap,
                        visualDensity: const .new(horizontal: -2, vertical: -3),
                        padding: const WidgetStatePropertyAll(
                          .symmetric(horizontal: 10),
                        ),
                        shape: const WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: .all(.circular(6)),
                          ),
                        ),
                        overlayColor: e.isFollow
                            ? overlayColor(scheme.outline)
                            : null,
                        foregroundColor: e.isFollow
                            ? WidgetStatePropertyAll(scheme.outline)
                            : null,
                        backgroundColor: e.isFollow
                            ? WidgetStatePropertyAll(scheme.onInverseSurface)
                            : null,
                        minimumSize: const WidgetStatePropertyAll(Size(68, 40)),
                      ),
                      child: Text(
                        '${e.isFollow ? '已' : ''}预约',
                        style: const TextStyle(fontSize: 13),
                      ),
                    );
                    if (e.dynamicId?.isNotEmpty ?? false) {
                      trailing = Row(
                        spacing: 8,
                        mainAxisSize: .min,
                        children: [
                          iconButton(
                            tooltip: '预约动态',
                            size: 32,
                            iconSize: 20,
                            iconColor: scheme.outline,
                            icon: const Icon(Icons.open_in_browser),
                            onPressed: () => PageUtils.pushDynFromId(
                              id: e.dynamicId,
                            ),
                          ),
                          trailing,
                        ],
                      );
                    }
                    return ListTile(
                      dense: true,
                      title: Text(
                        e.name!,
                        style: const TextStyle(fontSize: 14),
                      ),
                      subtitle: Padding(
                        padding: const .only(top: 2.0),
                        child: Text.rich(
                          style: TextStyle(fontSize: 12, color: scheme.outline),
                          TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    '${e.descText1 == null ? '' : '${e.descText1}  '}'
                                    '${NumUtils.numFormat(e.total)}人预约',
                              ),
                              if (e.lotteryPrizeInfo case final lottery?) ...[
                                const TextSpan(text: '\n'),
                                WidgetSpan(
                                  alignment: .middle,
                                  child: Icon(
                                    size: 15,
                                    Icons.card_giftcard,
                                    color: scheme.primary,
                                  ),
                                ),
                                TextSpan(
                                  text: ' ${lottery.text}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: scheme.primary,
                                  ),
                                  recognizer:
                                      lottery.jumpUrl?.isNotEmpty == true
                                      ? (NoDeadlineTapGestureRecognizer()
                                          ..onTap = () => Get.toNamed(
                                            '/webview',
                                            parameters: {
                                              'url': lottery.jumpUrl!,
                                            },
                                          ))
                                      : null,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      trailing: trailing,
                    );
                  },
                );
              }),
            ],
          ),
        );
        return ModalBottomSheetLayout.width(child: child);
      },
    );
  }

  MedalWallData? _cacheMedalData;
  Future<void> _showLiveMedalWall() async {
    void onShow() {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => MedalWall(response: _cacheMedalData!),
      );
    }

    if (_cacheMedalData != null) {
      onShow();
      return;
    }
    SmartDialog.showLoading();
    final res = await LiveHttp.liveMedalWall(mid: _mid);
    SmartDialog.dismiss();
    if (res case Success(:final response)) {
      _cacheMedalData = response;
      onShow();
    } else {
      res.toast();
    }
  }

  List<Widget> _actions(SpaceData? data) => [
    if (Pref.focusSpaceReserve &&
        (data?.reservationCardList?.isNotEmpty ?? false))
      _reserveBtn(data!.reservationCardList!),
    if (_mid > 0 && _mid != _userController.account.mid)
      TextButton.icon(
        onPressed: () => PageUtils.supportCreator(_mid),
        icon: const Icon(Icons.bolt_rounded, size: 19),
        label: const Text('充电'),
      ),
    IconButton(
      tooltip: '搜索',
      onPressed: () => Get.toNamed(
        '/memberSearch?mid=$_mid&uname=${_userController.username}',
      ),
      icon: const Icon(Icons.search_outlined),
    ),
    PopupMenuButton(
      icon: const Icon(Icons.more_vert),
      itemBuilder: (_) => <PopupMenuEntry>[
        if (_userController.account.mid != _mid) ...[
          PopupMenuItem(
            onTap: () => _userController.blockUser(context),
            child: Row(
              spacing: 10,
              mainAxisSize: .min,
              children: [
                const Icon(Icons.block, size: 19),
                Text(
                  _userController.relation.value != 128 ? '加入黑名单' : '移除黑名单',
                ),
              ],
            ),
          ),
          if (_userController.account.isLogin &&
              _userController.isFollowed == 1)
            PopupMenuItem(
              onTap: _userController.onRemoveFan,
              child: const Row(
                spacing: 10,
                mainAxisSize: .min,
                children: [
                  Icon(Icons.remove_circle_outline_outlined, size: 19),
                  Text('移除粉丝'),
                ],
              ),
            ),
        ],
        PopupMenuItem(
          onTap: _userController.shareUser,
          child: Row(
            spacing: 10,
            mainAxisSize: .min,
            children: [
              const Icon(Icons.share_outlined, size: 19),
              Text(
                _userController.account.mid != _mid ? '分享UP主' : '分享我的主页',
              ),
            ],
          ),
        ),
        if (PlatformUtils.isMobile)
          PopupMenuItem(
            onTap: _createShortcut,
            child: const Row(
              spacing: 10,
              mainAxisSize: .min,
              children: [
                Icon(Icons.add_box_outlined, size: 19),
                Text('添加至桌面'),
              ],
            ),
          ),
        if (Get.isRegistered<MemberContributeCtr>(tag: _heroTag))
          PopupMenuItem(
            onTap: _toWebArchive,
            child: const Row(
              spacing: 10,
              mainAxisSize: .min,
              children: [
                Icon(Icons.extension_outlined, size: 19),
                Text('网页投稿'),
              ],
            ),
          ),
        if (_userController.account.isLogin)
          if (_userController.mid == _userController.account.mid) ...[
            if ((_userController
                        .loadingState
                        .value
                        .dataOrNull
                        ?.card
                        ?.vip
                        ?.status ??
                    0) >
                0)
              PopupMenuItem(
                onTap: _userController.vipExpAdd,
                child: const Row(
                  spacing: 10,
                  mainAxisSize: .min,
                  children: [
                    Icon(Icons.upcoming_outlined, size: 19),
                    Text('大会员经验'),
                  ],
                ),
              ),
            PopupMenuItem(
              onTap: () => Get.to(const LoginDevicesPage()),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.devices, size: 18),
                  SizedBox(width: 10),
                  Text('登录设备'),
                ],
              ),
            ),
            PopupMenuItem(
              onTap: () => Get.to(
                const LogPage(),
                arguments: LoginLogController(),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.login, size: 18),
                  SizedBox(width: 10),
                  Text('登录记录'),
                ],
              ),
            ),
            PopupMenuItem(
              onTap: () => Get.to(
                const LogPage(),
                arguments: CoinLogController(),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(FontAwesomeIcons.b, size: 16),
                  SizedBox(width: 10),
                  Text('硬币记录'),
                ],
              ),
            ),
            PopupMenuItem(
              onTap: () => Get.to(
                const LogPage(),
                arguments: ExpLogController(),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.linear_scale, size: 18),
                  SizedBox(width: 10),
                  Text('经验记录'),
                ],
              ),
            ),
            if (Pref.focusSpaceMedal)
              PopupMenuItem(
                onTap: () => Get.to(() => const FansMedalPage()),
                child: const Text('粉丝勋章'),
              ),
            PopupMenuItem(
              onTap: () => Get.toNamed('/spaceSetting'),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.settings_outlined, size: 19),
                  SizedBox(width: 10),
                  Text('空间设置'),
                ],
              ),
            ),
          ] else ...[
            if (_userController.isFollow)
              PopupMenuItem(
                onTap: _showFollowTime,
                child: const Row(
                  spacing: 10,
                  mainAxisSize: .min,
                  children: [
                    Icon(Icons.more_time_outlined, size: 19),
                    Text('关注时间'),
                  ],
                ),
              ),
            const PopupMenuDivider(),
            PopupMenuItem(
              onTap: () => showMemberReportDialog(
                context,
                name: _userController.username,
                mid: _mid,
              ),
              child: Row(
                spacing: 10,
                mainAxisSize: .min,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 19,
                    color: colorScheme.error,
                  ),
                  Text(
                    '举报',
                    style: TextStyle(color: colorScheme.error),
                  ),
                ],
              ),
            ),
          ],
      ],
    ),
    const SizedBox(width: 4),
  ];

  Widget get _buildBody => tabBarView(
    hitTestBehavior: .translucent,
    controller: _userController.tabController,
    children: _userController.tab2!.map((item) {
      return switch (item.param!) {
        'home' => MemberHome(heroTag: _heroTag),
        'dynamic' => MemberDynamicsPage(mid: _mid),
        'contribute' => Obx(
          () => MemberContribute(
            heroTag: _heroTag,
            initialIndex: _userController.contributeInitialIndex.value,
            mid: _mid,
          ),
        ),
        'bangumi' => MemberBangumi(
          heroTag: _heroTag,
          mid: _mid,
        ),
        'favorite' => MemberFavorite(
          heroTag: _heroTag,
          mid: _mid,
        ),
        'shop' => MemberShop(heroTag: _heroTag, mid: _mid),
        'cheese' => MemberCheese(
          heroTag: _heroTag,
          mid: _mid,
        ),
        _ => Center(child: Text(item.title ?? '')),
      };
    }).toList(),
  );

  String? _cacheFollowTime;
  Future<void> _showFollowTime() async {
    void onShow() {
      if (!mounted) return;
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(_userController.username ?? ''),
          content: Text(_cacheFollowTime!),
          actions: [
            TextButton(
              onPressed: Get.back,
              style: overlayStyle(ColorScheme.of(context).outline),
              child: const Text('取消'),
            ),
          ],
        ),
      );
    }

    if (_cacheFollowTime != null) {
      onShow();
      return;
    }
    final res = await UserHttp.userRelation(_mid);
    if (res case Success(:final response)) {
      if (response.mtime == null) return;
      _cacheFollowTime =
          '关注时间: ${DateFormatUtils.longFormatDs.format(
            DateTime.fromMillisecondsSinceEpoch(response.mtime! * 1000),
          )}';
      onShow();
    } else {
      res.toast();
    }
  }

  void _toWebArchive() {
    try {
      final ctr = Get.find<MemberContributeCtr>(tag: _heroTag);
      final item = ctr.items?[ctr.tabController?.index ?? 0];
      if (item != null) {
        final id = item.seasonId ?? item.seriesId;
        if (id != null) {
          MemberSSWeb.toMemberSSWeb(
            type: item.seasonId != null ? .season : .series,
            id: id,
            mid: _mid,
            name: _userController.username ?? '',
          );
          return;
        }
      }
      MemberVideoWeb.toMemberVideoWeb(
        mid: _mid,
        name: _userController.username ?? '',
      );
    } catch (e) {
      SmartDialog.showToast(e.toString());
    }
  }

  void _createShortcut() {
    if (Platform.isIOS) {
      PageUtils.launchURL(
        'https://www.bilibili.com/blackboard/disablelink/go-to-up-space.html?mid=$_mid',
      );
    } else if (Platform.isAndroid) {
      _createShortcutAndroid();
    }
  }

  Future<void> _createShortcutAndroid() async {
    try {
      SmartDialog.showLoading();
      final file = (await CacheManager.manager.getSingleFile(
        '${_userController.userAvatar!}@200w_200h.webp'.http2https,
      ));
      SmartDialog.dismiss();
      PiliAndroidHelper.createShortcut(
        _userController.mid.toString(),
        'bilibili://space/${_userController.mid}',
        _userController.username!,
        file.path,
      );
    } catch (e) {
      SmartDialog.showToast(e.toString());
    }
  }
}

class _CreatorLiveButton extends StatefulWidget {
  const _CreatorLiveButton({
    required this.mid,
    required this.name,
    required this.data,
  });
  final int mid;
  final String name;
  final SpaceData? data;
  @override
  State<_CreatorLiveButton> createState() => _CreatorLiveButtonState();
}

class _CreatorLiveButtonState extends State<_CreatorLiveButton> {
  Future<int?> _resolve() async {
    final live = widget.data?.live;
    if (live?.liveStatus == 1 && (live?.roomid ?? 0) > 0) return live!.roomid;
    if (live?.liveStatus != null) return null;
    return (await LiveMatch.byUid(widget.mid, fallback: false))?.roomId;
  }

  late Future<int?> _room = _resolve();

  @override
  void didUpdateWidget(_CreatorLiveButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mid != widget.mid || oldWidget.data != widget.data) {
      _room = _resolve();
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<int?>(
    future: _room,
    builder: (_, snapshot) {
      final room = snapshot.data;
      if (snapshot.connectionState != ConnectionState.done ||
          !Pref.focusLive ||
          room == null ||
          room <= 0) {
        return const SizedBox.shrink();
      }
      return Material(
        color: Theme.of(context).colorScheme.primary,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => SearchRoom.open(
            room,
            widget.name.isEmpty ? '直播间 $room' : widget.name,
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.graphic_eq, size: 12, color: Colors.white),
                Text(
                  '直播中',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
