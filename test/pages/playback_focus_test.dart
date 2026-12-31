import 'package:PiliFocus/models_new/video/video_detail/episode.dart';
import 'package:PiliFocus/pages/video/adjacent_episode.dart';
import 'package:PiliFocus/pages/video/widgets/folded_comments.dart';
import 'package:PiliFocus/pages/video/widgets/playback_end_panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final first = BaseEpisodeItem(cid: 1);
  final last = BaseEpisodeItem(cid: 2);
  final items = [first, BaseEpisodeItem(), first, last];

  test('manual episode navigation stops at both ends and skips duplicates', () {
    expect(adjacentEpisode(items, 1), last);
    expect(adjacentEpisode(items, 2), isNull);
    expect(adjacentEpisode(items, 2, previous: true), first);
    expect(adjacentEpisode(items, 1, previous: true), isNull);
    expect(adjacentEpisode(items.reversed.toList(), 2), first);
    expect(adjacentEpisode([last], 2), isNull);
  });

  test('missing current episode never falls back to the first', () {
    expect(adjacentEpisode(items, 99), isNull);
    expect(adjacentEpisode(items, null), isNull);
    expect(adjacentEpisode([], 1), isNull);
  });

  testWidgets('end panel waits for a choice, even in a small player', (
    tester,
  ) async {
    final choices = <String>[];
    Widget panel({bool last = false}) => MaterialApp(
      home: Center(
        child: SizedBox(
          width: 320,
          height: 180,
          child: PlaybackEndPanel(
            onBack: () => choices.add('back'),
            onReplay: () => choices.add('replay'),
            onNext: last ? null : () => choices.add('next'),
            onDismiss: () => choices.add('dismiss'),
          ),
        ),
      ),
    );
    await tester.pumpWidget(panel());
    await tester.pump(const Duration(minutes: 5));
    expect(choices, isEmpty);
    expect(find.text('播放结束'), findsOneWidget);
    await tester.tap(find.text('下一集'));
    expect(choices, ['next']);
    await tester.pumpWidget(panel(last: true));
    expect(find.text('下一集'), findsNothing);
    await tester.tap(find.text('重播'));
    await tester.tap(find.text('返回'));
    await tester.tap(find.byTooltip('查看进度条'));
    expect(choices, ['next', 'replay', 'back', 'dismiss']);
  });

  testWidgets(
    'comments mount only on demand and close when the episode changes',
    (tester) async {
      var builds = 0;
      Widget episode(int id) => MaterialApp(
        home: Scaffold(
          body: FoldedComments(
            key: ValueKey(id),
            child: Builder(
              builder: (_) {
                builds++;
                return const Text('评论正文');
              },
            ),
          ),
        ),
      );
      await tester.pumpWidget(episode(1));
      expect(builds, 0);
      await tester.tap(find.text('展开评论'));
      await tester.pumpAndSettle();
      expect(find.text('评论正文'), findsOneWidget);
      await tester.tap(find.text('收起评论'));
      await tester.pumpAndSettle();
      expect(find.text('评论正文'), findsNothing);
      await tester.tap(find.text('展开评论'));
      await tester.pumpAndSettle();
      final prevBuilds = builds;
      await tester.pumpWidget(episode(2));
      expect(find.text('展开评论'), findsOneWidget);
      expect(builds, prevBuilds);
    },
  );
}
