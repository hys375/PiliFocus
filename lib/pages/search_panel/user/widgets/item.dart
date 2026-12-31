import 'package:PiliFocus/common/widgets/pendant_avatar.dart';
import 'package:PiliFocus/models/search/result.dart';
import 'package:PiliFocus/pages/search_panel/live/badge.dart';
import 'package:PiliFocus/utils/bili_utils.dart';
import 'package:PiliFocus/utils/num_utils.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:material_ui/material_ui.dart';

class SearchUserItem extends StatelessWidget {
  const SearchUserItem({
    super.key,
    required this.item,
    this.room,
  });

  final SearchUserItemModel item;
  final Future<int?>? room;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = TextStyle(
      fontSize: theme.textTheme.labelSmall!.fontSize,
      color: theme.colorScheme.outline,
    );
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => Get.toNamed('/member?mid=${item.mid}'),
        child: Row(
          children: [
            const SizedBox(width: 15),
            SearchCreatorAvatar(
              room: room,
              name: item.uname ?? '',
              avatar: PendantAvatar(
                item.upic,
                size: 42,
                officialType: item.officialVerify?.type,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          item.uname!,
                          maxLines: 1,
                          overflow: .ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      BiliUtils.levelPicture(
                        item.level!,
                        isSeniorMember: item.isSeniorMember == 1,
                        height: 11,
                      ),
                    ],
                  ),
                  Text(
                    '粉丝：${NumUtils.numFormat(item.fans)}  视频：${NumUtils.numFormat(item.videos)}',
                    style: style,
                    maxLines: 1,
                    overflow: .ellipsis,
                  ),
                  if (item.officialVerify?.desc?.isNotEmpty == true)
                    Text(
                      item.officialVerify!.desc!,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: style,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
