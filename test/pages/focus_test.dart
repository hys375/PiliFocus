import 'package:PiliFocus/models_new/history/list.dart';
import 'package:PiliFocus/models/common/mine_tab_type.dart';
import 'package:PiliFocus/utils/accounts.dart';
import 'package:PiliFocus/pages/mine/view.dart';
import 'package:PiliFocus/http/loading_state.dart';
import 'package:extended_nested_scroll_view/extended_nested_scroll_view.dart';
import 'package:PiliFocus/pages/mine/controller.dart';
import 'package:PiliFocus/pages/live_room/widgets/live_room_layout.dart';
import 'package:PiliFocus/common/widgets/floating_navigation_bar.dart';
import 'package:PiliFocus/common/widgets/scaffold/mini_scaffold.dart';
import 'package:PiliFocus/common/widgets/scroll_behavior.dart';
import 'package:PiliFocus/pages/audio/audio_layout.dart';
import 'package:PiliFocus/pages/setting/models/extra_settings.dart';
import 'package:PiliFocus/pages/fav/video/folder_menu.dart';
import 'package:PiliFocus/models_new/fav/fav_folder/list.dart';
import 'package:PiliFocus/pages/live_room/live_events.dart';

import 'dart:io';

import 'package:PiliFocus/models/common/fav_type.dart';
import 'package:PiliFocus/models/common/nav_bar_config.dart';
import 'package:PiliFocus/models/user/info.dart';
import 'package:PiliFocus/models/common/search/search_type.dart';
import 'package:PiliFocus/models/search/result.dart';
import 'package:PiliFocus/pages/search/controller.dart';
import 'package:PiliFocus/pages/search_panel/controller.dart';
import 'package:PiliFocus/pages/search_result/controller.dart';
import 'package:PiliFocus/pages/search_panel/all/widgets/user.dart';
import 'package:PiliFocus/pages/search_panel/user/widgets/item.dart';
import 'package:PiliFocus/pages/search_panel/live/player.dart';
import 'package:PiliFocus/pages/search_panel/live/lookup.dart';
import 'package:PiliFocus/pages/follow/group_removal.dart';
import 'package:PiliFocus/pages/search_panel/live/view.dart';
import 'package:PiliFocus/utils/page_utils.dart';
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:PiliFocus/models_new/space/space/tab2.dart';
import 'package:PiliFocus/pages/fav/view.dart';
import 'package:PiliFocus/pages/home/view.dart';
import 'package:PiliFocus/pages/later/view.dart';
import 'package:PiliFocus/pages/main/controller.dart';
import 'package:PiliFocus/pages/main/library_tab.dart';
import 'package:PiliFocus/pages/member/controller.dart';
import 'package:PiliFocus/pages/member_search/view.dart';
import 'package:PiliFocus/pages/search/view.dart';
import 'package:PiliFocus/pages/setting/models/dm_settings.dart';
import 'package:PiliFocus/pages/setting/models/focus_settings.dart';
import 'package:PiliFocus/pages/setting/models/model.dart';
import 'package:PiliFocus/pages/setting/models/play_settings.dart';
import 'package:PiliFocus/pages/setting/models/reply_settings.dart';
import 'package:PiliFocus/router/app_pages.dart';
import 'package:PiliFocus/services/account_service.dart';
import 'package:PiliFocus/utils/app_scheme.dart';
import 'package:PiliFocus/utils/storage.dart';
import 'package:PiliFocus/utils/storage_key.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Directory dir;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('pilifocus-nav-');
    Hive.init(dir.path);
    GStorage.reply = null;
    Accounts.account = await Hive.openBox('account');
    GStorage.setting = await Hive.openBox('setting');
    GStorage.localCache = await Hive.openBox('localCache');
    GStorage.video = await Hive.openBox('video');
    GStorage.historyWord = await Hive.openBox('historyWord');
    GStorage.userInfo = await Hive.openBox<UserInfoData>('userInfo');
    await GStorage.setting.putAll({
      SettingBoxKey.autoUpdate: false,
      SettingBoxKey.navBarSort: [1, 0, 2, 99],
      SettingBoxKey.defaultHomePage: 1,
      SettingBoxKey.tabBarSort: [1, 2],
      SettingBoxKey.enableHotKey: true,
      SettingBoxKey.enableSearchRcmd: true,
      SettingBoxKey.enableSearchWord: true,
      SettingBoxKey.searchSuggestion: true,
      SettingBoxKey.checkDynamic: true,
      SettingBoxKey.memberTab: 2,
      SettingBoxKey.showMemberShop: true,
      SettingBoxKey.showRelatedVideo: true,
      SettingBoxKey.enableWordRe: true,
    });
    await GStorage.historyWord.put('cacheList', ['Flutter']);
  });

  tearDown(Get.reset);

  tearDownAll(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  testWidgets('wide audio layout keeps artwork above controls', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: AudioLayout(
          left: SizedBox.expand(key: ValueKey('art')),
          right: SizedBox(key: ValueKey('controls'), height: 125, width: 500),
        ),
      ),
    );
    expect(
      tester.getBottomLeft(find.byKey(const ValueKey('art'))).dy,
      lessThan(tester.getTopLeft(find.byKey(const ValueKey('controls'))).dy),
    );
    expect(tester.getCenter(find.byKey(const ValueKey('controls'))).dx, 400);
  });

  testWidgets('a side panel toggles and replacing it leaves no old entry', (
    tester,
  ) async {
    final key = GlobalKey<MiniScaffoldState>();
    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: MiniScaffold(key: key, body: const SizedBox.expand()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> toggle(String label) async {
      key.currentState!.togglePanel(
        label,
        (_) => SizedBox(height: 200, child: Text(label)),
      );
      await tester.pumpAndSettle();
    }

    await toggle('选集');
    expect(find.text('选集'), findsOneWidget);
    await toggle('选集');
    expect(find.text('选集'), findsNothing);
    await toggle('UP 主');
    await toggle('分段');
    expect(find.text('UP 主'), findsNothing);
    expect(find.text('分段'), findsOneWidget);
    await toggle('分段');
    expect(find.text('分段'), findsNothing);
    expect(Navigator.canPop(key.currentContext!), isFalse);
  });

  testWidgets(
    'end tabs pin the outside edge and compress only the inside edge',
    (tester) async {
      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: StatefulBuilder(
                builder: (_, update) => FloatingNavigationBar(
                  selectedIndex: selected,
                  onDestinationSelected: (next) =>
                      update(() => selected = next),
                  destinations: [
                    for (var i = 0; i < 4; i++)
                      FloatingNavigationDestination(
                        label: 'item$i',
                        icon: const Icon(Icons.star),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final pill = find.descendant(
        of: find.byType(FloatingNavigationBar),
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is ShapeDecoration &&
              (w.decoration as ShapeDecoration).shadows != null,
        ),
      );
      final start = tester.getRect(pill);
      final track = start.expandToInclude(
        start.shift(Offset(3 * start.width, 0)),
      );
      Future<void> tapEnd(int index, int frames) async {
        var landed = false;
        var minWidth = start.width;
        final outer = index == 0 ? track.left : track.right;
        await tester.tapAt(tester.getCenter(find.text('item$index').first));
        await tester.pump();
        for (var i = 0; i < frames; i++) {
          await tester.pump(const Duration(milliseconds: 8));
          final rect = tester.getRect(pill);
          expect(rect.left, greaterThanOrEqualTo(track.left - .01));
          expect(rect.right, lessThanOrEqualTo(track.right + .01));
          expect(rect.height, lessThanOrEqualTo(track.height + .01));
          final edge = index == 0 ? rect.left : rect.right;
          if ((edge - outer).abs() < .001) landed = true;
          if (landed) {
            expect(edge, closeTo(outer, .01));
            expect(rect.height, closeTo(start.height, .01));
            if (rect.width < minWidth) minWidth = rect.width;
          }
        }
        if (frames >= 80) {
          expect(landed, isTrue);
          expect(
            minWidth,
            inInclusiveRange(start.width * .89, start.width * .95),
          );
          expect(tester.getRect(pill).width, closeTo(start.width, .01));
        }
      }

      await tapEnd(0, 80); // Re-tap the current tab.
      await tapEnd(3, 80);
      await tapEnd(3, 80);
      expect(tester.getRect(pill).right, closeTo(track.right, .01));
      await tapEnd(0, 80);
      expect(tester.getRect(pill).left, closeTo(track.left, .01));
      await tester.tapAt(tester.getCenter(find.text('item1').first));
      await tester.pumpAndSettle();
      await tapEnd(0, 80);
      await tapEnd(3, 26); // Reverse at peak compression.
      await tapEnd(0, 80);
      await tapEnd(3, 12);
      await tapEnd(0, 80);
      await tester.pumpAndSettle();
      expect(tester.getRect(pill), start);
    },
  );

  testWidgets('floating navigation selects only on release and works on tap', (
    tester,
  ) async {
    var index = 0;
    var commits = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: Center(
            child: StatefulBuilder(
              builder: (context, set) => FloatingNavigationBar(
                selectedIndex: index,
                onDestinationSelected: (i) {
                  commits++;
                  set(() => index = i);
                },
                destinations: [
                  for (var i = 0; i < 4; i++)
                    FloatingNavigationDestination(
                      label: 'tab$i',
                      icon: const Icon(Icons.star),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final center = tester.getCenter(find.text('tab0').first);
    final width = tester.getCenter(find.text('tab1').first).dx - center.dx;
    Path selection() => tester
        .widgetList<ClipPath>(
          find.descendant(
            of: find.byType(FloatingNavigationBar),
            matching: find.byType(ClipPath),
          ),
        )
        .where((clip) => clip.clipper != null)
        .last
        .clipper!
        .getClip(Size(width * 4, 56));
    final edgeDrag = await tester.startGesture(
      center + Offset(width * .43, -12),
    );
    await tester.pumpAndSettle();
    final pressed = selection().getBounds();
    expect(pressed.width, closeTo(width * .88, .01));
    expect(
      selection().contains(pressed.topRight + const Offset(-2, 2)),
      isFalse,
    );
    await edgeDrag.moveBy(const Offset(4, 0));
    await tester.pump();
    expect(
      selection().getBounds().center.dx,
      closeTo(pressed.center.dx + 4, .01),
    );
    await edgeDrag.moveBy(const Offset(18, 0));
    await tester.pump();
    expect(
      selection().getBounds().center.dx,
      closeTo(pressed.center.dx + 22, .01),
    );
    expect(index, 0);
    await edgeDrag.cancel();
    await tester.pumpAndSettle();
    expect(index, 0);
    final nudge = await tester.startGesture(center + Offset(width * .42, 0));
    await nudge.moveBy(const Offset(9, 0));
    await nudge.up();
    await tester.pumpAndSettle();
    expect(commits, 0);
    await tester.tapAt(center);
    await tester.pumpAndSettle();
    expect(commits, 1);
    final gesture = await tester.startGesture(center);
    await gesture.moveBy(const Offset(25, 0));
    await tester.pump();
    final start = tester.getCenter(find.text('tab0').first);
    final end = tester.getCenter(find.text('tab1').first);
    await gesture.moveTo(Offset.lerp(start, end, .5)!);
    await tester.pump();
    final edge = selection().getBounds();
    expect(edge.center.dx, closeTo(width, .01));
    expect(edge.right, closeTo(width + edge.width / 2, .01));
    expect(index, 0);
    await gesture.moveTo(tester.getCenter(find.text('tab2').first));
    await tester.pump();
    expect(index, 0);
    await gesture.moveTo(tester.getCenter(find.text('tab3').first));
    await tester.pump();
    expect(index, 0);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(index, 3);
    await tester.tapAt(tester.getCenter(find.text('tab1').first));
    await tester.pumpAndSettle();
    expect(index, 1);
    final cancelled = await tester.startGesture(
      tester.getCenter(find.text('tab1').first),
    );
    await cancelled.moveTo(tester.getCenter(find.text('tab3').first));
    await cancelled.cancel();
    await tester.pumpAndSettle();
    expect(index, 1);
  });

  testWidgets('live player and toolbar share bounds across rotations', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const player = Key('player'),
        background = Key('background'),
        chat = Key('chat');
    Future<Rect> layout(
      Size size, {
      bool desktop = false,
      bool hidden = true,
      bool vertical = false,
      bool full = false,
    }) async {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        LiveRoomLayout(
          appBar: const SizedBox(),
          player: const SizedBox(key: player),
          chat: const SizedBox(key: chat),
          input: const SizedBox(),
          background: const SizedBox(key: background),
          padding: EdgeInsets.zero,
          hideChat: hidden,
          desktop: desktop,
          isVertical: vertical,
          isPortrait: size.height > size.width,
          isFullScreen: full,
        ),
      );
      if (!full) {
        expect(tester.getSize(find.byKey(background)), size);
        expect(tester.getSize(find.byKey(chat)).isEmpty, hidden);
      }
      return tester.getRect(find.byKey(player));
    }

    expect(
      await layout(const Size(384, 854)),
      const Rect.fromLTWH(0, 56, 384, 216),
    );
    expect(
      await layout(const Size(960, 1536)),
      const Rect.fromLTWH(0, 56, 960, 540),
    );
    expect(
      await layout(const Size(1536, 960)),
      const Rect.fromLTWH(0, 56, 1536, 904),
    );
    expect((await layout(const Size(1536, 960), hidden: false)).width, 1136);
    expect((await layout(const Size(960, 1536), hidden: false)).height, 540);
    expect((await layout(const Size(960, 1536), vertical: true)).height, 1480);
    expect(
      await layout(const Size(900, 1000), desktop: true),
      const Rect.fromLTWH(0, 56, 900, 944),
    );
    expect(
      await layout(const Size(1280, 720), full: true),
      const Rect.fromLTWH(0, 0, 1280, 720),
    );
  });
  testWidgets('horizontal shelf reserves space only for overflow', (
    tester,
  ) async {
    if (!Platform.isWindows) return;
    final ctr = ScrollController();
    Future<void> layout(int count) async {
      await tester.pumpWidget(
        MaterialApp(
          scrollBehavior: const CustomScrollBehavior(horizontal: true),
          home: Scaffold(
            body: SizedBox(
              height: 180,
              child: ListView.builder(
                controller: ctr,
                scrollDirection: Axis.horizontal,
                itemCount: count,
                itemExtent: 180,
                itemBuilder: (_, i) => Text('shelf$i'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await layout(12);
    expect(tester.getSize(find.text('shelf0')).height, 168);
    await tester.dragFrom(const Offset(30, 174), const Offset(210, 0));
    await tester.pumpAndSettle();
    expect(ctr.offset, greaterThan(300));
    await layout(2);
    expect(tester.getSize(find.text('shelf0')).height, 180);
    expect(
      tester.widget<Scrollbar>(find.byType(Scrollbar).first).thumbVisibility,
      false,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    ctr.dispose();
  });

  testWidgets('a nested profile shows one scrollbar below the pinned header', (
    tester,
  ) async {
    if (!Platform.isWindows) return;
    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const CustomScrollBehavior(),
        home: Scaffold(
          body: ExtendedNestedScrollView(
            onlyOneScrollInBody: true,
            scrollBehavior: const NoOverscrollIndicator(),
            headerSliverBuilder: (_, _) => [
              const SliverAppBar(pinned: true, expandedHeight: 170),
            ],
            body: ListView.builder(
              primary: true,
              itemCount: 150,
              itemExtent: 40,
              itemBuilder: (_, i) => Text('post$i'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bars = tester
        .widgetList<Scrollbar>(find.byType(Scrollbar))
        .where((bar) => bar.thumbVisibility == true);
    expect(bars, hasLength(1));
    expect(bars.single.controller!.position.viewportDimension, lessThan(600));
    expect(tester.getSize(find.text('post0')).width, 788);
    await tester.drag(find.text('post3'), const Offset(0, -270));
    await tester.pumpAndSettle();
    expect(bars.single.controller!.offset, greaterThan(0));
  });

  test('my library only provides favorites and viewing history', () {
    Get.put(AccountService());
    final mine = Get.put(MineController());
    expect(mine.favCtr, isNotNull);
    expect(mine.mineTabs, [MineTabType.favorite, MineTabType.history]);
    expect(mine.historyCtr, isNotNull);
    expect(mine.tabCtr().map((c) => c.scrollController).toSet(), hasLength(2));
    expect(
      creatorSettings.whereType<SwitchModel>().map((e) => e.title),
      isNot(contains(anyOf('充电入口和充电榜', '大航海'))),
    );
  });

  test('legacy profile selections cannot re-enable obsolete shelves', () async {
    await GStorage.setting.put(SettingBoxKey.mineTabs, [0, 1, 2, 3, 99]);
    expect(Pref.mineTabs, [MineTabType.favorite, MineTabType.history]);
    await GStorage.setting.delete(SettingBoxKey.mineTabs);
  });

  testWidgets('my page shows two shelves and opens full history', (
    tester,
  ) async {
    Get
      ..put(AccountService())
      ..put(MainController());
    final mine = Get.put(MineController());
    mine.favCtr!
      ..isEnd = true
      ..loadingState.value = Success([FavFolderInfo(title: 'Folder')]);
    mine.historyCtr!
      ..isEnd = true
      ..loadingState.value = Success([
        HistoryItemModel.fromJson({'title': 'Played video'}),
      ]);
    await tester.pumpWidget(
      GetMaterialApp(
        scrollBehavior: const CustomScrollBehavior(),
        getPages: [
          GetPage(
            name: '/history',
            page: () => const Scaffold(body: Text('Full history')),
          ),
        ],
        home: const Scaffold(body: MinePage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.arrow_forward_ios), findsNWidgets(2));
    expect(
      tester.getTopLeft(find.textContaining('Folder')).dy,
      lessThan(tester.getTopLeft(find.textContaining('Played video')).dy),
    );
    final history = find.byIcon(Icons.arrow_forward_ios).last;
    await tester.ensureVisible(history);
    await tester.tap(history);
    await tester.pumpAndSettle();
    expect(find.text('Full history'), findsOneWidget);
  });

  testWidgets('desktop scroll thumb is attached to its own vertical list', (
    tester,
  ) async {
    if (!Platform.isWindows) return;
    final ctr = ScrollController();
    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const CustomScrollBehavior(),
        home: Scaffold(
          body: ListView.builder(
            controller: ctr,
            itemExtent: 50,
            itemCount: 100,
            itemBuilder: (_, i) => Text('row$i'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bar = tester.widget<Scrollbar>(find.byType(Scrollbar).first);
    expect(bar.thumbVisibility, true);
    expect(bar.thickness, 6);
    expect(tester.getSize(find.text('row0')).width, 788);
    expect(bar.interactive, true);
    expect(bar.controller!.position, same(ctr.position));
    await tester.dragFrom(const Offset(794, 25), const Offset(0, 160));
    await tester.pumpAndSettle();
    expect(ctr.offset, greaterThan(200));
    await tester.pumpWidget(const SizedBox.shrink());
    ctr.dispose();
  });
  testWidgets('shared controllers keep independent draggable scrollbars', (
    tester,
  ) async {
    if (!Platform.isWindows) return;
    final shared = ScrollController();
    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const CustomScrollBehavior(),
        home: Scaffold(
          body: Row(
            children: [
              for (int i = 0; i < 2; i++)
                Expanded(
                  child: ListView.builder(
                    controller: shared,
                    itemCount: 100,
                    itemExtent: 50,
                    itemBuilder: (_, j) => Text('$i-$j'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bars = tester.widgetList<Scrollbar>(find.byType(Scrollbar)).toList();
    expect(bars, hasLength(2));
    expect(
      bars.every(
        (bar) => bar.thumbVisibility == true && bar.interactive == true,
      ),
      isTrue,
    );
    await tester.dragFrom(const Offset(394, 25), const Offset(0, 160));
    await tester.pumpAndSettle();
    expect(shared.positions.first.pixels, greaterThan(200));
    expect(shared.positions.last.pixels, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    shared.dispose();
  });

  test('only owned custom folders can be deleted', () {
    final folder = FavFolderInfo(mid: 15, id: 100, attr: 0);
    expect(FolderMenu.removable(folder, 15), false);
    folder.attr = 2;
    expect(FolderMenu.removable(folder, 15), true);
    expect(FolderMenu.removable(folder, 16), false);
    expect(FolderMenu.removable(folder, 0), false);
  });
  test('message settings use a shared key and block private routes', () async {
    final switchItem = focusSettings.whereType<SwitchModel>().singleWhere(
      (e) => e.setKey == SettingBoxKey.focusMessages,
    );
    expect(extraSettings, contains(same(switchItem)));
    expect(
      focusSettings.toSet().intersection(creatorSettings.toSet()),
      isEmpty,
    );
    final routes = Routes.getPages.where(
      (e) => {
        '/whisper',
        '/whisperDetail',
        '/atMe',
        '/sysMsg',
        '/replyMe',
        '/likeMe',
      }.contains(e.name),
    );
    expect(routes.length, 6);
    final types = routes.map((e) => e.page().runtimeType).toSet();
    await GStorage.setting.put(SettingBoxKey.focusMessages, false);
    try {
      expect(Pref.focusSpaceChat, false);
      for (final route in routes) {
        expect(types, isNot(contains(route.page().runtimeType)));
      }
    } finally {
      await GStorage.setting.put(SettingBoxKey.focusMessages, true);
    }
  });
  test(
    'creator contribution categories follow their individual preferences',
    () async {
      const source = [
        SpaceTab2(
          param: 'contribute',
          items: [
            SpaceTab2Item(param: 'video'),
            SpaceTab2Item(param: 'comic'),
            SpaceTab2Item(param: 'audio'),
            SpaceTab2Item(param: 'article'),
          ],
        ),
      ];
      Iterable<String?> items() => MemberController.spaceTabs(
        source,
        hasHome: false,
      ).single.items!.map((e) => e.param);
      expect(items(), ['video', 'comic', 'audio', 'article']);
      await GStorage.setting.put(SettingBoxKey.focusSpaceComic, false);
      try {
        expect(items(), ['video', 'audio', 'article']);
      } finally {
        await GStorage.setting.put(SettingBoxKey.focusSpaceComic, true);
      }
    },
  );
  testWidgets('legacy tab settings cannot restore discovery', (tester) async {
    final main = Get.put(MainController());
    expect(main.navigationBars.map((item) => item.label), [
      '搜索',
      '稍后再看',
      '收藏',
      '我的',
    ]);
    expect(main.navigationBars[main.selectedIndex.value].page, isA<HomePage>());
    final pages = Routes.getPages.map((page) => page.name).toSet();
    expect(
      pages,
      containsAll(['/search', '/searchResult', '/fav', '/later', '/videoV']),
    );
    expect(
      pages.intersection({
        '/hot',
        '/dynamics',
        '/searchTrending',
        '/popularSeries',
        '/popularPrecious',
        '/barSetting',
        '/dynamicDetail',
        '/dynTopic',
        '/dynTopicRcmd',
        '/memberDynamics',
        '/liveRoom',
        '/matchInfo',
        '/musicDetail',
        '/bubble',
        '/upowerRank',
        '/memberGuard',
        '/fansMedal',
        '/createVote',
        '/liveDmBlockPage',
      }),
      isEmpty,
    );
  });

  testWidgets(
    'home waits for input and ignores restored discovery preferences',
    (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          home: const HomePage(),
          getPages: [GetPage(name: '/search', page: () => const SearchPage())],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('PiliFocus'), findsOneWidget);
      expect(find.text('Flutter'), findsNothing);
      await tester.tap(find.textContaining('BV'));
      await tester.pumpAndSettle();
      expect(find.text('Flutter'), findsOneWidget);
      expect(find.text('搜索历史'), findsOneWidget);
      expect(find.text('大家都在搜'), findsNothing);
      expect(find.text('搜索发现'), findsNothing);
      await tester.enterText(find.byType(TextField), '   ');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.byType(SearchPage), findsOneWidget);
      expect(GStorage.historyWord.get('cacheList'), ['Flutter']);
    },
  );

  testWidgets('signed-out library tabs do not mount account lists', (
    tester,
  ) async {
    Get.put(AccountService());
    for (final item in [NavigationBarType.later, NavigationBarType.favorite]) {
      await tester.pumpWidget(MaterialApp(home: Material(child: item.page)));
      await tester.pumpAndSettle();
      expect(find.text('登录后查看${item.label}'), findsOneWidget);
      expect(find.text('登录'), findsOneWidget);
      expect(find.byType(FavPage), findsNothing);
      expect(find.byType(LaterPage), findsNothing);
    }
  });

  testWidgets('library content follows login and clears on logout', (
    tester,
  ) async {
    final account = Get.put(AccountService());
    Get.put(MainController());
    await tester.pumpWidget(
      const MaterialApp(
        home: Material(
          child: LibraryTab(
            title: '收藏',
            icon: Icons.star,
            child: SizedBox.expand(key: ValueKey('library')),
          ),
        ),
      ),
    );
    final body = find.byKey(const ValueKey('library'));
    expect(body, findsNothing);
    account.isLogin.value = true;
    await tester.pumpAndSettle();
    expect(body, findsOneWidget);
    expect(
      tester.getBottomRight(body).dy,
      lessThan(tester.getSize(find.byType(MaterialApp)).height),
    );
    account.isLogin.value = false;
    await tester.pumpAndSettle();
    expect(body, findsNothing);
  });

  for (final floating in [false, true]) {
    testWidgets(
      'library scroll hides and restores the bar, floating=$floating',
      (tester) async {
        final settings = {
          SettingBoxKey.floatingNavBar: floating,
          SettingBoxKey.hideBottomBar: true,
        };
        await tester.runAsync(() => GStorage.setting.putAll(settings));
        addTearDown(() => GStorage.setting.deleteAll(settings.keys));
        Get.put(AccountService()).isLogin.value = true;
        final main = Get.put(MainController());
        await tester.pumpWidget(
          MaterialApp(
            home: Material(
              child: LibraryTab(
                title: '稍后再看',
                icon: Icons.schedule,
                child: ListView.builder(
                  itemCount: 80,
                  itemExtent: 60,
                  itemBuilder: (_, i) => Text('Item $i'),
                ),
              ),
            ),
          ),
        );
        final list = find.byType(ListView);
        expect(main.barOffset!.value, 0);
        expect(
          tester.getBottomRight(list).dy ==
              tester.getSize(find.byType(MaterialApp)).height,
          floating,
        );
        await tester.drag(list, const Offset(0, -180));
        await tester.pumpAndSettle();
        expect(main.barOffset!.value, greaterThan(0));
        await tester.drag(list, const Offset(0, 140));
        await tester.pumpAndSettle();
        expect(main.barOffset!.value, 0);
      },
    );
  }

  test('space always opens video posts, including empty and error data', () {
    const source = [
      SpaceTab2(param: 'home'),
      SpaceTab2(param: 'dynamic'),
      SpaceTab2(param: 'shop'),
      SpaceTab2(
        param: 'contribute',
        items: [
          SpaceTab2Item(param: 'opus'),
          SpaceTab2Item(param: 'series'),
          SpaceTab2Item(param: 'video'),
          SpaceTab2Item(param: 'article'),
        ],
      ),
    ];
    for (final input in [
      source,
      null,
      <SpaceTab2>[],
      source.take(3).toList(),
    ]) {
      final tabs = MemberController.spaceTabs(input, hasHome: true);
      final index = MemberController.initialSpaceIndex(tabs);
      expect(tabs[index].param, 'contribute');
      expect(tabs[index].items!.first.param, 'video');
      final tab = MemberController.videoTabs(input).single;
      expect(tab.param, 'contribute');
      expect(
        tab.items!.map((i) => i.param),
        input == source ? ['video', 'series'] : ['video'],
      );
    }
    expect(FavTabType.values.map((e) => e.title), isNot(contains('话题')));
    expect(FavTabType.values.first, FavTabType.video);
  });

  testWidgets(
    'member search respects the creator dynamics switch and blank input',
    (
      tester,
    ) async {
      await tester.pumpWidget(
        GetMaterialApp(
          home: const SizedBox.shrink(),
          getPages: [
            GetPage(
              name: '/memberSearch',
              page: () => const MemberSearchPage(),
            ),
          ],
        ),
      );
      await tester.runAsync(
        () => GStorage.setting.put(SettingBoxKey.focusDynamics, false),
      );
      addTearDown(
        () => GStorage.setting.put(SettingBoxKey.focusDynamics, true),
      );
      Get.toNamed('/memberSearch', parameters: {'mid': '123', 'uname': 'test'});
      await tester.pumpAndSettle();
      expect(find.text('搜索「test」的视频'), findsOneWidget);
      expect(find.textContaining('动态'), findsNothing);
      await tester.enterText(find.byType(TextField), '  ');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      expect(find.text('搜索「test」的视频'), findsOneWidget);
    },
  );

  test(
    'legacy modes cannot restore automatic playback or open comments',
    () async {
      await GStorage.setting.putAll({
        SettingBoxKey.autoPlayEnable: true,
        SettingBoxKey.audioPlayMode: 2,
        SettingBoxKey.defaultShowComment: true,
        SettingBoxKey.reverseFromFirst: true,
        SettingBoxKey.enablePlayAll: true,
      });
      for (final mode in [0, 1, 2, 3, 4, 99, -1, '4']) {
        await GStorage.video.put(VideoBoxKey.playRepeat, mode);
        final titles = [
          ...playSettings,
          ...replySettings,
        ].map((item) => item.title).toSet();
        expect(titles, containsAll(['倍速设置', '显示视频评论', '显示番剧评论']));
        expect(
          titles.intersection({'自动播放', '播放顺序', '分P/合集：倒序播放从首集开始播放', '默认展示评论区'}),
          isEmpty,
        );
      }
      await GStorage.video.delete(VideoBoxKey.playRepeat);
    },
  );

  test('switches control suggestions, live search and creator tabs', () async {
    expect(SearchType.results(allowLive: true).map((t) => t.label), [
      '综合',
      '番剧',
      '影视',
      '直播',
      '用户',
      '专栏',
    ]);
    expect(SearchType.results(allowLive: false).map((t) => t.label), [
      '综合',
      '番剧',
      '影视',
      '用户',
      '专栏',
    ]);
    expect(SSearchController.canSuggest('Flutter'), isTrue);
    for (final value in [
      '',
      'BV1592nzSE6d',
      'https://www.bilibili.com/',
      'av1234',
    ]) {
      expect(SSearchController.canSuggest(value), isFalse);
    }
    const source = [
      SpaceTab2(param: 'home'),
      SpaceTab2(param: 'dynamic'),
      SpaceTab2(param: 'contribute'),
      SpaceTab2(param: 'cheese'),
      SpaceTab2(param: 'favorite'),
      SpaceTab2(param: 'bangumi'),
      SpaceTab2(param: 'shop'),
      SpaceTab2(param: 'live'),
      SpaceTab2(param: 'recommend'),
    ];
    Iterable<String?> tabs() =>
        MemberController.spaceTabs(source, hasHome: true).map((t) => t.param);
    expect(tabs(), [
      'home',
      'dynamic',
      'contribute',
      'cheese',
      'favorite',
      'bangumi',
      'shop',
    ]);
    final switches = [
      SettingBoxKey.focusSpaceShop,
      SettingBoxKey.focusDynamics,
      SettingBoxKey.focusLive,
      SettingBoxKey.focusDanmaku,
      SettingBoxKey.searchSuggestion,
    ];
    for (final key in switches) {
      await GStorage.setting.put(key, false);
    }
    expect(tabs(), ['home', 'contribute', 'cheese', 'favorite', 'bangumi']);
    expect(
      Pref.focusLive || Pref.focusDanmaku || Pref.searchSuggestion,
      isFalse,
    );
    await GStorage.setting.put(SettingBoxKey.focusSpace, false);
    expect(tabs(), ['contribute']);
    for (final key in [...switches, SettingBoxKey.focusSpace]) {
      await GStorage.setting.put(key, true);
    }
    expect(
      MemberController.spaceTabs(null, hasHome: false).single.param,
      'contribute',
    );
  });

  test('double tap seeking defaults off and can be enabled', () async {
    const key = SettingBoxKey.enableQuickDouble;
    final option = playSettings.whereType<SwitchModel>().singleWhere(
      (item) => item.setKey == key,
    );
    expect(option.defaultVal, isFalse);
    expect(Pref.enableQuickDouble, isFalse);
    addTearDown(() => GStorage.setting.delete(key));
    await GStorage.setting.put(key, true);
    expect(Pref.enableQuickDouble, isTrue);
    await GStorage.setting.put(key, false);
    expect(Pref.enableQuickDouble, isFalse);
  });

  testWidgets('focus and original settings share both state and defaults', (
    tester,
  ) async {
    SwitchModel entry(List<SettingsModel> group, String key) => group
        .whereType<SwitchModel>()
        .singleWhere((item) => item.setKey == key);
    for (final (key, group) in [
      (SettingBoxKey.showVideoReply, replySettings),
      (SettingBoxKey.showBangumiReply, replySettings),
      (SettingBoxKey.focusDanmaku, dmSettings),
    ]) {
      final focus = entry(focusSettings, key);
      final original = entry(group, key);
      expect(original, same(focus));
      expect(focus.defaultVal, isTrue);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                focus.widget,
                original.widget,
              ],
            ),
          ),
        ),
      );
      final switches = find.byType(Switch);
      expect(switches, findsNWidgets(2));
      for (final index in [0, 1]) {
        await tester.runAsync(() async {
          tester.widget<Switch>(switches.at(index)).onChanged!(index == 1);
          await GStorage.setting.flush();
        });
        await tester.pumpAndSettle();
        expect(tester.widgetList<Switch>(switches).map((s) => s.value), [
          index == 1,
          index == 1,
        ]);
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  test('combined and paginated video results discard embedded rooms', () {
    final rows = [
      {'type': 'live_room', 'roomid': 88, 'title': 'Live'},
      {
        'type': 'video',
        'bvid': 'BV123',
        'title': 'Tutorial',
        'duration': '01:00',
      },
      {'type': 'activity', 'title': 'Campaign'},
    ];
    for (final data in [
      SearchVideoData.fromJson({'result': rows}),
      SearchVideoData.fromSearchAll({
        'result': [
          {'result_type': 'video', 'data': rows},
        ],
      }),
    ]) {
      expect(data.list!.single.bvid, 'BV123');
    }
  });

  test(
    'numeric live search handles collisions, prefixes and short rooms',
    () async {
      const first = LiveMatch(uid: 73, roomId: 123, name: '甲', title: '');
      const second = LiveMatch(uid: 123, roomId: 987, name: '乙', title: '');
      final query = LiveQuery.parse(' 123 ')!;
      expect(
        (await query.resolve(
          byRoom: (_) async => first,
          byUid: (_) async => second,
        )).length,
        2,
      );
      expect(
        (await query.resolve(
          byRoom: (_) async => first,
          byUid: (_) async => first,
        )).length,
        1,
      );
      expect(
        (await LiveQuery.parse('UID：123')!.resolve(
          byUid: (_) async => second,
          byRoom: (_) async => first,
        )).single,
        second,
      );
      expect(
        (await LiveQuery.parse('房间号 123')!.resolve(
          byUid: (_) async => second,
          byRoom: (_) async => first,
        )).single,
        first,
      );
      expect(
        (await query.resolve(
          byRoom: (_) async => throw Exception(),
          byUid: (_) async => second,
        )).single,
        second,
      );
      expect(LiveQuery.parse('bili123'), isNull);
      expect(LiveQuery.parse('0'), isNull);
      final data = {
        'uid': '73',
        'room_id': 123,
        'short_id': 55,
        'live_status': 1,
      };
      expect(LiveMatch.fromStatus(data, room: 55)?.roomId, 123);
      expect(LiveMatch.fromStatus(data, room: 99), isNull);
      expect(LiveMatch.fromStatus(data, uid: 99), isNull);
      expect(
        LiveMatch.fromStatus({...data, 'live_status': 2}, uid: 73),
        isNull,
      );
    },
  );

  test('live badges follow manual search, pagination and refresh', () async {
    final panel = SearchPanelController<SearchUserData, SearchUserItemModel>(
      keyword: '主播',
      searchType: .bili_user,
      tag: 'test',
    );
    final manual = SearchResultController(fromSearch: true)..keyword = '主播';
    final indirect = SearchResultController()..keyword = '主播';
    addTearDown(() {
      panel.onClose();
      manual.onClose();
      indirect.onClose();
    });
    Success<SearchUserData> page(int uid) => Success(
      SearchUserData(
        list: [
          SearchUserItemModel(mid: uid, isLive: 1, roomId: uid + 100),
        ],
      ),
    );
    panel
      ..searchResultController = indirect
      ..customHandleResponse(true, page(1));
    expect(panel.liveRooms, isEmpty);
    panel
      ..searchResultController = manual
      ..customHandleResponse(true, page(1))
      ..customHandleResponse(false, page(2));
    expect(await panel.liveRooms[1], 101);
    expect(await panel.liveRooms[2], 102);
    panel.customHandleResponse(true, page(3));
    expect(panel.liveRooms.keys, [3]);
    expect(await panel.liveRooms[3], 103);
  });

  test('search batches missing live data and excludes replays', () async {
    var calls = 0;
    final rooms = searchLiveRooms(
      [
        SearchUser.fromJson({'mid': 1, 'is_live': '1', 'room_id': '301'}),
        SearchUser(mid: 2, isLive: 0, roomId: 0),
        SearchUser(mid: 2),
        SearchUserItemModel(mid: 3, isLive: 1),
        SearchUserItemModel(mid: 4, isLive: 2, roomId: 304),
        SearchUser(mid: 0),
      ],
      lookup: (ids) async {
        calls++;
        expect(ids, [2, 3]);
        return {2: const LiveMatch(uid: 2, roomId: 302, name: '主播', title: '')};
      },
    );
    expect(calls, 1);
    expect(await rooms[1], 301);
    expect(await rooms[2], 302);
    expect(await rooms[3], isNull);
    expect(rooms.containsKey(4), isFalse);
  });

  for (final combined in [true, false]) {
    testWidgets(
      combined
          ? 'combined creator badge opens the correct live room'
          : 'user search badge opens the correct live room',
      (tester) async {
        final data = {
          'mid': 17,
          'uname': '测试主播',
          'level': 6,
          'fans': 235,
          'videos': 15,
          'live_status': '1',
          'roomid': '401',
        };
        final creator = combined
            ? SearchUser.fromJson(data)
            : SearchUserItemModel.fromJson(data);
        final rooms = searchLiveRooms([creator]);
        await tester.pumpWidget(
          GetMaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 320,
                height: combined ? 105 : 66,
                child: creator is SearchUser
                    ? SearchAllUserItem(item: creator, room: rooms[creator.mid])
                    : SearchUserItem(
                        item: creator as SearchUserItemModel,
                        room: rooms[creator.mid],
                      ),
              ),
            ),
            getPages: [
              GetPage(
                name: '/member',
                page: () => const Scaffold(body: Text('个人空间')),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('直播中'), findsOneWidget);
        await tester.tap(find.text('直播中'));
        await tester.pumpAndSettle();
        expect(tester.widget<SearchRoom>(find.byType(SearchRoom)).roomId, 401);
        expect(find.text('播放直播'), findsOneWidget);
        Get.back();
        await tester.pumpAndSettle();
        await tester.tap(find.text('测试主播'));
        await tester.pumpAndSettle();
        expect(find.text('个人空间'), findsOneWidget);
        expect(Get.parameters['mid'], '17');
      },
    );
  }

  test('live gate suppresses lookups and all room opens', () async {
    await GStorage.setting.put(SettingBoxKey.focusLive, false);
    try {
      var calls = 0;
      Future<LiveMatch?> attempt(int id) async {
        calls++;
        return null;
      }

      final result = await LiveQuery.parse('3493108517964506')!
          .resolve(byUid: attempt, byRoom: attempt);
      expect(result, isEmpty);
      expect(calls, 0);
      expect(
        searchLiveRooms([
          SearchUser(mid: 1, isLive: 1, roomId: 301),
          SearchUser(mid: 2),
        ], lookup: (_) async => fail('disabled live search made a request')),
        isEmpty,
      );
      SearchRoom.open(123, '测试');
    } finally {
      await GStorage.setting.put(SettingBoxKey.focusLive, true);
    }
  });

  testWidgets('disabling live blocks a room already on the navigation stack', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: SearchRoom(roomId: 123, name: '测试主播')),
    );
    expect(find.text('播放直播'), findsOneWidget);
    try {
      await tester.runAsync(
        () => GStorage.setting.put(SettingBoxKey.focusLive, false),
      );
      await tester.pumpAndSettle();
      expect(find.text('已关闭直播观看'), findsOneWidget);
      expect(find.text('播放直播'), findsNothing);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(
        () => GStorage.setting.put(SettingBoxKey.focusLive, true),
      );
    }
  });

  test(
    'group deletion drains the first page and preserves other memberships',
    () async {
      final memberships = {
        for (var id = 1; id <= 48; id++)
          id: {if (id <= 47) 15, if (id == 3 || id == 17 || id == 48) 7},
      };
      Iterable<int> inGroup(int tag) =>
          memberships.keys.where((id) => memberships[id]!.contains(tag));
      var deleted = false;
      var batches = 0;
      final moved = await moveAndDeleteGroup(
        tagId: 15,
        expected: 47,
        canEdit: () => true,
        firstPage: () async => inGroup(15).take(20).toList(),
        move: (ids) async {
          batches++;
          for (final id in ids) {
            expect(memberships[id]!.remove(15), isTrue);
            memberships[id]!.add(0);
          }
        },
        remove: () async {
          expect(inGroup(15), isEmpty);
          deleted = true;
        },
      );
      expect(deleted, isTrue);
      expect(moved, 47);
      expect(inGroup(0), List.generate(47, (i) => i + 1));
      expect(batches, 3);
      expect(inGroup(7), [3, 17, 48]);
    },
  );

  test(
    'group removal stops on account change, partial failure and count mismatch',
    () async {
      for (final reason in [
        'owner',
        'read',
        'move',
        'mismatch',
        'changed',
        'system',
      ]) {
        var removed = false;
        var reads = 0;
        await expectLater(
          moveAndDeleteGroup(
            tagId: reason == 'system' ? 0 : 42,
            expected: 2,
            canEdit: () =>
                reason != 'owner' && (reason != 'changed' || reads == 0),
            firstPage: () async {
              if (reason == 'read') throw StateError('offline');
              return reads++ == 0
                  ? [1]
                  : reason == 'mismatch'
                  ? []
                  : [2];
            },
            move: (ids) async {
              if (reason == 'move' && ids.contains(2)) {
                throw StateError('failed');
              }
            },
            remove: () async {
              removed = true;
            },
          ),
          throwsStateError,
        );
        expect(removed, isFalse);
      }
    },
  );

  test('empty custom groups require no membership edits', () async {
    var removed = false;
    expect(
      await moveAndDeleteGroup(
        tagId: 1,
        expected: 0,
        canEdit: () => true,
        firstPage: () async => [],
        move: (_) async => fail('empty'),
        remove: () async {
          removed = true;
        },
      ),
      0,
    );
    expect(removed, isTrue);
  });

  test('live decoder diagnostics do not discard a working stream', () {
    expect(
      LiveEvents.failedToOpen('Failed to open https://example.org/live.flv'),
      isTrue,
    );
    expect(LiveEvents.failedToOpen('Error while decoding frame'), isFalse);
    expect(
      LiveEvents.failedToOpen('queueCSDInputBuffer failed w/ error 14'),
      isFalse,
    );
    expect(
      LiveEvents.failedToOpen('Falling back to software decoding'),
      isFalse,
    );
  });

  test('live search only admits matching rooms and plain chat', () {
    final room = SearchLiveItemModel(
      title: [],
      uname: 'Flutter 教室',
      uid: 88,
      roomid: 123,
    );
    for (final term in [' flutter ', '88', '123']) {
      expect(SearchLivePanel.matches(term, room), isTrue);
    }
    for (final term in ['', '   ', '其他', '直播']) {
      expect(SearchLivePanel.matches(term, room), isFalse);
    }
    for (final type in [
      'SEND_GIFT',
      'SUPER_CHAT_MESSAGE',
      'RANK_CHANGED',
      'LIVE_RECOMMEND',
    ]) {
      expect(
        LiveEvents.comment({
          'cmd': type,
          'info': [0, 'promo'],
        }),
        isNull,
      );
    }
    expect(
      LiveEvents.comment({
        'cmd': 'DANMU_MSG',
        'info': [0, 'hello'],
      }),
      'hello',
    );
    expect(LiveEvents.comment({'cmd': 'DANMU_MSG', 'info': []}), isNull);
  });

  testWidgets('live room waits for a tap without mounting discovery controls', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: SearchRoom(roomId: 123, name: '测试主播')),
    );
    await tester.pump(const Duration(seconds: 5));
    expect(find.text('播放直播'), findsOneWidget);
    for (final term in ['排行', '礼物', '推荐', '关注', '大航海', '充值', '粉丝团', '发弹幕']) {
      expect(find.textContaining(term), findsNothing);
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('disabled suggestions never contact the search service', (
    tester,
  ) async {
    await tester.runAsync(
      () => GStorage.setting.put(SettingBoxKey.searchSuggestion, false),
    );
    await tester.pumpWidget(const GetMaterialApp(home: SearchPage()));
    await tester.enterText(find.byType(TextField), 'Flutter');
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('搜索历史'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
    await tester.runAsync(
      () => GStorage.setting.put(SettingBoxKey.searchSuggestion, true),
    );
  });

  test('support URL and web feed guards', () {
    final url = PageUtils.supportUrl(123);
    expect(url.host, 'member.bilibili.com');
    expect(url.path, '/mall/upower-pay');
    expect(url.queryParameters, {'mid': '123', 'oid': '123'});
    expect(PiliScheme.isDiscovery(url), isFalse);
    for (final link in [
      'https://www.bilibili.com/video/BV1592nzSE6d',
      'https://space.bilibili.com/888',
      'https://search.bilibili.com/all?keyword=x',
      'https://player.bilibili.com/player.html',
    ]) {
      expect(PiliScheme.isFeedWebPage(Uri.parse(link)), isTrue);
    }
  });

  test('discovery links are consumed before routing or web fallback', () {
    for (final link in [
      'https://www.bilibili.com/video/',
      'https://www.bilibili.com/story/123',
      'https://www.bilibili.com/s/video/BV123',
      'https://m.live.bilibili.com/123',
      'bilibili://live/123',
      'bilibili://livearea',
      'bilibili://rank',
      'bilibili://following/detail/123',
      'bilibili://opus/123',
      'bilibili://m.bilibili.com/topic-detail?topic_id=1',
      'bilibili://comment/detail/17/123/456',
      'bilibili://browser/?url=https%3A%2F%2Ft.bilibili.com%2F123',
      'https://www.bilibili.com/',
      'https://www.bilibili.com/v/popular/all',
      'https://www.bilibili.com/v/tech',
      'https://www.bilibili.com/opus/123',
      'https://www.bilibili.com/h5/comment/sub?pageType=17&oid=123&root=1',
      'https://t.bilibili.com/123',
      'https://live.bilibili.com/123',
      'https://m.bilibili.com/h5/topic-detail?topic_id=123',
      'https://m.bilibili.com/dynamic/123',
      'https://space.bilibili.com/123/dynamic',
      'https://www.bilibili.com/tribee/home/1',
      'https://search.bilibili.com/',
    ]) {
      expect(PiliScheme.isDiscovery(Uri.parse(link)), isTrue, reason: link);
    }
  });

  test(
    'manual videos, collections, queries and account links remain available',
    () {
      for (final link in [
        'bilibili://video/123?cid=1',
        'bilibili://search',
        'bilibili://space/123',
        'bilibili://main/favorite',
        'bilibili://comment/detail/1/123/456',
        'https://www.bilibili.com/video/BV1592nzSE6d?p=2',
        'https://m.bilibili.com/video/av123',
        'https://www.bilibili.com/bangumi/play/ep123',
        'https://www.bilibili.com/medialist/ml123',
        'https://space.bilibili.com/123/lists/4',
        'https://search.bilibili.com/all?keyword=Flutter',
        'https://passport.bilibili.com/login',
        'https://www.bilibili.com/h5/note-app/view?cvid=123',
        'https://example.org/live',
        'https://notbilibili.com/v/popular',
      ]) {
        expect(PiliScheme.isDiscovery(Uri.parse(link)), isFalse, reason: link);
      }
    },
  );
}
