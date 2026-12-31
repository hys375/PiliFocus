import 'package:PiliFocus/common/skeleton/video_card_v.dart';
import 'package:PiliFocus/common/sliver_single_child_delegate.dart';
import 'package:PiliFocus/common/style.dart';
import 'package:PiliFocus/models/search/result.dart';
import 'package:PiliFocus/pages/search_panel/controller.dart';
import 'package:PiliFocus/pages/search_panel/live/widgets/item.dart';
import 'package:PiliFocus/pages/search_panel/view.dart';
import 'package:PiliFocus/utils/grid.dart';
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:PiliFocus/pages/search_panel/live/player.dart';
import 'package:PiliFocus/pages/search_panel/live/lookup.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class SearchLivePanel extends CommonSearchPanel {
  const SearchLivePanel({
    super.key,
    required super.keyword,
    required super.tag,
    required super.searchType,
  });

  static bool matches(String keyword, SearchLiveItemModel item) {
    final query = keyword.trim().toLowerCase();
    return query.isNotEmpty &&
        (item.roomid ?? 0) > 0 &&
        ((item.uname ?? '').toLowerCase().contains(query) ||
            item.roomid.toString() == query ||
            (item.uid != null && item.uid.toString() == query));
  }

  @override
  State<SearchLivePanel> createState() => _SearchLivePanelState();
}

class _SearchLivePanelState
    extends
        CommonSearchPanelState<
          SearchLivePanel,
          SearchLiveData,
          SearchLiveItemModel
        > {
  @override
  late final SearchPanelController<SearchLiveData, SearchLiveItemModel>
  controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(
      SearchPanelController<SearchLiveData, SearchLiveItemModel>(
        keyword: widget.keyword,
        searchType: widget.searchType,
        tag: widget.tag,
      ),
      tag: widget.searchType.name + widget.tag,
    );
  }

  late final gridDelegate = SliverGridDelegateWithExtentAndRatio(
    maxCrossAxisExtent: Grid.smallCardWidth,
    crossAxisSpacing: Style.cardSpace,
    mainAxisSpacing: Style.cardSpace,
    childAspectRatio: Style.aspectRatio,
    mainAxisExtent: MediaQuery.textScalerOf(context).scale(80),
  );

  @override
  Widget buildList(List<SearchLiveItemModel> results) {
    final list = results
        .where((item) => SearchLivePanel.matches(widget.keyword, item))
        .toList();
    if (!Pref.focusLive || list.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: Text('未找到正在直播的 UP 主，请输入主播名')),
      );
    }
    return SliverPadding(
      padding: const .only(left: Style.safeSpace, right: Style.safeSpace),
      sliver: SliverGrid.builder(
        gridDelegate: gridDelegate,
        itemBuilder: (context, index) {
          final item = list[index];
          return LiveItem(
            liveItem: item,
            onOpen: () {
              if (!Pref.focusLive ||
                  !SearchLivePanel.matches(widget.keyword, item)) {
                return;
              }
              SearchRoom.open(item.roomid!, item.uname ?? widget.keyword);
            },
          );
        },
        itemCount: list.length,
      ),
    );
  }

  @override
  Widget get buildLoading => SliverPadding(
    padding: const .only(left: Style.safeSpace, right: Style.safeSpace),
    sliver: SliverGrid(
      gridDelegate: gridDelegate,
      delegate: const SliverSingleChildDelegate(
        count: 10,
        child: VideoCardVSkeleton(),
      ),
    ),
  );
}

class NumberLivePanel extends StatefulWidget {
  const NumberLivePanel({super.key, required this.query});
  final LiveQuery query;
  @override
  State<NumberLivePanel> createState() => _NumberLivePanelState();
}

class _NumberLivePanelState extends State<NumberLivePanel> {
  late Future<List<LiveMatch>> _results = widget.query.resolve();

  @override
  Widget build(BuildContext context) => FutureBuilder<List<LiveMatch>>(
    future: _results,
    builder: (context, snapshot) {
      if (!Pref.focusLive) return const SizedBox.shrink();
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      final hits = snapshot.data ?? const <LiveMatch>[];
      if (hits.isEmpty) {
        return Center(
          child: TextButton.icon(
            onPressed: () => setState(() => _results = widget.query.resolve()),
            icon: const Icon(Icons.refresh),
            label: Text(snapshot.hasError ? '直播查询失败，点击重试' : '未找到正在直播的房间，点击刷新'),
          ),
        );
      }
      return ListView(
        children: [
          for (final hit in hits)
            ListTile(
              leading: Icon(
                Icons.live_tv,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                hit.name.isNotEmpty
                    ? hit.name
                    : hit.title.isNotEmpty
                    ? hit.title
                    : '正在直播',
              ),
              subtitle: Text('UID ${hit.uid}  ·  房间号 ${hit.roomId}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => SearchRoom.open(
                hit.roomId,
                hit.name.isNotEmpty ? hit.name : '直播间 ${hit.roomId}',
              ),
            ),
        ],
      );
    },
  );
}
