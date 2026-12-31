import 'package:PiliFocus/common/widgets/loading_widget/http_error.dart';
import 'package:PiliFocus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliFocus/common/widgets/view_insets_safe_area.dart';
import 'package:PiliFocus/common/widgets/view_sliver_safe_area.dart';
import 'package:PiliFocus/pages/search/controller.dart' show DebounceStreamState;
import 'package:PiliFocus/pages/setting/models/dm_settings.dart';
import 'package:PiliFocus/pages/setting/models/extra_settings.dart';
import 'package:PiliFocus/pages/setting/models/focus_settings.dart';
import 'package:PiliFocus/pages/setting/models/model.dart';
import 'package:PiliFocus/pages/setting/models/play_settings.dart';
import 'package:PiliFocus/pages/setting/models/privacy_settings.dart';
import 'package:PiliFocus/pages/setting/models/reply_settings.dart';
import 'package:PiliFocus/pages/setting/models/style_settings.dart';
import 'package:PiliFocus/pages/setting/models/video_settings.dart';
import 'package:PiliFocus/utils/grid.dart';
import 'package:PiliFocus/utils/waterfall.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

class SettingsSearchPage extends StatefulWidget {
  const SettingsSearchPage({super.key});

  @override
  State<SettingsSearchPage> createState() => _SettingsSearchPageState();
}

class _SettingsSearchPageState
    extends DebounceStreamState<SettingsSearchPage, String> {
  final _textEditingController = TextEditingController();
  final RxList<SettingsModel> _list = <SettingsModel>[].obs;
  // Shared constant switches have multiple entry points but only one search result.
  late final _settings = <SettingsModel>{
    ...focusSettings,
    ...creatorSettings,
    ...extraSettings,
    ...dmSettings,
    ...replySettings,
    ...privacySettings,
    ...videoSettings,
    ...playSettings,
    ...styleSettings,
  };

  @override
  void onValueChanged(String value) {
    if (value.isEmpty) {
      _list.clear();
    } else {
      value = value.toLowerCase();
      _list.value = _settings
          .where(
            (item) =>
                item.effectiveTitle.toLowerCase().contains(value) ||
                item.effectiveSubtitle?.toLowerCase().contains(value) == true,
          )
          .toList();
    }
  }

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SimpleScaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {
              if (_textEditingController.text.isNotEmpty) {
                _textEditingController.clear();
                _list.clear();
              } else {
                Get.back();
              }
            },
            icon: const Icon(Icons.clear),
          ),
          const SizedBox(width: 10),
        ],
        title: TextField(
          autofocus: true,
          controller: _textEditingController,
          textAlignVertical: TextAlignVertical.center,
          onChanged: ctr!.add,
          decoration: const InputDecoration(
            isDense: true,
            hintText: '搜索',
            visualDensity: .standard,
            border: InputBorder.none,
          ),
        ),
      ),
      body: ViewInsetsSafeArea(
        child: CustomScrollView(
          slivers: [
            ViewSliverSafeArea.all(
              sliver: Obx(
                () => _list.isEmpty
                    ? const HttpError()
                    : SliverMasonryGrid(
                        gridDelegate: gridDelegate,
                        delegate: SliverChildBuilderDelegate(
                          (context, index) => _list[index].widget,
                          childCount: _list.length,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  late final gridDelegate = SliverSimpleGridDelegateWithMaxCrossAxisExtent_(
    maxCrossAxisExtent: Grid.smallCardWidth * 2,
  );
}
