import 'package:PiliFocus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliFocus/common/widgets/scroll_physics.dart' show tabBarView;
import 'package:PiliFocus/common/widgets/view_safe_area.dart';
import 'package:PiliFocus/pages/member_search/child/view.dart';
import 'package:PiliFocus/pages/member_search/controller.dart';
import 'package:PiliFocus/utils/utils.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class MemberSearchPage extends StatefulWidget {
  const MemberSearchPage({super.key});

  @override
  State<MemberSearchPage> createState() => _MemberSearchPageState();
}

class _MemberSearchPageState extends State<MemberSearchPage> {
  final _controller = Get.put(
    MemberSearchController(),
    tag: Utils.generateRandomString(8),
  );

  @override
  Widget build(BuildContext context) {
    return SimpleScaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: '搜索',
            onPressed: _controller.submit,
            icon: const Icon(Icons.search, size: 22),
          ),
          const SizedBox(width: 10),
        ],
        title: TextField(
          autofocus: true,
          focusNode: _controller.focusNode,
          controller: _controller.editingController,
          textInputAction: TextInputAction.search,
          textAlignVertical: TextAlignVertical.center,
          decoration: InputDecoration(
            hintText: '搜索',
            visualDensity: .standard,
            border: InputBorder.none,
            suffixIcon: IconButton(
              tooltip: '清空',
              icon: const Icon(Icons.clear, size: 22),
              onPressed: _controller.onClear,
            ),
          ),
          onSubmitted: (value) => _controller.submit(),
          onChanged: (value) {
            if (value.isEmpty) {
              _controller.hasData.value = false;
            }
          },
        ),
      ),
      body: ViewSafeArea.horizontal(
        child: Obx(() {
          if (!_controller.hasData.value)
            return Align(
              alignment: const Alignment(0, -.5),
              child: Text(
                '搜索「${_controller.uname ?? _controller.mid}」的${_controller.dynamics ? "视频、动态" : "视频"}',
              ),
            );
          final videos = MemberSearchChildPage(
            controller: _controller.arcCtr,
            searchType: .archive,
          );
          if (!_controller.dynamics) return videos;
          return Column(
            children: [
              TabBar(
                controller: _controller.tabController,
                isScrollable: true,
                tabAlignment: .start,
                tabs: [
                  for (final (index, label) in ['视频', '动态'].indexed)
                    Obx(
                      () => Tab(
                        text:
                            '$label ${_controller.counts[index] < 0 ? "" : _controller.counts[index]}',
                      ),
                    ),
                ],
                onTap: (i) {
                  if (!_controller.tabController.indexIsChanging)
                    (i == 0 ? _controller.arcCtr : _controller.dynCtr)
                        .animateToTop();
                },
              ),
              Expanded(
                child: tabBarView(
                  controller: _controller.tabController,
                  children: [
                    videos,
                    MemberSearchChildPage(
                      controller: _controller.dynCtr,
                      searchType: .dynamic,
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
