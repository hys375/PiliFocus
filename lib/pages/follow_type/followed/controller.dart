import 'package:PiliFocus/http/loading_state.dart';
import 'package:PiliFocus/http/user.dart';
import 'package:PiliFocus/models_new/follow/data.dart';
import 'package:PiliFocus/pages/follow_type/controller.dart';

class FollowedController extends FollowTypeController {
  @override
  Future<LoadingState<FollowData>> customGetData() =>
      UserHttp.followedUp(mid: mid, pn: page);
}
