import 'package:PiliFocus/pages/fav/article/view.dart';
import 'package:PiliFocus/pages/fav/cheese/view.dart';
import 'package:PiliFocus/pages/fav/note/view.dart';
import 'package:PiliFocus/pages/fav/pgc/view.dart';
import 'package:PiliFocus/pages/fav/video/view.dart';
import 'package:material_ui/material_ui.dart';

enum FavTabType {
  video('视频', FavVideoPage()),
  bangumi('追番', FavPgcPage(type: 1)),
  cinema('追剧', FavPgcPage(type: 2)),
  article('专栏', FavArticlePage()),
  note('笔记', FavNotePage()),
  cheese('课堂', FavCheesePage()),
  ;

  final String title;
  final Widget page;
  const FavTabType(this.title, this.page);
}
