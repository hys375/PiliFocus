import 'package:PiliFocus/models_new/video/video_detail/episode.dart';

/// Find a playable neighbour without wrapping or guessing a missing position.
BaseEpisodeItem? adjacentEpisode(
  List<BaseEpisodeItem> items,
  int? cid, {
  bool previous = false,
}) {
  if (cid == null) return null;
  final current = items.indexWhere((item) => item.cid == cid);
  if (current < 0) return null;
  final step = previous ? -1 : 1;
  for (var i = current + step; i >= 0 && i < items.length; i += step) {
    final candidate = items[i];
    if (candidate.cid != null && candidate.cid != cid) return candidate;
  }
  return null;
}
