import 'package:material_ui/material_ui.dart'
    show StatelessWidget, Widget, BuildContext, Scaffold, AppBar, Center, Text;
import 'package:PiliFocus/utils/storage_pref.dart';
import 'package:PiliFocus/pages/article/view.dart';
import 'package:PiliFocus/pages/article_list/view.dart';
import 'package:PiliFocus/pages/audio/view.dart';
import 'package:PiliFocus/pages/blacklist/view.dart';
import 'package:PiliFocus/pages/danmaku_block/view.dart';
import 'package:PiliFocus/pages/dlna/view.dart';
import 'package:PiliFocus/pages/download/download/view.dart';
import 'package:PiliFocus/pages/fan/view.dart';
import 'package:PiliFocus/pages/fav/view.dart';
import 'package:PiliFocus/pages/fav_create/view.dart';
import 'package:PiliFocus/pages/fav_detail/view.dart';
import 'package:PiliFocus/pages/fav_search/view.dart';
import 'package:PiliFocus/pages/follow/view.dart';
import 'package:PiliFocus/pages/follow_search/view.dart';
import 'package:PiliFocus/pages/follow_type/follow_same/view.dart';
import 'package:PiliFocus/pages/follow_type/followed/view.dart';
import 'package:PiliFocus/pages/history/view.dart';
import 'package:PiliFocus/pages/history_search/view.dart';
import 'package:PiliFocus/pages/home/view.dart';
import 'package:PiliFocus/pages/later/view.dart';
import 'package:PiliFocus/pages/later_search/view.dart';
import 'package:PiliFocus/pages/login/view.dart';
import 'package:PiliFocus/pages/main/view.dart';
import 'package:PiliFocus/pages/main_reply/view.dart';
import 'package:PiliFocus/pages/member/view.dart';
import 'package:PiliFocus/pages/member_profile/view.dart';
import 'package:PiliFocus/pages/member_search/view.dart';
import 'package:PiliFocus/pages/member_video_web/archive/view.dart';
import 'package:PiliFocus/pages/member_video_web/season_series/view.dart';
import 'package:PiliFocus/pages/msg_feed_top/at_me/view.dart';
import 'package:PiliFocus/pages/msg_feed_top/like_detail/view.dart';
import 'package:PiliFocus/pages/msg_feed_top/like_me/view.dart';
import 'package:PiliFocus/pages/msg_feed_top/reply_me/view.dart';
import 'package:PiliFocus/pages/msg_feed_top/sys_msg/view.dart';
import 'package:PiliFocus/pages/my_reply/view.dart';
import 'package:PiliFocus/pages/search/view.dart';
import 'package:PiliFocus/pages/search_result/view.dart';
import 'package:PiliFocus/pages/setting/pages/color_select.dart';
import 'package:PiliFocus/pages/setting/pages/display_mode.dart';
import 'package:PiliFocus/pages/setting/pages/font_setting.dart';
import 'package:PiliFocus/pages/setting/pages/logs.dart';
import 'package:PiliFocus/pages/setting/pages/play_speed_set.dart';
import 'package:PiliFocus/pages/setting/view.dart';
import 'package:PiliFocus/pages/settings_search/view.dart';
import 'package:PiliFocus/pages/space_setting/view.dart';
import 'package:PiliFocus/pages/sponsor_block/view.dart';
import 'package:PiliFocus/pages/subscription/view.dart';
import 'package:PiliFocus/pages/subscription_detail/view.dart';
import 'package:PiliFocus/pages/video/view.dart';
import 'package:PiliFocus/pages/webview/view.dart';
import 'package:PiliFocus/pages/whisper/view.dart';
import 'package:PiliFocus/pages/whisper_detail/view.dart';
import 'package:get/get.dart';

