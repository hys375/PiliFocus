import 'package:PiliFocus/pages/live_room/view.dart';
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:PiliFocus/utils/storage.dart';
import 'package:PiliFocus/utils/storage_key.dart';

import 'dart:async';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// Both explicit search and creator space use this single live playback gate.
class SearchRoom extends StatefulWidget {
  const SearchRoom({super.key, required this.roomId, required this.name});
  final int roomId;
  final String name;

  static void open(int roomId, String name) {
    if (!Pref.focusLive || roomId <= 0) return;
    Get.to(
      () => SearchRoom(roomId: roomId, name: name),
      routeName: '/liveRoom',
    );
  }

  @override
  State<SearchRoom> createState() => _SearchRoomState();
}

class _SearchRoomState extends State<SearchRoom> {
  bool started = false;
  late final StreamSubscription _permission;
  @override
  void initState() {
    super.initState();
    _permission = GStorage.setting.watch(key: SettingBoxKey.focusLive).listen((
      _,
    ) {
      if (mounted) setState(() => started = false);
    });
  }

  @override
  void dispose() {
    _permission.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!Pref.focusLive || widget.roomId <= 0)
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('已关闭直播观看')),
      );
    if (started)
      return LiveRoomPage(
        roomId: widget.roomId,
        onStop: () => setState(() => started = false),
      );
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(widget.name)),
      body: Center(
        child: FilledButton.icon(
          onPressed: () {
            if (Pref.focusLive) setState(() => started = true);
          },
          icon: const Icon(Icons.play_arrow),
          label: const Text('播放直播'),
        ),
      ),
    );
  }
}
