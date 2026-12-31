import 'package:PiliFocus/http/dynamics.dart';
import 'package:PiliFocus/http/loading_state.dart';
import 'package:PiliFocus/models_new/dynamic/dyn_topic_top/topic_item.dart';
import 'package:PiliFocus/pages/common/common_list_controller.dart';

class DynTopicRcmdController
    extends CommonListController<List<TopicItem>?, TopicItem> {
  @override
  void onInit() {
    super.onInit();
    queryData();
  }

  @override
  Future<LoadingState<List<TopicItem>?>> customGetData() =>
      DynamicsHttp.dynTopicRcmd();
}
