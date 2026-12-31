import 'package:PiliFocus/models/common/nav_bar_config.dart';
import 'package:PiliFocus/utils/feed_back.dart';
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MainController extends GetxController
    with GetSingleTickerProviderStateMixin {
  // Ignore legacy index-based navigation preferences, including restored backups.
  final navigationBars = NavigationBarType.values;

  RxDouble? barOffset;
  RxBool? showBottomBar;
  late final bool hideBottomBar;
  late final barHideType = Pref.barHideType;
  bool isPortrait = true;
  bool get useBottomNav => !useSideBar && isPortrait;
  late dynamic controller;
  final selectedIndex = NavigationBarType.search.index.obs;

  final enableMYBar = Pref.enableMYBar;
  final floatingNavBar = Pref.floatingNavBar;
  final useSideBar = Pref.useSideBar;
  final hideSideBarLabel = Pref.hideSideBarLabel;
  final mainTabBarView = Pref.mainTabBarView;
  late final optTabletNav = Pref.optTabletNav;

  late bool directExitOnBack = Pref.directExitOnBack;

  @override
  void onInit() {
    super.onInit();
    controller = mainTabBarView
        ? TabController(
            vsync: this,
            initialIndex: selectedIndex.value,
            length: navigationBars.length,
          )
        : PageController(initialPage: selectedIndex.value, keepPage: false);

    hideBottomBar =
        !useSideBar && navigationBars.length > 1 && Pref.hideBottomBar;
    if (hideBottomBar) {
      switch (barHideType) {
        case .instant:
          showBottomBar = RxBool(true);
        case .sync:
          barOffset ??= RxDouble(0.0);
      }
    }
  }

  void setIndex(int value) {
    if (value == selectedIndex.value) {
      if (value == NavigationBarType.search.index) Get.toNamed('/search');
      return;
    }
    feedBack();
    selectedIndex.value = value;
    barOffset?.value = 0;
    showBottomBar?.value = true;
    if (mainTabBarView) {
      controller.animateTo(value);
    } else {
      controller.jumpToPage(value);
    }
  }

  @override
  void onClose() {
    barOffset?.close();
    controller.dispose();
    super.onClose();
  }
}
