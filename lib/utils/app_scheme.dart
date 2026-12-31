// ignore_for_file: constant_identifier_names

import 'dart:async' show StreamSubscription;

import 'package:PiliFocus/grpc/bilibili/app/listener/v1.pbenum.dart'
    show PlaylistSource;
import 'package:PiliFocus/http/search.dart';
import 'package:PiliFocus/models/common/fav_type.dart';
import 'package:PiliFocus/models/common/video/source_type.dart';
import 'package:PiliFocus/pages/article/view.dart';
import 'package:PiliFocus/pages/audio/view.dart';
import 'package:PiliFocus/pages/fan/view.dart';
import 'package:PiliFocus/pages/follow/view.dart';
import 'package:PiliFocus/pages/follow_type/followed/view.dart';
import 'package:PiliFocus/pages/subscription_detail/view.dart';
import 'package:PiliFocus/pages/video/reply_reply/view.dart';
import 'package:PiliFocus/utils/bili_utils.dart';
import 'package:PiliFocus/utils/desktop/window_controller.dart';
import 'package:PiliFocus/utils/id_utils.dart';
import 'package:PiliFocus/utils/page_utils.dart';
import 'package:PiliFocus/utils/parse_string.dart';
import 'package:PiliFocus/utils/platform_utils.dart';
import 'package:PiliFocus/utils/reply_scheme_helper.dart';
import 'package:PiliFocus/utils/request_utils.dart';
import 'package:PiliFocus/utils/url_utils.dart';
import 'package:PiliFocus/utils/utils.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

abstract final class PiliScheme {
  static late AppLinks appLinks;
  static StreamSubscription? listener;
  static final uriDigitRegExp = RegExp(r'/(\d+)');
  static final _prefixRegex = RegExp(r'^\S+://');

  static void init() {
    // Register our protocol only on Windows platform
    // registerProtocolHandler('bilibili');
    appLinks = AppLinks();

    listener?.cancel();
    listener = appLinks.uriLinkStream.listen(
      PlatformUtils.isDesktop ? _desktopRoutePush : routePush,
    );
  }

  static Future<bool> _desktopRoutePush(Uri uri) {
    WindowController.instance.window
      ?..show()
      ..focus();
    return routePush(uri);
  }

  static int? _videoProgress(Map<String, String> queryParameters) {
    if (queryParameters['start_progress'] case final p?) {
      return int.tryParse(p);
    } else if (queryParameters['dm_progress'] case final p?) {
      if (int.tryParse(p) case final progress?) {
        // 弹幕定位：与官方客户端一致，提前 3 秒
        return progress > 3000 ? progress - 3000 : 0;
      }
    } else if (queryParameters['t'] case final t0?) {
      if (double.tryParse(t0) case final t1?) {
        return (t1 * 1000).toInt();
      }
    }
    return null;
  }

  static Future<bool> routePushFromUrl(
    String url, {
    bool selfHandle = false,
    bool off = false,
    Map? parameters,
  }) {
    try {
      if (url.startsWith('//')) {
        url = 'https:$url';
      } else if (!_prefixRegex.hasMatch(url)) {
        url = 'https://$url';
      }
      return routePush(
        Uri.parse(url),
        selfHandle: selfHandle,
        off: off,
        parameters: parameters,
      );
    } catch (_) {
      return Future.syncValue(false);
    }
  }

  static bool _isBiliHost(String host) =>
      host == bilibili || host.endsWith('.$bilibili');

  // Use the same guard for pasted links, OS intents and in-app web navigation.
  // Returning true consumes the link so that callers cannot fall back to a browser.
  static bool discoveryClosed() {
    SmartDialog.showToast('PiliFocus 已关闭此内容入口');
    return true;
  }

  static bool blockDiscovery(Uri? uri) =>
      uri != null && isDiscovery(uri) && discoveryClosed();

