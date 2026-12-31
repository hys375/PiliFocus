import 'package:PiliFocus/models/common/enum_with_label.dart';

enum MineTabType implements EnumWithLabel {
  favorite('我的收藏'),
  history('观看记录');

  static const Set<MineTabType> kDefault = {.favorite, .history};

  @override
  final String label;

  const MineTabType(this.label);
}
