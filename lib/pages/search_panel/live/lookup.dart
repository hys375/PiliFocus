import 'package:PiliFocus/http/api.dart';
import 'package:PiliFocus/http/init.dart';
import 'package:PiliFocus/http/live.dart';
import 'package:PiliFocus/http/member.dart';
import 'package:PiliFocus/utils/global_data.dart';
import 'package:PiliFocus/utils/parse_int.dart';
import 'package:PiliFocus/utils/storage_pref.dart';

enum LiveIdType { both, uid, room }

class LiveQuery {
  const LiveQuery(this.id, this.type);
  final int id;
  final LiveIdType type;

  static LiveQuery? parse(String input) {
    final match = RegExp(
      r'^(?:(uid|房间号|直播间号?|room)\s*[:：]?\s*)?([0-9]+)$',
      caseSensitive: false,
    ).firstMatch(input.trim());
    if (match == null) return null;
    final id = int.tryParse(match[2]!);
    if (id == null || id <= 0) return null;
    return LiveQuery(id, switch (match[1]?.toLowerCase()) {
      null => LiveIdType.both,
      'uid' => LiveIdType.uid,
      _ => LiveIdType.room,
    });
  }

  Future<List<LiveMatch>> resolve({
    Future<LiveMatch?> Function(int) byUid = LiveMatch.byUid,
    Future<LiveMatch?> Function(int) byRoom = LiveMatch.byRoom,
  }) async {
    if (!Pref.focusLive) return [];
    var failed = false;
    Future<LiveMatch?> attempt(Future<LiveMatch?> Function(int) lookup) async {
      try {
        return await lookup(id);
      } catch (_) {
        failed = true;
        return null;
      }
    }

    final hits = await Future.wait([
      if (type != LiveIdType.uid) attempt(byRoom),
      if (type != LiveIdType.room) attempt(byUid),
    ]);
    if (!Pref.focusLive) return [];
    final found = {
      for (final hit in hits.nonNulls)
        if (!GlobalData().blackMids.contains(hit.uid)) hit.roomId: hit,
    };
    if (found.isEmpty && failed) throw StateError('直播查询失败');
    return found.values.toList();
  }
}

class LiveMatch {
  const LiveMatch({
    required this.uid,
    required this.roomId,
    required this.name,
    required this.title,
  });
  final int uid;
  final int roomId;
  final String name;
  final String title;

  static LiveMatch? fromStatus(Map data, {int? uid, int? room}) {
    final owner = safeToInt(data['uid']) ?? uid;
    final id = safeToInt(data['room_id'] ?? data['roomid']);
    if (safeToInt(data['live_status'] ?? data['liveStatus']) != 1 ||
        owner == null ||
        owner <= 0 ||
        id == null ||
        id <= 0 ||
        (uid != null && owner != uid) ||
        (room != null && room != id && room != safeToInt(data['short_id']))) {
      return null;
    }
    return LiveMatch(
      uid: owner,
      roomId: id,
      name: data['uname']?.toString() ?? '',
      title: data['title']?.toString() ?? '',
    );
  }

  static Future<LiveMatch?> byUid(int uid, {bool fallback = true}) async {
    if (!Pref.focusLive || uid <= 0) return null;
    try {
      final res = await Request().get(
        Api.liveUserStatus,
        queryParameters: {'uids[]': uid},
      );
      final data = res.data['data'];
      if (res.data['code'] == 0 && data is Map && data['$uid'] is Map) {
        return fromStatus(data['$uid'], uid: uid);
      }
    } catch (_) {
      // Some networks only serve the app space endpoint.
    }
    if (!fallback || !Pref.focusLive) return null;
    final space = (await MemberHttp.space(mid: uid)).dataOrNull;
    final live = space?.live;
    if (live?.liveStatus != 1 || (live?.roomid ?? 0) <= 0) return null;
    return LiveMatch(
      uid: uid,
      roomId: live!.roomid!,
      name: space?.card?.name ?? '',
      title: live.title ?? '',
    );
  }

  static Future<LiveMatch?> byRoom(int room) async {
    if (!Pref.focusLive || room <= 0 || room > 0xffffffff) return null;
    try {
      final res = await Request().get(
        Api.liveRoomLookup,
        queryParameters: {'room_id': room},
      );
      final data = res.data['data'];
      if (res.data['code'] == 0 && data is Map && data['live_status'] != null) {
        final match = fromStatus(data, room: room);
        if (match != null || safeToInt(data['live_status']) != 1) return match;
      }
    } catch (_) {
      // Validate the real/short room ID with the player endpoint below.
    }
    if (!Pref.focusLive) return null;
    final info = (await LiveHttp.liveRoomInfo(roomId: room)).dataOrNull;
    if (info == null) return null;
    return fromStatus({
      'uid': info.uid,
      'room_id': info.roomId,
      'short_id': info.shortId,
      'live_status': info.liveStatus,
    }, room: room);
  }
}