  // Bilibili's web player, space and search pages embed recommendations.
  // They must never be used as a fallback in the internal browser.
  static bool isFeedWebPage(Uri uri) {
    if (isDiscovery(uri)) return true;
    if (uri.scheme != 'https' && uri.scheme != 'http') return false;
    final host = uri.host.replaceFirst(RegExp(r'\.$'), '');
    if (host == bilibili_space ||
        host == bilibili_search ||
        host == 'player.bilibili.com') {
      return true;
    }
    if (!{bilibili, 'www.$bilibili', 'm.$bilibili'}.contains(host)) {
      return false;
    }
    final first = uri.pathSegments
        .map((s) => s.toLowerCase())
        .skipWhile((s) => s.isEmpty || s == 'h5' || s == 'mobile')
        .firstOrNull;
    return const {
      'video',
      'bangumi',
      'cheese',
      'space',
      'v',
      'medialist',
      'read',
      'festival',
      'blackboard',
    }.contains(first);
  }

  static bool isDiscovery(Uri uri) {
    final host = uri.host.replaceFirst(RegExp(r'\.$'), '');
    final parts = uri.pathSegments
        .where((s) => s.isNotEmpty)
        .map((s) => s.toLowerCase())
        .toList();
    const feeds = {
      'dynamic',
      'dynamics',
      'following',
      'opus',
      'album',
      'topic',
      'topic-detail',
      'live',
      'livearea',
      'rank',
      'ranking',
      'popular',
      'hot',
      'trending',
      'recommend',
      'recommendation',
      'rcmd',
      'story',
      'pegasus',
      'tag',
      'top',
      'weekly',
      'feed',
      'channel',
      'zone',
      'region',
      'bubble',
      'tribee',
      'match',
      'game',
      'vote',
      'festival',
      'activity',
    };
    if (uri.scheme == 'bilibili') {
      if (host == 'browser') {
        final target = Uri.tryParse(uri.queryParameters['url'] ?? '');
        return target == null ||
            !{'http', 'https'}.contains(target.scheme) ||
            isDiscovery(target);
      }
      if (host == 'comment') {
        return BiliUtils.isDynOrArticle(parts.elementAtOrNull(1));
      }
      if (host == 'space') return parts.any(feeds.contains);
      if (host == 'pgc') return parts.contains('theater');
      if (host == 'main' || host == 'root') return parts.any(feeds.contains);
      if (!_isBiliHost(host)) {
        return feeds.contains(host) ||
            const {
              'home',
              'music',
              'pegasus',
              'story',
              'tag',
              'catalog',
              'cliparea',
              'forward',
              'advertise',
            }.contains(host);
      }
    }
    if (host == 'bilibili.cn' ||
        host.endsWith('.bilibili.cn') ||
        host == 'bilibili.tv' ||
        host.endsWith('.bilibili.tv')) {
      return true;
    }
    if (!_isBiliHost(host)) return false;
    if (host.endsWith('.live.bilibili.com') ||
        host.endsWith('.t.bilibili.com')) {
      return true;
    }
    if (host == bilibili_search) {
      return (uri.queryParameters['keyword'] ?? '').trim().isEmpty;
    }
    if (host == bilibili_space) {
      return parts.isEmpty ||
          parts.any((p) => feeds.contains(p) && p != 'channel');
    }
    if (const {
      't',
      'live',
      'dynamic',
      'music',
      'game',
      'mall',
      'space-dynamic',
      'manga',
      'activity',
      'feeds',
      'ranking',
      'topic',
      'bangumi',
    }.contains(host.split('.').first)) {
      return true;
    }
    if (!{bilibili, 'www.$bilibili', 'm.$bilibili'}.contains(host)) {
      return false;
    }
    final path = parts.skipWhile((p) => p == 'h5' || p == 'mobile');
    final first = path.firstOrNull;
    if (first == null || feeds.contains(first)) return true;
    if (first == 's' && path.elementAtOrNull(1) == 'video') return true;
    if (first == 'video' && path.length < 2) return true;
    if (first == 'read') {
      return path.length < 2 ||
          !RegExp(r'^(cv[0-9]+|readlist)$').hasMatch(path.elementAt(1));
    }
    if (first == 'blackboard' && path.elementAtOrNull(1) != 'disablelink') {
      return path.any((p) => p.startsWith('activity') || p.startsWith('topic'));
    }
    if (first == 'v') return path.elementAtOrNull(1) != 'video';
    if (first == 'space') return path.any(feeds.contains);
    if (first == 'comment') {
      return BiliUtils.isDynOrArticle(uri.queryParameters['pageType']);
    }
    if (first == 'bangumi' || first == 'cheese') return !path.contains('play');
    return const {
      'index.html',
      'index',
      'home',
      'anime',
      'guochuang',
      'movie',
      'tv',
      'documentary',
      'blackboard-activity',
      'list',
      'search',
      'videozone',
    }.contains(first);
  }

