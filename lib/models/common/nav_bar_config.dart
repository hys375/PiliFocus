import 'package:PiliFocus/models/common/enum_with_label.dart';
import 'package:PiliFocus/pages/fav/view.dart';
import 'package:PiliFocus/pages/home/view.dart';
import 'package:PiliFocus/pages/later/view.dart';
import 'package:PiliFocus/pages/main/library_tab.dart';
import 'package:PiliFocus/pages/mine/view.dart';
import 'package:material_ui/material_ui.dart';

enum NavigationBarType implements EnumWithLabel {
  search(
    '搜索',
    Icon(Icons.search_outlined),
    Icon(Icons.search),
    HomePage(),
  ),
  later(
    '稍后再看',
    Icon(Icons.watch_later_outlined),
    Icon(Icons.watch_later),
    LibraryTab(
      title: '稍后再看',
      icon: Icons.watch_later_outlined,
      child: LaterPage(embedded: true),
    ),
  ),
  favorite(
    '收藏',
    Icon(Icons.star_outline),
    Icon(Icons.star),
    LibraryTab(
      title: '收藏',
      icon: Icons.star_outline,
      child: FavPage(embedded: true),
    ),
  ),
  mine(
    '我的',
    Icon(Icons.person_outline),
    Icon(Icons.person),
    MinePage(),
  ),
  ;

  @override
  final String label;
  final Icon icon;
  final Icon selectIcon;
  final Widget page;

  const NavigationBarType(this.label, this.icon, this.selectIcon, this.page);
}
