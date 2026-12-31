import 'package:PiliFocus/http/fav.dart';
import 'package:PiliFocus/models_new/fav/fav_folder/list.dart';
import 'package:PiliFocus/utils/accounts.dart';
import 'package:PiliFocus/utils/bili_utils.dart';
import 'package:PiliFocus/pages/fav/video/controller.dart';
import 'package:PiliFocus/pages/mine/controller.dart';

import 'package:get/get.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:material_ui/material_ui.dart';

class FolderMenu extends StatelessWidget {
  const FolderMenu({super.key, required this.folder});
  final FavFolderInfo folder;
  static bool removable(FavFolderInfo folder, int mid) =>
      mid > 0 &&
      mid == folder.mid &&
      folder.id > 0 &&
      folder.attr >= 0 &&
      !BiliUtils.isDefaultFav(folder.attr);

  void refresh(int owner) {
    if (Accounts.main.mid != owner) return;
    if (Get.isRegistered<FavController>())
      Get.find<FavController>().onRefresh();
    if (Get.isRegistered<MineController>())
      Get.find<MineController>().favCtr?.onRefresh(isManual: false);
  }

  Future<void> select(BuildContext context, bool remove) async {
    final owner = Accounts.main.mid;
    if (folder.mid != owner || owner <= 0 || folder.id <= 0) return;
    if (!remove) {
      final result = await Get.toNamed(
        '/createFav',
        parameters: {'mediaId': folder.id.toString()},
      );
      if (result != null) refresh(owner);
      return;
    }
    if (!removable(folder, owner)) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除收藏夹？'),
        content: Text(
          '“${folder.title}”及其中 ${folder.mediaCount} 条收藏记录将被删除，此操作无法撤销。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              '确认删除',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirm != true ||
        !context.mounted ||
        !removable(folder, Accounts.main.mid))
      return;
    final result = await FavHttp.deleteFolder(mediaIds: folder.id.toString());
    if (!result.isSuccess) {
      result.toast();
      return;
    }
    SmartDialog.showToast('已删除收藏夹');
    refresh(owner);
  }

  @override
  Widget build(BuildContext context) {
    final owner = Accounts.main.mid;
    if (owner <= 0 || folder.mid != owner || folder.id <= 0)
      return const SizedBox.shrink();
    final canDelete = removable(folder, owner);
    return PopupMenuButton<bool>(
      tooltip: '编辑收藏夹',
      padding: EdgeInsets.zero,
      icon: const Icon(Icons.more_vert, size: 19),
      onSelected: (remove) => select(context, remove),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: false,
          child: Text(canDelete ? '重命名和编辑信息' : '编辑信息'),
        ),
        if (canDelete)
          PopupMenuItem(
            value: true,
            child: Text(
              '删除收藏夹',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}
