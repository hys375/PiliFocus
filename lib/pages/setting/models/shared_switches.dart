import 'package:PiliFocus/pages/setting/models/model.dart';
import 'package:PiliFocus/utils/storage_key.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart';

const allowDanmakuSwitch = SwitchModel(
  title: '允许弹幕',
  subtitle: '关闭后禁用视频和直播弹幕，包括发送与快捷键',
  leading: Icon(Icons.subtitles_outlined),
  setKey: SettingBoxKey.focusDanmaku,
  defaultVal: true,
);

const commentVisibilitySwitches = <SwitchModel>[
  SwitchModel(
    title: '显示视频评论',
    subtitle: '默认收起，点击展开后加载',
    leading: Icon(MdiIcons.commentTextOutline),
    setKey: SettingBoxKey.showVideoReply,
    defaultVal: true,
  ),
  SwitchModel(
    title: '显示番剧评论',
    subtitle: '默认收起，点击展开后加载',
    leading: Icon(MdiIcons.commentTextOutline),
    setKey: SettingBoxKey.showBangumiReply,
    defaultVal: true,
  ),
];

const allowMessagesSwitch = SwitchModel(
  title: '允许消息',
  subtitle: '关闭消息中心、私信和站内转发入口',
  leading: Icon(Icons.notifications_outlined),
  setKey: SettingBoxKey.focusMessages,
  defaultVal: true,
);
