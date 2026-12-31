import 'package:PiliFocus/common/widgets/pendant_avatar.dart';
import 'package:PiliFocus/pages/search_panel/live/player.dart';
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:material_ui/material_ui.dart';

class CreatorLiveBadge extends StatelessWidget {
  const CreatorLiveBadge({super.key, required this.room, required this.name});

  final int room;
  final String name;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.primary,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => SearchRoom.open(
          room,
          name.isEmpty ? '直播间 $room' : name,
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.graphic_eq, size: 12, color: Colors.white),
              Text(
                '直播中',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchCreatorAvatar extends StatelessWidget {
  const SearchCreatorAvatar({
    super.key,
    required this.avatar,
    required this.name,
    required this.room,
  });

  final PendantAvatar avatar;
  final String name;
  final Future<int?>? room;

  @override
  Widget build(BuildContext context) {
    if (room == null || !Pref.focusLive) return avatar;
    return SizedBox(
      width: 54,
      height: avatar.preferredSize + 12,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          avatar,
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: FutureBuilder<int?>(
              future: room,
              builder: (context, snapshot) {
                final id = snapshot.data;
                if (snapshot.connectionState != ConnectionState.done ||
                    id == null ||
                    id <= 0 ||
                    !Pref.focusLive) {
                  return const SizedBox.shrink();
                }
                return FittedBox(
                  fit: BoxFit.scaleDown,
                  child: CreatorLiveBadge(room: id, name: name),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
