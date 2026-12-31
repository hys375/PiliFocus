import 'package:PiliFocus/pages/setting/models/dm_settings.dart';
import 'package:PiliFocus/pages/setting/models/extra_settings.dart';
import 'package:PiliFocus/pages/setting/models/focus_settings.dart';
import 'package:PiliFocus/pages/setting/models/model.dart';
import 'package:PiliFocus/pages/setting/models/play_settings.dart';
import 'package:PiliFocus/pages/setting/models/privacy_settings.dart';
import 'package:PiliFocus/pages/setting/models/reply_settings.dart';
import 'package:PiliFocus/pages/setting/models/style_settings.dart';
import 'package:PiliFocus/pages/setting/models/video_settings.dart';

enum SettingType {
  focusSetting('专注设置'),
  creatorSetting('UP 主空间设置'),
  privacySetting('隐私设置'),
  videoSetting('音视频设置'),
  playSetting('播放器设置'),
  dmSetting('弹幕设置'),
  replySetting('评论设置'),
  styleSetting('外观设置'),
  extraSetting('其它设置'),
  webdavSetting('WebDAV 设置'),
  about('关于'),
  ;

  final String title;
  const SettingType(this.title);

  List<SettingsModel> get settings => switch (this) {
    .focusSetting => focusSettings,
    .creatorSetting => creatorSettings,
    .privacySetting => privacySettings,
    .videoSetting => videoSettings,
    .playSetting => playSettings,
    .dmSetting => dmSettings,
    .replySetting => replySettings,
    .styleSetting => styleSettings,
    .extraSetting => extraSettings,
    .webdavSetting || .about => throw UnimplementedError(),
  };
}
