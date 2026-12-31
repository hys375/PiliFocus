import 'package:PiliFocus/utils/storage_pref.dart';

import 'dart:math';

import 'package:PiliFocus/models_new/space/space/tab2.dart';
import 'package:PiliFocus/pages/member/controller.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MemberContributeCtr extends GetxController
    with GetSingleTickerProviderStateMixin {
  MemberContributeCtr({
    required this.heroTag,
    required this.initialIndex,
  });
  final String? heroTag;
  final int? initialIndex;

  TabController? tabController;
  List<Tab>? tabs;
  late final _ctr = Get.find<MemberController>(tag: heroTag);
  List<SpaceTab2Item>? items;

  @override
  void onInit() {
    super.onInit();
    SpaceTab2 contribute = _ctr.tab2!.firstWhere(
      (item) => item.param == 'contribute',
    );
    final items = contribute.items;
    if (items != null &&
        Pref.focusSpaceSeries &&
        _ctr.hasSeasonOrSeries == true &&
        !items.any((e) => e.param == 'ugcSeason')) {
      items.add(const SpaceTab2Item(param: 'ugcSeason', title: '全部合集/列表'));
    }
    if (items != null && items.isNotEmpty) {
      this.items = items;
      if (contribute.items!.length > 1) {
        tabs = items.map((item) => Tab(text: item.title)).toList();
        tabController = TabController(
          vsync: this,
          length: items.length,
          initialIndex: max(0, initialIndex ?? 0),
        );
      }
    }
  }

  @override
  void onClose() {
    tabController?.dispose();
    super.onClose();
  }
}
