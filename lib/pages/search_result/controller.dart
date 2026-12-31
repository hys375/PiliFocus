import 'package:PiliFocus/models/common/search/search_type.dart';
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:get/get.dart';

class SearchResultController extends GetxController {
  SearchResultController({this.fromSearch = false});

  final bool fromSearch;
  bool get allowLive =>
      fromSearch && Pref.focusLive && keyword.trim().isNotEmpty;

  String keyword = Get.parameters['keyword'] ?? '';

  RxList<int> count = List.filled(SearchType.values.length, -1).obs;

  RxInt toTopIndex = (-1).obs;

  @override
  void onClose() {
    toTopIndex.close();
    super.onClose();
  }
}
