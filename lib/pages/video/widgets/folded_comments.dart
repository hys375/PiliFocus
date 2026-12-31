import 'package:material_ui/material_ui.dart';

/// Keep the reply panel (and its network request) unmounted until requested.
class FoldedComments extends StatefulWidget {
  const FoldedComments({super.key, required this.child});

  final Widget child;

  @override
  State<FoldedComments> createState() => _FoldedCommentsState();
}

class _FoldedCommentsState extends State<FoldedComments> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final toggle = TextButton.icon(
      onPressed: () => setState(() => expanded = !expanded),
      icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
      label: Text(expanded ? '收起评论' : '展开评论'),
    );
    if (!expanded) return Center(child: toggle);
    return Column(
      children: [
        toggle,
        Expanded(child: widget.child),
      ],
    );
  }
}
