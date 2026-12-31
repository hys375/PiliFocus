abstract final class LiveEvents {
  // mpv also sends recoverable decoder diagnostics to the error stream.
  static bool failedToOpen(String message) =>
      message.startsWith('Failed to open https://') ||
      message.startsWith('Failed to open http://') ||
      message.startsWith('Can not open external file https://');

  static String? comment(dynamic event) {
    if (event is! Map || event['cmd'] != 'DANMU_MSG') return null;
    final info = event['info'];
    if (info is! List || info.length < 2) return null;
    final text = info[1];
    if (text is! String || text.trim().isEmpty || text.length > 300) {
      return null;
    }
    return text;
  }
}
