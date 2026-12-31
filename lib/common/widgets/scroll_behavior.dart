import 'dart:io' show Platform;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';

const Set<PointerDeviceKind> desktopDragDevices = {
  .touch,
  .mouse,
  .trackpad,
  .stylus,
  .invertedStylus,
  .unknown,
};

class CustomScrollBehavior extends MaterialScrollBehavior {
  const CustomScrollBehavior({this.horizontal = false});
  final bool horizontal;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    final axis = axisDirectionToAxis(details.direction);
    if (!Platform.isWindows ||
        (axis == Axis.horizontal && !horizontal) ||
        // NestedScrollView's outer viewport only collapses the header.
        details.controller?.debugLabel == 'outer' ||
        details.controller == null ||
        details.controller is PageController) {
      return child;
    }
    return _DesktopScrollbar(axis: axis, child: child);
  }

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (Platform.isAndroid) {
      return StretchingOverscrollIndicator(
        axisDirection: details.direction,
        clipBehavior: details.decorationClipBehavior ?? .hardEdge,
        child: child,
      );
    }
    return child;
  }

  @override
  Set<PointerDeviceKind> get dragDevices => desktopDragDevices;
}

class NoOverscrollIndicator extends CustomScrollBehavior {
  const NoOverscrollIndicator();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

// NestedScrollView can attach several tab positions to the same controller.
// Mirror just this scrollable's position so dragging never affects a sibling tab.
class _DesktopScrollbar extends StatefulWidget {
  const _DesktopScrollbar({required this.axis, required this.child});
  final Axis axis;
  final Widget child;
  @override
  State<_DesktopScrollbar> createState() => _DesktopScrollbarState();
}

class _DesktopScrollbarState extends State<_DesktopScrollbar> {
  final _thumb = ScrollController();

  @override
  void dispose() {
    _thumb.dispose();
    super.dispose();
  }

  bool visible = false;
  bool pending = false;
  void update() {
    if (pending) return;
    pending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      pending = false;
      if (!mounted) return;
      final positions = _thumb.positions;
      final show =
          positions.length == 1 &&
          positions.single.hasContentDimensions &&
          positions.single.maxScrollExtent > positions.single.minScrollExtent &&
          positions.single.maxScrollExtent.isFinite;
      if (visible != show) setState(() => visible = show);
    });
  }

  @override
  Widget build(BuildContext context) {
    // ScrollBehavior wraps the viewport above Flutter's own ScrollableScope.
    final position = context
        .findAncestorStateOfType<ScrollableState>()
        ?.position;
    if (position == null) return widget.child;
    if (!_thumb.hasClients || !identical(_thumb.position, position)) {
      if (_thumb.hasClients) _thumb.detach(_thumb.position);
      _thumb.attach(position);
    }
    update();
    final horizontal = widget.axis == Axis.horizontal;
    final scheme = Theme.of(context).colorScheme;
    final gutter = !visible
        ? EdgeInsets.zero
        : horizontal
        ? const EdgeInsets.only(bottom: 12)
        : const EdgeInsets.only(right: 12);
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) {
        if (n.depth == 0) update();
        return false;
      },
      child: ScrollbarTheme(
        data: ScrollbarTheme.of(context).copyWith(
          thumbColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.dragged) ||
                    states.contains(WidgetState.hovered)
                ? scheme.primary
                : scheme.onSurfaceVariant.withValues(alpha: .66),
          ),
          crossAxisMargin: 3,
          mainAxisMargin: 2,
          minThumbLength: 26,
          trackColor: WidgetStatePropertyAll(
            scheme.onSurface.withValues(alpha: .04),
          ),
          trackBorderColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
        child: Scrollbar(
          controller: _thumb,
          thumbVisibility: visible,
          trackVisibility: visible,
          interactive: visible,
          thickness: 6,
          radius: const Radius.circular(3),
          scrollbarOrientation: horizontal
              ? ScrollbarOrientation.bottom
              : ScrollbarOrientation.right,
          notificationPredicate: (n) =>
              visible && n.depth == 0 && n.metrics.axis == widget.axis,
          child: Padding(
            padding: gutter,
            child: ClipRect(child: widget.child),
          ),
        ),
      ),
    );
  }
}
