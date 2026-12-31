import 'package:PiliFocus/http/loading_state.dart';
import 'package:PiliFocus/http/follow.dart';
import 'package:PiliFocus/pages/follow/group_removal.dart';
import 'package:PiliFocus/http/member.dart';
import 'package:PiliFocus/models/common/follow_order_type.dart';
import 'package:PiliFocus/models/member/tags.dart';
import 'package:PiliFocus/pages/follow/child/child_controller.dart';
import 'package:PiliFocus/utils/accounts.dart';
import 'package:PiliFocus/utils/storage.dart';
import 'package:PiliFocus/utils/storage_key.dart';
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class FollowController extends GetxController with GetTickerProviderStateMixin {
  final String tag;
  FollowController(this.tag);

  late final int mid;
  late final RxnString name;
  late final bool isOwner;

  late final Rx<LoadingState> followState = LoadingState.loading().obs;
  late final RxList<MemberTagItemModel> tabs = <MemberTagItemModel>[].obs;
  TabController? tabController;

  late final Rx<FollowOrderType> orderType = Pref.followOrderType.obs;

  void toggleOrderType() {
    final FollowOrderType type = orderType.value == .def ? .attention : .def;
    orderType.value = type;
    for (var e in tabs) {
      try {
        Get.find<FollowChildController>(tag: '$tag${e.tagid}').onReload();
      } catch (_) {}
    }
    GStorage.setting.put(SettingBoxKey.followOrderType, type.index);
  }

  @override
  void onInit() {
    super.onInit();
    final Map? args = Get.arguments;
    final ownerMid = Accounts.main.mid;
    final int? mid = args?['mid'];
    this.mid = mid ?? ownerMid;
    isOwner = ownerMid == this.mid;
    if (isOwner) {
      queryFollowUpTags();
    } else {
      final String? name = args?['name'];
      this.name = RxnString(name);
      if (name == null) {
        _queryUserName();
      }
    }
  }

  Future<void> _queryUserName() async {
    final res = await MemberHttp.memberCardInfo(mid: mid);
    name.value = res.dataOrNull?.card?.name;
  }

  Future<void> queryFollowUpTags() async {
    final res = await MemberHttp.followUpTags();
    if (isClosed) return;
    if (res case Success(:final response)) {
      tabs
        ..assign(MemberTagItemModel(name: '全部关注'))
        ..addAll(response);
      onInitTab();
      followState.value = Success(tabs.hashCode);
    } else {
      followState.value = res;
    }
  }

  void onInitTab({int? selectTag}) {
    int initialIndex = 0;
    if (tabController != null) {
      initialIndex = tabController!.index.clamp(0, tabs.length - 1);
      tabController!.dispose();
    }
    if (selectTag != null) {
      final index = tabs.indexWhere((item) => item.tagid == selectTag);
      if (index >= 0) initialIndex = index;
    }
    tabController = TabController(
      initialIndex: initialIndex,
      length: tabs.length,
      vsync: this,
    );
  }

  void onCreateFavTag(({int tagid, String tagName}) res) {
    if (isClosed) return;
    if (followState.value.isSuccess) {
      tabs.add(MemberTagItemModel.fromCreate(res));
      onInitTab();
      followState.refresh();
    } else {
      followState.value = LoadingState.loading();
      queryFollowUpTags();
    }
  }

  Future<void> onUpdateTag(MemberTagItemModel item, String tagName) async {
    if (!canEdit || (item.tagid ?? 0) <= 0 || deleting.value) return;
    final res = await MemberHttp.updateFollowTag(item.tagid!, tagName);
    if (res.isSuccess) {
      item.name = tagName;
      tabs.refresh();
      SmartDialog.showToast('修改成功');
    } else {
      res.toast();
    }
  }

  final deleting = false.obs;
  bool get canEdit =>
      !isClosed && isOwner && mid > 0 && Accounts.main.mid == mid;

  Future<void> onDelTag(MemberTagItemModel item) async {
    final id = item.tagid;
    if (!canEdit ||
        deleting.value ||
        id == null ||
        id <= 0 ||
        !tabs.contains(item)) {
      return;
    }
    deleting.value = true;
    var removed = false;
    try {
      final count = await moveAndDeleteGroup(
        tagId: id,
        expected: item.count,
        canEdit: () => canEdit && tabs.contains(item),
        firstPage: () async {
          final result = (await MemberHttp.followUpGroup(
            mid: mid,
            tagid: id,
            pn: 1,
          )).data;
          return result.list!.map((up) => up.mid).toList();
        },
        move: (ids) async {
          final result = await FollowHttp.moveToDefault(id, ids);
          if (!result.isSuccess) throw result;
        },
        remove: () async {
          final result = await MemberHttp.delFollowTag(id);
          if (!result.isSuccess) throw result;
        },
      );
      removed = true;
      SmartDialog.showToast('分组已删除，已将 $count 位 UP 主移至默认分组');
    } catch (_) {
      SmartDialog.showToast('未能确认删除完成，已转移的成员会保留，请刷新分组后重试');
    } finally {
      try {
        if (canEdit) {
          final fresh = (await MemberHttp.followUpTags()).dataOrNull;
          if (canEdit) {
            if (fresh != null) tabs.value = [tabs.first, ...fresh];
            if (removed) tabs.removeWhere((t) => t.tagid == id);
            onInitTab(selectTag: removed ? 0 : id);
            followState.refresh();
            for (final key in [0, if (!removed) id, null]) {
              final childTag = '$tag$key';
              if (Get.isRegistered<FollowChildController>(tag: childTag)) {
                Get.find<FollowChildController>(tag: childTag).onReload();
              }
            }
          }
        }
      } catch (_) {
        if (canEdit && removed) {
          tabs.removeWhere((t) => t.tagid == id);
          onInitTab(selectTag: 0);
          followState.refresh();
        }
        SmartDialog.showToast('分组列表刷新失败，请重新打开我的关注');
      } finally {
        if (!isClosed) deleting.value = false;
      }
    }
  }

  @override
  void onClose() {
    tabController?.dispose();
    tabController = null;
    super.onClose();
  }
}
