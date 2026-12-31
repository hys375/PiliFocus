import 'package:PiliFocus/utils/page_utils.dart';
import 'package:PiliFocus/http/dynamics.dart';
import 'package:PiliFocus/http/loading_state.dart';
import 'package:PiliFocus/http/member.dart';
import 'package:PiliFocus/http/msg.dart';
import 'package:PiliFocus/models/dynamics/result.dart';
import 'package:PiliFocus/pages/common/common_list_controller.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';

class MemberDynamicsController
    extends CommonListController<DynamicsDataModel, DynamicItemModel> {
  MemberDynamicsController(this.mid);
  int mid;
  String offset = '';

  @override
  void onInit() {
    super.onInit();
    queryData();
  }

  @override
  Future<void> onRefresh() {
    offset = '';
    return super.onRefresh();
  }

  @override
  Future<void> queryData([bool isRefresh = true]) {
    if (!isRefresh && (isEnd || offset == '-1')) {
      return Future.syncValue(null);
    }
    return super.queryData(isRefresh);
  }

  @override
  List<DynamicItemModel>? getDataList(DynamicsDataModel response) {
    offset = response.offset?.isNotEmpty == true ? response.offset! : '-1';
    if (response.hasMore == false) {
      isEnd = true;
    }
    // Only items returned for this space may open a native post detail.
    final items = response.items;
    items?.removeWhere(
      (item) =>
          item.modules.moduleAuthor?.mid != mid ||
          const {
            'DYNAMIC_TYPE_LIVE',
            'DYNAMIC_TYPE_LIVE_RCMD',
            'DYNAMIC_TYPE_SUBSCRIPTION_NEW',
            'DYNAMIC_TYPE_AD',
          }.contains(item.type),
    );
    for (final item in items ?? const <DynamicItemModel>[]) {
      PageUtils.spacePosts[item] = mid;
    }
    return items;
  }

  @override
  Future<LoadingState<DynamicsDataModel>> customGetData() =>
      MemberHttp.memberDynamic(
        offset: offset,
        mid: mid,
      );

  Future<void> onRemove(dynamic dynamicId) async {
    final res = await MsgHttp.removeDynamic(dynIdStr: dynamicId);
    if (res.isSuccess) {
      loadingState
        ..value.data!.removeWhere((item) => item.idStr == dynamicId)
        ..refresh();
      SmartDialog.showToast('删除成功');
    } else {
      res.toast();
    }
  }

  Future<void> onSetTop(bool isTop, Object dynamicId) async {
    final res = await (isTop
        ? DynamicsHttp.rmTop(dynamicId: dynamicId)
        : DynamicsHttp.setTop(dynamicId: dynamicId));
    if (res.isSuccess) {
      List<DynamicItemModel> list = loadingState.value.data!;
      list[0].modules
        ..moduleTag = null
        ..moduleAuthor?.isTop = false;
      if (isTop) {
        loadingState.refresh();
        SmartDialog.showToast('取消置顶成功');
      } else {
        final item = list.firstWhere((item) => item.idStr == dynamicId);
        item.modules
          ..moduleTag = ModuleTag(text: '置顶')
          ..moduleAuthor?.isTop = true;
        list
          ..remove(item)
          ..insert(0, item);
        loadingState.refresh();
        SmartDialog.showToast('置顶成功');
      }
    } else {
      res.toast();
    }
  }
}
