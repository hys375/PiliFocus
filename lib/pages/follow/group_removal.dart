/// Moving a batch changes the page boundaries. Always read the first page
/// again, and never request deletion until the server confirms it is empty.
Future<int> moveAndDeleteGroup({
  required int tagId,
  required int? expected,
  required bool Function() canEdit,
  required Future<List<int>> Function() firstPage,
  required Future<void> Function(List<int>) move,
  required Future<void> Function() remove,
}) async {
  void checkOwner() {
    if (tagId <= 0 || !canEdit()) throw StateError('分组不可编辑');
  }

  final moved = <int>{};
  for (var retries = 0; ;) {
    checkOwner();
    final ids = (await firstPage()).toSet();
    checkOwner();
    if (ids.isEmpty) {
      if (expected != null && moved.length < expected) {
        throw StateError('分组成员数已变化');
      }
      await remove();
      return moved.length;
    }
    if (ids.any((id) => id <= 0)) throw StateError('成员数据异常');
    if (ids.any(moved.contains)) {
      if (++retries > 2) throw StateError('分组变更尚未生效');
      await Future<void>.delayed(const Duration(milliseconds: 500));
      continue;
    }
    if (expected != null && ids.length + moved.length > expected) {
      throw StateError('分组成员数已变化');
    }
    retries = 0;
    await move(ids.toList());
    moved.addAll(ids);
  }
}