  /// 路由跳转
  static Future<bool> routePush(
    Uri uri, {
    bool selfHandle = false,
    bool off = false,
    Map? parameters,
  }) async {
    // if (kDebugMode) debugPrint('onAppLink: $uri');

    final String scheme = uri.scheme;
    final String host = uri.host;
    final String path = uri.path;

    if (blockDiscovery(uri)) return true;
    switch (scheme) {
      case 'bilibili':
        switch (host) {
          case 'root':
            Get.key.currentState!.popUntil(
              (Route<dynamic> route) => route.isFirst,
            );
            return true;
          case 'pgc':
            // bilibili://pgc/season/ep/123456?h5_awaken_params=random
            String? id = uriDigitRegExp.firstMatch(path)?.group(1);
            if (id != null) {
              bool isEp = path.contains('/ep/');
              PageUtils.viewPgc(
                seasonId: isEp ? null : id,
                epId: isEp ? .parse(id) : null,
                progress: _videoProgress(uri.queryParameters),
              );
              return true;
            }
            return false;
          case 'space':
            // bilibili://space/12345678?frommodule=XX&h5awaken=random
            String? mid = uriDigitRegExp.firstMatch(path)?.group(1);
            if (mid != null) {
              if (path.startsWith('/realname')) {
                RequestUtils.showUserRealName(mid);
                return true;
              }
              PageUtils.toDupNamed('/member?mid=$mid', off: off);
              return true;
            }
            return false;
          case 'video':
            // bilibili://video/12345678?page=0&h5awaken=random
            // bilibili://video/12345678?dm_progress=123000&cid=12345678&dmid=12345678
            // bilibili://video/{aid}/?comment_root_id=***&comment_secondary_id=***
            final queryParameters = uri.queryParameters;
            final (rootRpId, secondRpId) = parseCommentId(queryParameters);
            final aid = uriDigitRegExp.firstMatch(path)?.group(1);
            final bvid = IdUtils.bvRegex.firstMatch(path)?.group(0);
            if (aid != null || bvid != null) {
              final cid = queryParameters['cid'];
              if (cid != null) {
                PageUtils.toVideoPage(
                  aid: aid != null ? int.parse(aid) : null,
                  bvid: bvid,
                  cid: int.parse(cid),
                  progress: _videoProgress(queryParameters),
                  off: off,
                  rootRpId: rootRpId,
                  secondRpId: secondRpId,
                  dimension: null,
                );
              } else {
                videoPush(
                  aid != null ? int.parse(aid) : null,
                  bvid,
                  off: off,
                  progress: _videoProgress(queryParameters),
                  rootRpId: rootRpId,
                  secondRpId: secondRpId,
                );
              }
              return true;
            }
            return false;
          case 'bangumi':
            // bilibili://bangumi/season/12345678?h5_awaken_params=random
            if (path.startsWith('/season')) {
              String? seasonId = uriDigitRegExp.firstMatch(path)?.group(1);
              if (seasonId != null) {
                PageUtils.viewPgc(seasonId: seasonId, epId: null);
                return true;
              }
            }
            return false;
          case 'search':
            final keyword = uri.queryParameters['keyword']?.trim();
            if (keyword != null && keyword.isNotEmpty) {
              PageUtils.toDupNamed(
                '/searchResult',
                parameters: {'keyword': keyword},
                off: off,
              );
              return true;
            }
            Get.toNamed('/search');
            return true;
          case 'article':
            // bilibili://article/40679479?jump_opus=1&jump_opus_type=1&opus_type=article&h5awaken=random
            String? id = uriDigitRegExp.firstMatch(path)?.group(1);
            if (id != null) {
              ArticlePage.toArticlePage(
                id: id,
                type: .read,
                off: off,
              );
              return true;
            }
            return false;
          case 'comment':
            if (path.startsWith("/detail/") || path.startsWith("/msg_fold/")) {
              // bilibili://comment/detail/17/832703053858603029/238686570016/?subType=0&anchor=238686628816&showEnter=1&extraIntentId=0&scene=1&enterName=%E6%9F%A5%E7%9C%8B%E5%8A%A8%E6%80%81%E8%AF%A6%E6%83%85&enterUri=bilibili://following/detail/832703053858603029
              // bilibili://comment/msg_fold/1/22222/33333/11111/?enterUri=bilibili://video/22222 //(aid)
              // bilibili://comment/msg_fold/11/22222/33333/11111/?enterUri=bilibili://following/detail/44444 (dynId)
              final pathSegs = uri.pathSegments;
              final queryParams = uri.queryParameters;
              final type = int.parse(pathSegs[1]); // business_id
              final oid = pathSegs[2]; // subject_id
              final rootRpId = int.parse(pathSegs[3]); // root_id // target_id
              final anchor = queryParams['anchor']; // comment_secondary_id
              final secondRpId = anchor != null ? int.tryParse(anchor) : null;
              if (BiliUtils.isDynOrArticle(type)) return discoveryClosed();
              if (type == 1) {
                videoPush(
                  int.parse(oid),
                  null,
                  rootRpId: rootRpId,
                  secondRpId: secondRpId,
                );
              } else {
                // TODO:
                final enterUri = queryParams['enterUri'];
                VideoReplyReplyPanel.toReply(
                  oid: int.parse(oid),
                  rootId: rootRpId,
                  rpId: secondRpId,
                  type: type,
                  uri: enterUri == null ? null : Uri.tryParse(enterUri),
                );
              }
              return true;
            }
            return false;
          case 'medialist':
            String? mediaId = uriDigitRegExp.firstMatch(path)?.group(1);
            if (mediaId != null) {
              PageUtils.toDupNamed(
                '/favDetail',
                parameters: {
                  'mediaId': mediaId,
                  'heroTag': Utils.makeHeroTag(mediaId),
                },
                off: off,
              );
              return true;
            }
            return false;
          // bilibili://browser/?url=https%3A%2F%2Fwww.bilibili.com%2F
          case 'browser':
            final target = Uri.tryParse(uri.queryParameters['url'] ?? '');
            if (target == null || !{'http', 'https'}.contains(target.scheme)) {
              return discoveryClosed();
            }
            return routePush(
              target,
              selfHandle: selfHandle,
              off: off,
              parameters: parameters,
            );
          case 'cheese':
            // bilibili://cheese/season/123456
            String? seasonId = uriDigitRegExp.firstMatch(path)?.group(1);
            if (seasonId != null) {
              PageUtils.viewPugv(seasonId: seasonId);
              return true;
            }
            return false;
          case 'history':
            Get.toNamed('/history');
            return true;
          case 'main':
            if (path.startsWith('/favorite')) {
              final tab = uri.queryParameters['tab'];
              int index = 0;
              if (tab != null) {
                try {
                  index = FavTabType.values.byName(tab).index;
                } catch (e) {
                  if (kDebugMode) debugPrint('favorite jump: $e');
                }
              }
              Get.toNamed('/fav', arguments: index);
              return true;
            }
            return false;
          case 'login':
            Get.toNamed('/loginPage');
            return true;
          case 'music':
            if (path.startsWith('/playlist/')) {
              final mediaId = uriDigitRegExp.firstMatch(path)?.group(1);
              if (mediaId != null) {
                Get.toNamed(
                  '/favDetail',
                  parameters: {
                    'mediaId': mediaId,
                    'heroTag': Utils.makeHeroTag(mediaId),
                  },
                );
                return true;
              }
            }
            return false;
          case 'download':
            Get.toNamed('/download');
            return true;
          default:
            if (!selfHandle) {
              // if (kDebugMode) debugPrint('$uri');
              SmartDialog.showToast('未知路径:$uri，请截图反馈给开发者');
            }
            return false;
        }
      case 'http' || 'https':
        return _fullPathPush(
          uri,
          selfHandle: selfHandle,
          off: off,
          parameters: parameters,
        );
      default:
        final aid = IdUtils.avRegexExact.matchAsPrefix(path)?.group(1);
        final bvid = IdUtils.bvRegexExact.matchAsPrefix(path)?.group(0);
        if (aid != null || bvid != null) {
          videoPush(
            aid != null ? int.parse(aid) : null,
            bvid,
            off: off,
          );
          return true;
        }
        if (!selfHandle) {
          // if (kDebugMode) debugPrint('$uri');
          SmartDialog.showToast('未知路径:$uri，请截图反馈给开发者');
        }
        return false;
    }
  }

