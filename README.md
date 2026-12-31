<p align="center">
  <img src="assets/images/logo/logo.png" width="92" alt="PiliFocus 图标">
</p>
<h1 align="center">PiliFocus</h1>
<p align="center"><strong>更加专注的B站三方客户端</strong></p>
<p align="center">基于 Flutter 的第三方哔哩哔哩客户端 · Android 手机和平板 · Windows</p>

原本只想查一下当前急需的内容，或者去看一下喜欢的up主更新没有，结果在首页刷了半小时，连搜索框都没点开。PiliFocus 想解决的就是这件事。

打开应用，首页只有搜索框。**从打开应用到视频结束，沿途都没有推荐流。** 想再安静一点，可以到 **我的 → 设置 → 专注设置** 逐项关掉干扰。

<p align="center">
  <img src="assets/screenshots/Screenshot_2026-12-30-21-14-11-276_org.pilifocus.jpg" width="30%" alt="PiliFocus 首页，中央为搜索框，底部为四个导航入口">
  <img src="assets/screenshots/Screenshot_2026-12-30-21-14-23-314_org.pilifocus.jpg" width="30%" alt="设置首页，专注设置排在第一项">
  <img src="assets/screenshots/Screenshot_2026-12-30-21-14-25-163_org.pilifocus.jpg" width="30%" alt="专注设置示例，保留搜索建议和直播，关闭弹幕、两类评论和消息">
   <img src="assets/screenshots/Screenshot_2026-12-31-09-01-17-146_org.pilifocus.jpg" width="30%" alt="搜索界面示例">
   <img src="assets/screenshots/Screenshot_2026-12-31-09-01-36-557_org.pilifocus.jpg" width="30%" alt="视频播放示例">
</p>



## 哪些入口被移除了？

| 使用场景 | PiliFocus 移除了什么 | 现在会看到什么 |
| --- | --- | --- |
| 打开应用 | 首页推荐流、热门、排行榜、分区浏览、全站动态流 | 主导航固定为「搜索」「稍后再看」「收藏」「我的」 |
| 点进搜索框 | 热搜榜、搜索发现、预填的推荐词 | 自己的搜索历史。开启搜索建议后，输入关键词才出现联想词 |
| 打开视频 | 相关推荐、发现标签、话题跳转 | 当前视频的简介、分 P 和所属合集。评论里的话题和搜索词只显示为文字 |
| 视频播完 | 推荐连播、自动跳集、下一集倒计时 | 停在片尾，等你选择「返回」或「重播」。有后续分集时才出现「下一集」 |
| 看直播 | 直播大厅、热门直播、房间推荐、礼物和榜单入口 | 主动搜索主播，或从 UP 主空间进入直播间，点「播放直播」后开始播放 |

**这些入口在应用里没有恢复开关。**导入旧版首页配置也不会重新打开推荐流。对于指向热门、榜单、动态广场等页面的站内链接，客户端会拦截跳转。具体视频的 BV 号、AV 号和视频链接仍可直接使用。

## 专注设置能关掉什么？

六个开关可以分别调整。第一排右侧的配置保留了搜索建议和直播，关掉了弹幕、两类评论和消息。这样依然能搜到想看的主播，进房间后也能安静地看直播。

| 开关 | 关闭后的效果 |
| --- | --- |
| 搜索建议 | 输入关键词时不再显示联想词，仍可手动提交搜索 |
| 允许观看直播 | 隐藏搜索中的直播分类和 UP 主空间的直播入口，停止正在播放的直播 |
| 允许弹幕 | 同时禁用视频和直播弹幕，包括发送入口和快捷键 |
| 显示视频评论 | 隐藏普通视频的评论区，不再会因不喜欢的评论而闹心 |
| 显示番剧评论 | 单独隐藏番剧评论区，追番时可以避开剧透 |
| 允许消息 | 关闭消息中心、私信和站内转发入口，仍可查看自己的评论记录 |

即使打开评论开关，评论区也默认收起。点「展开评论」才会加载，换集后再次收起。看教程时需要查评论里的勘误，可以临时展开，看完再收起。

## UP 主的空间页也支持自定义

想看近况，可以点进这个人的「动态」，无需浏览所有关注账号的更新。只想留下作品列表，可以在 **我的 → 设置 → UP 主空间设置** 里关闭「UP 主空间扩展」，或单独调整空间栏目。

<p align="center">
  <img src="assets/screenshots/Screenshot_2026-12-30-21-15-38-349_org.pilifocus.jpg" width="32%" alt="UP 主空间默认进入投稿，可直接浏览该作者的视频和合集">
  <img src="assets/screenshots/Screenshot_2026-12-30-21-15-45-580_org.pilifocus.jpg" width="32%" alt="关闭弹幕后的手机直播间，播放控件贴近画面，下方保留房间背景">
  <img src="assets/screenshots/Screenshot_2026-12-31-09-16-43-529_org.pilifocus.jpg" width="32%" alt="up主空间设置页面">
</p>
<p align="center"><sub>左图为 UP 主投稿页。中间关闭了客户端弹幕，保留直播间背景和画面内的播放控件。右边为up主空间设置页面</sub></p>

## 安装与许可

Android 手机和平板使用 APK。Windows x64 可运行 `Setup.exe` 安装，或将便携版 ZIP 完整解压后运行 `PiliFocus.exe`。升级安装版前，请先从系统托盘退出正在运行的 PiliFocus。

PiliFocus 基于 [PiliPlus 源码](https://github.com/bggRGjQaUbCoE/PiliPlus/commit/0295ef0aac1c970264092bd21c8a5127e091afc9) 修改，2026 年 12 月 31 日整理为独立项目。主要改动包括移除推荐流和自动连播、增加专注设置、调整手机和桌面端的导航与播放布局。感谢[上游贡献者](https://github.com/bggRGjQaUbCoE/PiliPlus/graphs/contributors)的工作。

[反馈问题](https://github.com/hys375/PiliFocus/issues) · [构建说明](docs/build.md)

本项目为非官方客户端，仅供学习与测试。视频、直播和账号服务由哔哩哔哩提供。项目采用 [GNU GPL v3](LICENSE) 许可。

## 致谢

- [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) 提供了 PiliFocus 所基于的 Flutter 客户端和播放器实现。
- [PiliPlus-personal](https://github.com/hys375/PiliPlus-personal) 对首页、动态和搜索页的精简，为 PiliFocus 的专注设计提供了参考。
- 感谢 [guozhigq/pilipala](https://github.com/guozhigq/pilipala) 和 [orz12/PiliPalaX](https://github.com/orz12/PiliPalaX) 的开源工作。
- 感谢 [@My-Responsitories](https://github.com/My-Responsitories) 在上游项目中对弹幕、多账号、登录和音视频功能的贡献。
- 感谢 [bilibili-API-collect](https://github.com/SocialSisterYi/bilibili-API-collect) 整理接口资料，以及 [flutter_meedu_videoplayer](https://github.com/zezo357/flutter_meedu_videoplayer)、[media-kit](https://github.com/media-kit/media-kit) 和 [dio](https://pub.dev/packages/dio) 的开发者与维护者。

## 下载

点击[release](https://github.com/hys375/PiliFocus/releases)下载，选择对应的系统版本即可。
