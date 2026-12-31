import 'package:PiliFocus/common/widgets/dialog/dialog.dart';
import 'package:PiliFocus/common/widgets/dialog/simple_dialog_option.dart';
import 'package:PiliFocus/common/widgets/loading_widget/loading_widget.dart';
import 'package:PiliFocus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliFocus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliFocus/common/widgets/view_safe_area.dart';
import 'package:PiliFocus/http/loading_state.dart';
import 'package:PiliFocus/models/member/tags.dart';
import 'package:PiliFocus/pages/common/fab_mixin.dart';
import 'package:PiliFocus/pages/follow/child/child_controller.dart';
import 'package:PiliFocus/pages/follow/child/child_view.dart';
import 'package:PiliFocus/pages/follow/controller.dart';
import 'package:PiliFocus/pages/follow_tag_sort/view.dart';
import 'package:PiliFocus/utils/parse_int.dart';
import 'package:PiliFocus/utils/platform_utils.dart';
import 'package:PiliFocus/utils/request_utils.dart';
import 'package:PiliFocus/utils/utils.dart';
import 'package:flutter/services.dart' show LengthLimitingTextInputFormatter;
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class FollowPage extends StatefulWidget {
  const FollowPage({super.key});

  @override
  State<FollowPage> createState() => _FollowPageState();

  static void toFollowPage({dynamic mid, String? name}) {
    if (mid == null) return;
    Get.toNamed(
      '/follow',
      arguments: {
        'mid': safeToInt(mid),
        'name': name,
      },
    );
  }
}