  static const b23_tv = 'b23.tv';
  static const bili2233_cn = 'bili2233.cn';
  static const bilibili = 'bilibili.com';
  static const bilibili_space = 'space.$bilibili';
  static const bilibili_search = 'search.$bilibili';

  static Future<bool> _fullPathPush(
    Uri uri, {
    bool selfHandle = false,
    bool off = false,
    Map? parameters,
  }) async {
    // https://m.bilibili.com/bangumi/play/ss39708
    // https | m.bilibili.com | /bangumi/play/ss39708

    String host = uri.host;

    void launchURL() {
      if (!selfHandle) {
        _toWebview(uri.toString(), off, parameters);
      }
    }

    final redirect = host == b23_tv || host == bili2233_cn;

    if (!_isBiliHost(host) && !redirect) {
      launchURL();
      return false;
    }

    // redirect
    if (redirect) {
      String? redirectUrl = await UrlUtils.parseRedirectUrl(uri.toString());
      if (redirectUrl != null) {
        uri = Uri.parse(redirectUrl);
        if (blockDiscovery(uri)) return true;
        host = uri.host;
      } else {
        SmartDialog.showToast('短链接解析失败');
        return true;
      }
    }

    if (!_isBiliHost(host)) {
      launchURL();
      return false;
    }

    final path = uri.path;
    late final queryParameters = uri.queryParameters;

    if (host == bilibili_space) {
      void toType({
        required String mid,
        required String? type,
      }) {
        switch (type) {
          case 'follow':
            FollowPage.toFollowPage(mid: mid);
            break;
          case 'fans':
            FansPage.toFansPage(mid: mid);
            break;
          case 'followed':
            FollowedPage.toFollowedPage(mid: mid);
            break;
          default:
            PageUtils.toDupNamed('/member?mid=$mid', off: off);
        }
      }

      // space.bilibili.com/h5/follow?mid={{mid}}&type={{type}}
      if (path.startsWith('/h5/follow')) {
        final mid = queryParameters['mid'];
        final type = queryParameters['type'];
        if (mid != null) {
          toType(mid: mid, type: type);
          return true;
        }
      }

      // space.bilibili.com/{{uid}}/lists/{{season_id}}
      // space.bilibili.com/{{uid}}/lists?sid={{season_id}}
      // space.bilibili.com/{{uid}}/channel/collectiondetail?sid={{season_id}}
      final sid =
          queryParameters['sid'] ??
          RegExp(r'lists/(\d+)').firstMatch(path)?.group(1);
      if (sid != null) {
        SubDetailPage.toSubDetailPage(int.parse(sid));
        return true;
      }

      // space.bilibili.com/{{mid}}/relation/{{type}}
      final mid = uriDigitRegExp.firstMatch(path)?.group(1);
      final type = RegExp(r'relation/([a-z]+)').firstMatch(path)?.group(1);
      if (mid != null) {
        toType(mid: mid, type: type);
        return true;
      }
      launchURL();
      return false;
    } else if (host == bilibili_search) {
      String? keyword = uri.queryParameters['keyword']?.trim();
      if (keyword != null && keyword.isNotEmpty) {
        PageUtils.toDupNamed(
          '/searchResult',
          parameters: {'keyword': keyword},
          off: off,
        );
        return true;
      }
      launchURL();
      return false;
    }

    final pathSegments = uri.pathSegments;
    if (pathSegments.isEmpty) {
      launchURL();
      return false;
    }
    final first = pathSegments.first;
    final String? area = const ['mobile', 'h5', 'v'].contains(first)
        ? pathSegments.elementAtOrNull(1)
        : first;
    // if (kDebugMode) debugPrint('area: $area');
    switch (area) {
      case 'note' || 'note-app':
        String? id = uri.queryParameters['cvid'];
        if (id != null) {
          ArticlePage.toArticlePage(
            id: id,
            type: .read,
            off: off,
          );
          return true;
        }
        launchURL();
        return false;
      case 'playlist':
        // http://m.bilibili.com/playlist/pl12345678?bvid=BVxxxxxxxx&page_type=4
        String? mediaId = RegExp(
          r'/pl(\d+)',
          caseSensitive: false,
        ).firstMatch(path)?.group(1);
        String? bvid =
            uri.queryParameters['bvid'] ??
            IdUtils.bvRegex.firstMatch(path)?.group(0);
        if (bvid != null) {
          if (mediaId != null) {
            final res = await SearchHttp.ab2cWithDimension(bvid: bvid);
            final cid = res?.cid;
            if (cid != null) {
              PageUtils.toVideoPage(
                bvid: bvid,
                cid: cid,
                dimension: res!.dimension,
                // title: res.title,
                extraArguments: {
                  'sourceType': SourceType.playlist,
                  'favTitle': '播放列表',
                  'mediaId': mediaId,
                  'desc': true,
                  'isContinuePlaying': true,
                },
              );
            }
          } else {
            videoPush(null, bvid, off: off);
          }
          return true;
        }
        launchURL();
        return false;
      case 'bangumi':
        // www.bilibili.com/bangumi/play/ep{eid}?start_progress={offset}&thumb_up_dm_id={dmid}
        // if (kDebugMode) debugPrint('番剧');
        bool hasMatch = PageUtils.viewPgcFromUri(
          path,
          progress: _videoProgress(uri.queryParameters),
        );
        if (hasMatch) {
          return true;
        }
        launchURL();
        return false;
      case 'video':
        // if (kDebugMode) debugPrint('投稿');
        final res = IdUtils.matchAvorBv(input: path);
        if (res.isNotEmpty) {
          final queryParameters = uri.queryParameters;
          final part = queryParameters['p'];
          final (rootRpId, secondRpId) = parseCommentId(queryParameters);
          videoPush(
            res.av,
            res.bv,
            off: off,
            progress: _videoProgress(queryParameters),
            part: part,
            rootRpId: rootRpId,
            secondRpId: secondRpId,
          );
          return true;
        }
        launchURL();
        return false;
      case 'read':
        if (path.contains('readlist')) {
          String? id = RegExp(
            r'/rl(\d+)',
            caseSensitive: false,
          ).firstMatch(path)?.group(1);
          if (id != null) {
            PageUtils.toDupNamed(
              '/articleList',
              parameters: {'id': id},
              off: off,
            );
            return true;
          }
          launchURL();
          return false;
        }
        // if (kDebugMode) debugPrint('专栏');
        String? id = RegExp(
          r'cv(\d+)',
          caseSensitive: false,
        ).firstMatch(path)?.group(1);
        if (id != null) {
          ArticlePage.toArticlePage(
            id: id,
            type: .read,
            off: off,
          );
          return true;
        }
        launchURL();
        return false;
      case 'space':
        // if (kDebugMode) debugPrint('个人空间');
        String? mid = uriDigitRegExp.firstMatch(path)?.group(1);
        if (mid != null) {
          PageUtils.toDupNamed(
            '/member?mid=$mid',
            off: off,
          );
          return true;
        }
        launchURL();
        return false;
      case 'medialist':
        String? mediaId = RegExp(r'/ml(\d+)').firstMatch(path)?.group(1);
        if (mediaId != null) {
          PageUtils.toDupNamed(
            '/favDetail',
            parameters: {
              'mediaId': mediaId,
              'heroTag': Utils.makeHeroTag(mediaId),
            },
            off: off,
          );
          return true;
        }
        launchURL();
        return false;
      case 'comment':
        // https://www.bilibili.com/h5/comment/sub?oid=123456&pageType=1&root=87654321
        // https://www.bilibili.com/h5/comment/sub?oid=***&pageType=***&root=***&comment_secondary_id=***
        final queryParameters = uri.queryParameters;
        final oid = queryParameters['oid'];
        final root = queryParameters['root'];
        final pageType = queryParameters['pageType'];
        final commentSecondaryId = queryParameters[secondRpIdKey];
        if (oid != null && root != null) {
          final rootRpId = int.tryParse(root);
          final secondRpId = commentSecondaryId != null
              ? int.tryParse(commentSecondaryId)
              : null;
          if (BiliUtils.isDynOrArticle(pageType)) return discoveryClosed();
          if (int.tryParse(oid) == null) return false;
          videoPush(
            int.parse(oid),
            null,
            rootRpId: rootRpId,
            secondRpId: secondRpId,
          );
          return true;
        }
        launchURL();
        return false;
      case 'cheese':
        // https://www.bilibili.com/cheese/play/ss123456
        bool hasMatch = PageUtils.viewPgcFromUri(path, isPgc: false);
        if (hasMatch) {
          return true;
        }
        launchURL();
        return false;
      case 'audio':
        // https://www.bilibili.com/audio/au123456
        String? oid = RegExp(
          r'/au(\d+)',
          caseSensitive: false,
        ).firstMatch(path)?.group(1);
        if (oid != null) {
          AudioPage.toAudioPage(
            itemType: 3,
            oid: int.parse(oid),
            from: PlaylistSource.AUDIO_CARD,
          );
          return true;
        }
        launchURL();
        return false;
      default:
        final res = IdUtils.matchAvorBv(input: area?.split('?').first);
        if (res.isNotEmpty) {
          videoPush(
            res.av,
            res.bv,
            off: off,
          );
          return true;
        }
        launchURL();
        return false;
    }
  }

