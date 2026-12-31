import 'package:material_ui/material_ui.dart';

class PlaybackEndPanel extends StatelessWidget {
  const PlaybackEndPanel({
    super.key,
    required this.onBack,
    required this.onReplay,
    required this.onDismiss,
    this.onNext,
  });

  final VoidCallback onBack;
  final VoidCallback onReplay;
  final VoidCallback onDismiss;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.black87,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '播放结束',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                      ),
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back_rounded, size: 18),
                      label: const Text('返回'),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      onPressed: onReplay,
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      label: const Text('重播'),
                    ),
                    if (onNext != null)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        onPressed: onNext,
                        icon: const Icon(Icons.skip_next_rounded, size: 18),
                        label: const Text('下一集'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: IconButton(
            tooltip: '查看进度条',
            color: Colors.white70,
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ),
      ],
    ),
  );
}