class _FollowPageState extends State<FollowPage>
    with SingleTickerProviderStateMixin, BaseFabMixin, LazyFabMixin {
  final _tag = Utils.generateRandomString(8);
  late final FollowController _followController;

  @override
  void initState() {
    super.initState();
    _followController = Get.put(FollowController(_tag), tag: _tag);
  }

  @override
  bool onNotification(UserScrollNotification notification) {
    if (notification.metrics.axisDirection == .down) {
      return super.onNotification(notification);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.viewPaddingOf(context);
    return SimpleScaffold(
      appBar: _buildAppBar,
      body: _followController.isOwner
          ? fabAnimWrapper(
              child: Obx(() => _buildBody(_followController.followState.value)),
            )
          : _childPage(),
      fab: _followController.isOwner
          ? SlideTransition(
              position: fabAnimation,
              child: Padding(
                padding: .only(
                  right: kFloatingActionButtonMargin + padding.right,
                  bottom: kFloatingActionButtonMargin + padding.bottom,
                ),
                child: FloatingActionButton.extended(
                  onPressed: _followController.toggleOrderType,
                  icon: const Icon(Icons.format_list_bulleted, size: 20),
                  label: Obx(
                    () => Text(_followController.orderType.value.title),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  PreferredSizeWidget get _buildAppBar => AppBar(
    title: _followController.isOwner
        ? const Text('我的关注')
        : Obx(() {
            final name = _followController.name.value;
            if (name != null) return Text('$name的关注');
            return const SizedBox.shrink();
          }),
    actions: _followController.isOwner
        ? [
            IconButton(
              onPressed: () => RequestUtils.createFavTag(
                context,
                _followController.onCreateFavTag,
              ),
              icon: const Icon(Icons.add),
              tooltip: '新建分组',
            ),
            Obx(
              () => _followController.deleting.value
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : TextButton(
                      onPressed: _editGroups,
                      child: const Text('编辑分组'),
                    ),
            ),
            IconButton(
              onPressed: () => Get.toNamed(
                '/followSearch',
                arguments: {
                  'mid': _followController.mid,
                },
              ),
              icon: const Icon(Icons.search_outlined),
              tooltip: '搜索',
            ),
            PopupMenuButton(
              icon: const Icon(Icons.more_vert),
              itemBuilder: (context) => [
                if (_followController.followState.value.isSuccess &&
                    !_followController.deleting.value)
                  PopupMenuItem(
                    onTap: () => Get.to(
                      FollowTagSortPage(controller: _followController),
                    ),
                    child: const Row(
                      spacing: 10,
                      mainAxisSize: MainAxisSize.min,
                      children: [Icon(Icons.sort, size: 19), Text('分组排序')],
                    ),
                  ),
                PopupMenuItem(
                  onTap: () => Get.toNamed('/blackListPage'),
                  child: const Row(
                    spacing: 10,
                    mainAxisSize: .min,
                    children: [
                      Icon(Icons.block, size: 19),
                      Text('黑名单管理'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 6),
          ]
        : null,
  );

  Widget _childPage([MemberTagItemModel? item]) => FollowChildPage(
    key: ValueKey(item?.tagid),
    tag: _tag,
    controller: _followController,
    mid: _followController.mid,
    tagid: item?.tagid,
  );

  Widget _buildBody(LoadingState loadingState) {
    return switch (loadingState) {
      Loading() => m3eLoading,
      Success() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ViewSafeArea.horizontal(
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              controller: _followController.tabController,
              tabs: List.generate(_followController.tabs.length, (index) {
                return Obx(() {
                  final item = _followController.tabs[index];
                  int? count = item.count;
                  if ((item.tagid ?? 0) > 0) {
                    return GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onLongPress: () {
                        Feedback.forLongPress(context);
                        _onHandleTag(item);
                      },
                      onSecondaryTap: PlatformUtils.isMobile
                          ? null
                          : () => _onHandleTag(item),
                      child: Tab(
                        child: Row(
                          children: [
                            Text(
                              '${item.name}${count != null ? '($count)' : ''} ',
                            ),
                            const Icon(Icons.menu, size: 18),
                          ],
                        ),
                      ),
                    );
                  }
                  return Tab(
                    text: '${item.name}${count != null ? '($count)' : ''}',
                  );
                });
              }),
              onTap: (value) {
                if (!_followController.tabController!.indexIsChanging) {
                  final item = _followController.tabs[value];
                  try {
                    Get.find<FollowChildController>(
                      tag: '$_tag${item.tagid}',
                    ).animateToTop();
                  } catch (_) {}
                }
              },
            ),
          ),
          Expanded(
            child: tabBarView(
              controller: _followController.tabController,
              children: _followController.tabs.map(_childPage).toList(),
            ),
          ),
        ],
      ),
      Error() => _childPage(),
    };
  }

  Future<void> _editGroups() async {
    if (!_followController.canEdit ||
        _followController.deleting.value ||
        !_followController.followState.value.isSuccess) {
      return;
    }
    final items = _followController.tabs.where((t) => t.tagid != null).toList();
    final choice = await showDialog<({MemberTagItemModel item, bool delete})>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('编辑分组'),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final item in items)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      item.name ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text('${item.count ?? 0} 位 UP 主'),
                    trailing: (item.tagid ?? 0) <= 0
                        ? const Icon(Icons.lock_outline, size: 20)
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: '修改名称',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () =>
                                    Navigator.of(dialog)
                                        .pop((item: item, delete: false)),
                              ),
                              IconButton(
                                tooltip: '删除分组',
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: Theme.of(dialog).colorScheme.error,
                                ),
                                onPressed: () =>
                                    Navigator.of(dialog)
                                        .pop((item: item, delete: true)),
                              ),
                            ],
                          ),
                  ),
                if (!items.any((item) => (item.tagid ?? 0) > 0))
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('暂无可编辑的自定义分组'),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
    if (mounted && choice != null) {
      if (choice.delete) {
        _confirmRemoval(choice.item);
      } else {
        _rename(choice.item);
      }
    }
  }

  void _confirmRemoval(MemberTagItemModel item) {
    if (!_followController.canEdit ||
        (item.tagid ?? 0) <= 0 ||
        _followController.deleting.value) {
      return;
    }
    showConfirmDialog(
      context: context,
      title: Text('删除“${item.name}”？'),
      content: const Text('将组内 UP 主移至默认分组后删除此分组，保留关注关系。若转移中断，已完成的转移会保留，可重新尝试。'),
      onConfirm: () => _followController.onDelTag(item),
    );
  }

  void _rename(MemberTagItemModel item) {
    String name = item.name ?? '';
    showConfirmDialog(
      context: context,
      title: const Text('编辑分组名称'),
      content: TextFormField(
        autofocus: true,
        initialValue: name,
        onChanged: (value) => name = value.trim(),
        inputFormatters: [LengthLimitingTextInputFormatter(16)],
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
      onConfirm: () {
        if (name.isNotEmpty && name != item.name) {
          _followController.onUpdateTag(item, name);
        }
      },
    );
  }

  void _onHandleTag(MemberTagItemModel item) {
    if ((item.tagid ?? 0) <= 0 || _followController.deleting.value) return;
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        clipBehavior: Clip.hardEdge,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        children: [
          DialogOption(
            onPressed: () {
              Get.back();
              _rename(item);
            },
            child: const Text('修改名称', style: TextStyle(fontSize: 14)),
          ),
          DialogOption(
            onPressed: () {
              Get.back();
              _confirmRemoval(item);
            },
            child: const Text('删除分组', style: TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }
}