  static void _toWebview(
    String url,
    bool off,
    Map? parameters,
  ) {
    PageUtils.toDupNamed(
      '/webview',
      parameters: {
        'url': url,
        ...?parameters,
      },
      off: off,
    );
  }

  // 投稿跳转
  static Future<void> videoPush(
    int? aid,
    String? bvid, {
    bool showDialog = true,
    bool off = false,
    int? progress, // milliseconds
    String? part,
    int? rootRpId,
    int? secondRpId,
  }) async {
    try {
      aid ??= IdUtils.bv2av(bvid!);
      bvid ??= IdUtils.av2bv(aid);
      if (showDialog) {
        SmartDialog.showLoading<dynamic>(msg: '获取中...');
      }
      final res = await SearchHttp.ab2cWithDimension(
        bvid: bvid,
        aid: aid,
        part: parseIntOrNull(part),
      );
      final cid = res?.cid;
      if (showDialog) {
        SmartDialog.dismiss();
      }
      if (cid != null) {
        PageUtils.toVideoPage(
          aid: aid,
          bvid: bvid,
          cid: cid,
          progress: progress,
          off: off,
          dimension: res!.dimension,
          // title: res.title,
          rootRpId: rootRpId,
          secondRpId: secondRpId,
        );
      }
    } catch (e) {
      SmartDialog.dismiss();
      SmartDialog.showToast('video获取失败: $e');
    }
  }
}
