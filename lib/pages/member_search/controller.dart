import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:PiliFocus/models/common/member/search_type.dart';
import 'package:PiliFocus/pages/member_search/child/controller.dart';
import 'package:PiliFocus/utils/extension/scroll_controller_ext.dart';
import 'package:PiliFocus/utils/utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MemberSearchController extends GetxController
    with GetSingleTickerProviderStateMixin {
  late final FocusNode focusNode;
  late final TabController tabController;
  late final TextEditingController editingController;

  final dynamics = Pref.focusDynamics;
  final mid = Get.parameters['mid']!;
  final uname = Get.parameters['uname'];

  final RxBool hasData = false.obs;
  final RxList<int> counts = <int>[-1, -1].obs;

  late final MemberSearchChildController arcCtr;
  late final MemberSearchChildController dynCtr;

  @override
  void onInit() {
    super.onInit();
    focusNode = FocusNode();
    editingController = TextEditingController();
    tabController = TabController(vsync: this, length: dynamics ? 2 : 1);
    arcCtr = Get.put(
      MemberSearchChildController(this, MemberSearchType.archive),
      tag: Utils.generateRandomString(8),
    );
    if (dynamics)
      dynCtr = Get.put(
        MemberSearchChildController(this, MemberSearchType.dynamic),
        tag: Utils.generateRandomString(8),
      );
  }

  void onClear() {
    if (editingController.value.text.isNotEmpty) {
      editingController.clear();
      counts.value = <int>[-1, -1];
      hasData.value = false;
      focusNode.requestFocus();
    } else {
      Get.back();
    }
  }

  void submit() {
    if (editingController.text.trim().isNotEmpty) {
      hasData.value = true;
      arcCtr
        ..scrollController.jumpToTop()
        ..onReload();
      if (dynamics)
        dynCtr
          ..scrollController.jumpToTop()
          ..onReload();
    }
  }

  @override
  void onClose() {
    focusNode.dispose();
    tabController.dispose();
    editingController.dispose();
    super.onClose();
  }
}
