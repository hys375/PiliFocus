import 'package:PiliFocus/pages/setting/models/model.dart';
import 'package:PiliFocus/pages/setting/models/shared_switches.dart';
import 'package:PiliFocus/utils/storage_key.dart';
import 'package:material_ui/material_ui.dart';

const focusSettings = <SettingsModel>[
  SwitchModel(
    title: '搜索建议',
    subtitle: '输入关键词后显示联想词',
    leading: Icon(Icons.search),
    setKey: SettingBoxKey.searchSuggestion,
    defaultVal: true,
  ),
  SwitchModel(
    title: '允许观看直播',
    subtitle: '关闭后隐藏搜索和 UP 主空间的直播入口，并停止直播',
    leading: Icon(Icons.live_tv_outlined),
    setKey: SettingBoxKey.focusLive,
    defaultVal: true,
  ),
  allowDanmakuSwitch,
  ...commentVisibilitySwitches,
  allowMessagesSwitch,
];

const creatorSettings = <SettingsModel>[
  SwitchModel(
    title: 'UP 主空间扩展',
    subtitle: '关闭后仅保留视频投稿、合集和列表',
    leading: Icon(Icons.person_outline),
    setKey: SettingBoxKey.focusSpace,
    defaultVal: true,
  ),
  SwitchModel(
    title: '空间主页',
    subtitle: '展示该 UP 主的个人内容',
    leading: Icon(Icons.home_outlined),
    setKey: SettingBoxKey.focusHome,
    defaultVal: true,
  ),
  SwitchModel(
    title: '空间动态',
    subtitle: '仅展示所选 UP 主的动态',
    leading: Icon(Icons.dynamic_feed_outlined),
    setKey: SettingBoxKey.focusDynamics,
    defaultVal: true,
  ),
  SwitchModel(
    title: '空间课堂',
    subtitle: '有课程时显示课堂',
    leading: Icon(Icons.school_outlined),
    setKey: SettingBoxKey.focusCourses,
    defaultVal: true,
  ),
  SwitchModel(
    title: '空间收藏',
    subtitle: '展示该 UP 主公开的收藏',
    leading: Icon(Icons.star_outline),
    setKey: SettingBoxKey.focusFavorites,
    defaultVal: true,
  ),
  SwitchModel(
    title: '空间追番',
    subtitle: '展示该 UP 主公开的追番',
    leading: Icon(Icons.movie_outlined),
    setKey: SettingBoxKey.focusBangumi,
    defaultVal: true,
  ),
  SwitchModel(
    title: '空间小店',
    leading: Icon(Icons.storefront_outlined),
    setKey: SettingBoxKey.focusSpaceShop,
    defaultVal: true,
  ),
  SwitchModel(
    title: '空间直播入口',
    leading: Icon(Icons.live_tv_outlined),
    setKey: SettingBoxKey.focusSpaceLive,
    defaultVal: true,
    subtitle: '受专注设置中的直播总开关控制',
  ),
  SwitchModel(
    title: '粉丝勋章与勋章墙',
    leading: Icon(Icons.military_tech_outlined),
    setKey: SettingBoxKey.focusSpaceMedal,
    defaultVal: true,
  ),
  SwitchModel(
    title: '预约',
    leading: Icon(Icons.event_outlined),
    setKey: SettingBoxKey.focusSpaceReserve,
    defaultVal: true,
  ),
  SwitchModel(
    title: '视频投稿',
    leading: Icon(Icons.smart_display_outlined),
    setKey: SettingBoxKey.focusSpaceVideo,
    defaultVal: true,
  ),
  SwitchModel(
    title: '合集和列表',
    leading: Icon(Icons.playlist_play),
    setKey: SettingBoxKey.focusSpaceSeries,
    defaultVal: true,
  ),
  SwitchModel(
    title: '充电专属投稿',
    leading: Icon(Icons.electric_bolt_outlined),
    setKey: SettingBoxKey.focusSpacePaid,
    defaultVal: true,
  ),
  SwitchModel(
    title: '音频投稿',
    leading: Icon(Icons.headphones_outlined),
    setKey: SettingBoxKey.focusSpaceAudio,
    defaultVal: true,
  ),
  SwitchModel(
    title: '专栏',
    leading: Icon(Icons.article_outlined),
    setKey: SettingBoxKey.focusSpaceArticle,
    defaultVal: true,
  ),
  SwitchModel(
    title: '图文',
    leading: Icon(Icons.image_outlined),
    setKey: SettingBoxKey.focusSpaceOpus,
    defaultVal: true,
  ),
  SwitchModel(
    title: '漫画',
    leading: Icon(Icons.auto_stories_outlined),
    setKey: SettingBoxKey.focusSpaceComic,
    defaultVal: true,
  ),
  SwitchModel(
    title: '最近投币',
    leading: Icon(Icons.monetization_on_outlined),
    setKey: SettingBoxKey.focusSpaceCoin,
    defaultVal: true,
  ),
  SwitchModel(
    title: '最近点赞',
    leading: Icon(Icons.thumb_up_outlined),
    setKey: SettingBoxKey.focusSpaceLike,
    defaultVal: true,
  ),
  SwitchModel(
    title: '共同关注',
    leading: Icon(Icons.group_outlined),
    setKey: SettingBoxKey.focusSpaceCommon,
    defaultVal: true,
  ),
  SwitchModel(
    title: '空间私信入口',
    leading: Icon(Icons.mail_outline),
    setKey: SettingBoxKey.focusSpaceChat,
    defaultVal: true,
    subtitle: '受消息总开关控制',
  ),
  SwitchModel(
    title: '播放全部',
    leading: Icon(Icons.play_circle_outline),
    setKey: SettingBoxKey.focusSpacePlayAll,
    defaultVal: true,
  ),
];
