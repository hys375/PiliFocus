import 'dart:async';

import 'package:PiliFocus/common/widgets/dialog/dialog.dart';
import 'package:PiliFocus/http/loading_state.dart';
import 'package:PiliFocus/http/search.dart';
import 'package:PiliFocus/utils/app_scheme.dart';
import 'package:PiliFocus/utils/extension/get_ext.dart';
import 'package:PiliFocus/utils/id_utils.dart';
import 'package:PiliFocus/utils/storage.dart';
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stream_transform/stream_transform.dart';

mixin DebounceStreamMixin<T> {
  final Duration duration = const Duration(milliseconds: 200);
  StreamController<T>? ctr;
  StreamSubscription<T>? _sub;
  void onValueChanged(T value);

  void subInit() {
    _sub = (ctr = StreamController<T>()).stream
        .debounce(duration, trailing: true)
        .listen(onValueChanged);
  }

  void subDispose() {
    _sub?.cancel();
    ctr?.close();
    _sub = null;
    ctr = null;
  }
}

abstract class DebounceStreamState<T extends StatefulWidget, S> extends State<T>
    with DebounceStreamMixin<S> {
  @override
  void dispose() {
    subDispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    subInit();
  }
}

class BaseSearchController extends GetxController {
  final historyList = List<String>.from(
    GStorage.historyWord.get('cacheList') ?? const <String>[],
  ).obs;

  final recordSearchHistory = Pref.recordSearchHistory.obs;
}

class SSearchController extends GetxController {
  final searchFocusNode = FocusNode();
  final controller = TextEditingController();
  final _baseCtr = Get.putOrFind(BaseSearchController.new);

  // uid
  final RxBool showUidBtn = false.obs;

  // history
  RxBool get recordSearchHistory => _baseCtr.recordSearchHistory;
  RxList<String> get historyList => _baseCtr.historyList;

  @override
  void onInit() {
    super.onInit();
    controller.text = Get.parameters['text'] ?? '';
    validateUid();
  }

  final suggestions = <String>[].obs;
  Timer? _timer;
  int _version = 0;

  static bool canSuggest(String query) =>
      query.isNotEmpty &&
      !query.contains('://') &&
      !query.toLowerCase().contains('bilibili.com') &&
      !query.toLowerCase().contains('b23.tv') &&
      !IdUtils.bvRegexExact.hasMatch(query) &&
      !IdUtils.avRegexExact.hasMatch(query);

  void _cancelSuggest() {
    _timer?.cancel();
    _version++;
    suggestions.clear();
  }

  void onChange(String value) {
    validateUid();
    _cancelSuggest();
    final query = value.trim();
    if (!Pref.searchSuggestion || !canSuggest(query)) return;
    final generation = _version;
    _timer = Timer(const Duration(milliseconds: 300), () async {
      if (!Pref.searchSuggestion || isClosed) return;
      try {
        final result = await SearchHttp.searchSuggest(term: query);
        if (isClosed || _version != generation || !Pref.searchSuggestion) {
          return;
        }
        if (result case Success(:final response)) {
          suggestions.assignAll(
            (response.tag ?? [])
                .map((item) => item.term?.trim() ?? '')
                .where(canSuggest)
                .toSet()
                .take(8),
          );
        }
      } catch (_) {
        // A failed suggestion must not block a submitted search.
      }
    });
  }

  void validateUid() {
    showUidBtn.value = IdUtils.digitOnlyRegExp.hasMatch(controller.text);
  }

  void onClear() {
    _cancelSuggest();
    if (controller.value.text != '') {
      controller.clear();
      searchFocusNode.requestFocus();
      showUidBtn.value = false;
    } else {
      Get.back();
    }
  }

  // 搜索
  Future<void> submit() async {
    _cancelSuggest();
    final text = controller.text.trim();
    if (text.isEmpty) return;

    if (await PiliScheme.routePushFromUrl(text, selfHandle: true)) {
      return;
    }

    if (recordSearchHistory.value) {
      final index = historyList.indexOf(text);
      if (index != 0) {
        if (index != -1) historyList.removeAt(index);
        historyList.insert(0, text);
        GStorage.historyWord.put('cacheList', historyList);
      }
    }

    searchFocusNode.unfocus();
    Get.toNamed(
      '/searchResult',
      parameters: {'keyword': text},
      arguments: {'fromSearch': true},
    )?.then((_) {
      if (!isClosed) searchFocusNode.requestFocus();
    });
  }

  void onClickKeyword(String keyword) {
    controller.text = keyword;
    validateUid();
    submit();
  }

  void onLongSelect(String word) {
    historyList.remove(word);
    GStorage.historyWord.put('cacheList', historyList);
  }

  void onClearHistory() {
    showConfirmDialog(
      context: Get.context!,
      title: const Text('确定清空搜索历史？'),
      onConfirm: () {
        historyList.clear();
        GStorage.historyWord.delete('cacheList');
      },
    );
  }

  @override
  void onClose() {
    _cancelSuggest();
    searchFocusNode.dispose();
    controller.dispose();
    super.onClose();
  }
}
