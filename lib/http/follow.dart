import 'package:PiliFocus/http/api.dart';
import 'package:PiliFocus/http/error_msg.dart';
import 'package:PiliFocus/http/init.dart';
import 'package:PiliFocus/http/loading_state.dart';
import 'package:PiliFocus/models_new/follow/data.dart';
import 'package:PiliFocus/utils/accounts.dart';
import 'package:dio/dio.dart' show Options, Headers;

abstract final class FollowHttp {
  static Future<LoadingState<FollowData>> followings({
    int? vmid,
    int? pn,
    int ps = 20,
    String orderType = '', // ''=>最近关注，'attention'=>最常访问
  }) async {
    final res = await Request().get(
      Api.followings,
      queryParameters: {
        'vmid': vmid,
        'pn': pn,
        'ps': ps,
        'order': 'desc',
        'order_type': orderType,
      },
    );
    if (res.data['code'] == 0) {
      return Success(FollowData.fromJson(res.data['data']));
    } else {
      return Error(errorMsg[res.data['code']] ?? res.data['message']);
    }
  }

  // Move only the selected group's membership. Never replace unrelated tags.
  static Future<LoadingState<void>> moveToDefault(
    int tagId,
    List<int> ids,
  ) async {
    if (tagId <= 0 || ids.isEmpty || ids.any((id) => id <= 0))
      return const Error('无效的关注分组');
    final res = await Request().post(
      Api.moveFollowTag,
      data: {
        'beforeTagids': tagId.toString(),
        'afterTagids': '0',
        'fids': ids.join(','),
        'csrf': Accounts.main.csrf,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    if (res.data['code'] == 0) return const Success(null);
    return Error(res.data['message']);
  }

  static Future<LoadingState<void>> sortFollowTag({
    required String tagids,
  }) async {
    final res = await Request().post(
      Api.sortFollowTag,
      queryParameters: {
        'x-bili-device-req-json':
            '{"platform":"web","device":"pc","spmid":"333.1387"}',
      },
      data: {
        'tagids': tagids,
        'csrf': Accounts.main.csrf,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    if (res.data['code'] == 0) {
      return const Success(null);
    } else {
      return Error(res.data['message']);
    }
  }
}