class Routes {
  static final List<GetPage<dynamic>> getPages = [
    GetPage(name: '/', page: () => const MainApp()),
    // 搜索首页
    GetPage(name: '/home', page: () => const HomePage()),
    // 视频详情
    GetPage(name: '/videoV', page: () => const VideoDetailPageV()),
    //
    GetPage(name: '/webview', page: () => const WebviewPage()),
    // 设置
    GetPage(name: '/setting', page: () => const SettingPage()),
    //
    GetPage(name: '/fav', page: () => const FavPage()),
    //
    GetPage(name: '/favDetail', page: () => const FavDetailPage()),
    // 稍后再看
    GetPage(name: '/later', page: () => const LaterPage()),
    // 历史记录
    GetPage(name: '/history', page: () => const HistoryPage()),
    // 搜索页面
    GetPage(name: '/search', page: () => const SearchPage()),
    // 搜索结果
    GetPage(name: '/searchResult', page: () => const SearchResultPage()),
    // 关注
    GetPage(name: '/follow', page: () => const FollowPage()),
    // 粉丝
    GetPage(name: '/fan', page: () => const FansPage()),
    // 用户中心
    GetPage(name: '/member', page: () => const MemberPage()),
    GetPage(name: '/memberSearch', page: () => const MemberSearchPage()),
    //
    GetPage(name: '/blackListPage', page: () => const BlackListPage()),
    GetPage(name: '/colorSetting', page: () => const ColorSelectPage()),
    GetPage(name: '/fontSetting', page: () => const FontSettingPage()),
    // 屏幕帧率
    GetPage(name: '/displayModeSetting', page: () => const SetDisplayMode()),
    //
    GetPage(name: '/articlePage', page: () => const ArticlePage()),

    // 历史记录搜索
    GetPage(name: '/playSpeedSet', page: () => const PlaySpeedPage()),
    // 收藏搜索
    GetPage(name: '/favSearch', page: () => const FavSearchPage()),
    GetPage(name: '/historySearch', page: () => const HistorySearchPage()),
    GetPage(name: '/laterSearch', page: () => const LaterSearchPage()),
    GetPage(name: '/followSearch', page: () => const FollowSearchPage()),
    // 消息页面
    GetPage(
      name: '/whisper',
      page: () =>
          Pref.focusMessages ? const WhisperPage() : const _MessagesClosed(),
    ),
    // 私信详情
    GetPage(
      name: '/whisperDetail',
      page: () => Pref.focusMessages
          ? const WhisperDetailPage()
          : const _MessagesClosed(),
    ),
    // 回复我的
    GetPage(
      name: '/replyMe',
      page: () =>
          Pref.focusMessages ? const ReplyMePage() : const _MessagesClosed(),
    ),
    // @我的
    GetPage(
      name: '/atMe',
      page: () =>
          Pref.focusMessages ? const AtMePage() : const _MessagesClosed(),
    ),
    // 收到的赞
    GetPage(
      name: '/likeMe',
      page: () =>
          Pref.focusMessages ? const LikeMePage() : const _MessagesClosed(),
    ),
    // 系统消息
    GetPage(
      name: '/sysMsg',
      page: () =>
          Pref.focusMessages ? const SysMsgPage() : const _MessagesClosed(),
    ),
    // 登录页面
    GetPage(name: '/loginPage', page: () => const LoginPage()),
    // 日志
    GetPage(name: '/logs', page: () => const LogsPage()),
    // 订阅
    GetPage(name: '/subscription', page: () => const SubPage()),
    // 订阅详情
    GetPage(name: '/subDetail', page: () => const SubDetailPage()),
    // 弹幕屏蔽管理
    GetPage(name: '/danmakuBlock', page: () => const DanmakuBlockPage()),
    GetPage(name: '/sponsorBlock', page: () => const SponsorBlockPage()),
    GetPage(name: '/createFav', page: () => const CreateFavPage()),
    GetPage(name: '/editProfile', page: () => const EditProfilePage()),
    GetPage(name: '/settingsSearch', page: () => const SettingsSearchPage()),
    GetPage(name: '/articleList', page: () => const ArticleListPage()),
    GetPage(name: '/spaceSetting', page: () => const SpaceSettingPage()),
    GetPage(name: '/msgLikeDetail', page: () => const LikeDetailPage()),
    GetPage(name: '/audio', page: () => const AudioPage()),
    GetPage(name: '/mainReply', page: () => const MainReplyPage()),
    GetPage(name: '/followed', page: () => const FollowedPage()),
    GetPage(name: '/sameFollowing', page: () => const FollowSamePage()),
    GetPage(name: '/download', page: () => const DownloadPage()),
    GetPage(name: '/dlna', page: () => const DLNAPage()),
    GetPage(name: '/myReply', page: () => const MyReply()),
    GetPage(name: '/videoWeb', page: () => const MemberVideoWeb()),
    GetPage(name: '/ssWeb', page: () => const MemberSSWeb()),
  ];
}

class _MessagesClosed extends StatelessWidget {
  const _MessagesClosed();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: const Center(child: Text('已关闭消息')),
  );
}
