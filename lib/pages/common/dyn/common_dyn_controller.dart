import 'package:PiliFocus/grpc/bilibili/main/community/reply/v1.pb.dart';
import 'package:PiliFocus/grpc/reply.dart';
import 'package:PiliFocus/http/loading_state.dart';
import 'package:PiliFocus/models_new/dynamic/dyn_mention/item.dart';
import 'package:PiliFocus/pages/common/reply/fold/reply_fold_mixin.dart';
import 'package:PiliFocus/pages/common/reply/reply_controller.dart';
import 'package:PiliFocus/pages/common/reply/vote/reply_vote_mixin.dart';
import 'package:PiliFocus/utils/reply_scheme_helper.dart';
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:get/get.dart';

mixin DynReplyLocateMixin on MainReplyLocateMixin {
  int? targetSecondRpId; // jump

  @override
  void onAnimRootReply(ReplyInfo rootReply) {
    if (args[secondRpIdKey] case final int secondRpId) {
      args.remove(rootRpIdKey);
      targetRootRpId = rootRpId;
      targetSecondRpId = secondRpId;
    } else {
      super.onAnimRootReply(rootReply);
    }
  }
}

abstract class CommonDynController extends ReplyController<MainListReply>
    with ReplyVoteMixin, BaseReplyFoldMixin<MainListReply>, ReplyFoldMixin {
  CommonDynController({super.count});

  MentionItem? get mentionItem => null;

  late final RxBool showTitle = false.obs;

  late final horizontalPreview = Pref.horizontalPreview;
  late double ratio = Pref.dynamicDetailRatioV2;

  late final showDynActionBar = Pref.showDynActionBar;

  @override
  Future<LoadingState<MainListReply>> customGetData() => ReplyGrpc.mainList(
    type: replyType,
    oid: oid,
    rpid: rootRpId,
    mode: mode,
    offset: nextOffset,
  );
}
