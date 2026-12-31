// Copyright 2014 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:PiliFocus/common/widgets/view_safe_area.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

class FloatingNavigationDestination {
  const FloatingNavigationDestination({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });
  final String label;
  final Widget icon;
  final Widget? selectedIcon;
}

class FloatingNavigationBar extends StatefulWidget {
  const FloatingNavigationBar({
    super.key,
    required this.destinations,
    this.selectedIndex = 0,
    this.onDestinationSelected,
  }) : assert(destinations.length >= 2),
       assert(selectedIndex >= 0 && selectedIndex < destinations.length);

  final List<FloatingNavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;

  @override
  State<FloatingNavigationBar> createState() => _FloatingNavigationBarState();
}

class _FloatingNavigationBarState extends State<FloatingNavigationBar>
    with TickerProviderStateMixin {
  late final _position = AnimationController.unbounded(
    vsync: this,
    value: widget.selectedIndex.toDouble(),
  );
  late final _scale = AnimationController.unbounded(vsync: this, value: 1);
  bool _dragging = false;
  int? _pointer;
  double _grabOffset = 0;
  bool _grabbed = false;
  bool _ignoreTap = false;
  double _downX = 0;
  static const spring = SpringDescription(mass: 1, stiffness: 390, damping: 28);

  double get _slotPosition =>
      _position.value.clamp(0.0, widget.destinations.length - 1.0);

  void _settle(AnimationController controller, double value) {
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.value = value;
      return;
    }
    final atEnd =
        controller == _position &&
        (value == 0 || value == widget.destinations.length - 1);
    if (atEnd) {
      // One overshoot, then settle without pulling the outer edge away.
      // Limit compression to 10% of a slot even on a cross-bar jump.
      final distance = (value - controller.value).abs();
      final peak = 1 + .10 / (distance < 1.25 ? 1.25 : distance);
      controller.animateTo(
        value,
        duration: const Duration(milliseconds: 360),
        curve: ThreePointCubic(
          const Offset(.14, 0),
          Offset(.23, peak),
          Offset(.58, peak),
          Offset(.71, peak),
          const Offset(.77, 1),
        ),
      );
      return;
    }
    controller.animateWith(
      SpringSimulation(spring, controller.value, value, 0, snapToEnd: true),
    );
  }

  @override
  void didUpdateWidget(FloatingNavigationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dragging && oldWidget.selectedIndex != widget.selectedIndex) {
      _settle(_position, widget.selectedIndex.toDouble());
    }
  }

  @override
  void dispose() {
    _scale.dispose();
    _position.dispose();
    super.dispose();
  }

  void _release({required bool commit}) {
    _pointer = null;
    // InkWell may still recognize a short drag as a tap on pointer-up.
    if (_ignoreTap) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pointer == null) _ignoreTap = false;
      });
    }
    final target = commit
        ? _position.value.round().clamp(0, widget.destinations.length - 1)
        : widget.selectedIndex;
    _dragging = false;
    _settle(_scale, 1);
    _settle(_position, target.toDouble());
    if (commit && target != widget.selectedIndex) {
      widget.onDestinationSelected?.call(target);
    }
  }

  void _tap(int index) {
    if (_ignoreTap) return;
    if (index == widget.selectedIndex &&
        (index == 0 || index == widget.destinations.length - 1) &&
        _position.value == index &&
        !MediaQuery.disableAnimationsOf(context)) {
      // A repeat tap has no travel. Give it a single outward impulse,
      // rendered as the same inward squeeze as an arriving selection.
      _position.animateWith(
        SpringSimulation(
          const SpringDescription(mass: 1, stiffness: 324, damping: 36),
          index.toDouble(),
          index.toDouble(),
          index == 0 ? -4 : 4,
          snapToEnd: true,
        ),
      );
    }
    widget.onDestinationSelected?.call(index);
  }

  Widget _row(BuildContext context, bool selected) {
    final theme = Theme.of(context);
    final color = selected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;
    final style = theme.textTheme.labelMedium!.copyWith(
      color: color,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    );
    return Row(
      children: [
        for (final item in widget.destinations)
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconTheme(
                  data: IconThemeData(color: color, size: 24),
                  child: selected ? item.selectedIcon ?? item.icon : item.icon,
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(item.label, style: style, maxLines: 1),
                ),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final count = widget.destinations.length;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final base = _row(context, false);
    final active = _row(context, true);
    return ViewSafeArea.horizontal(
      bottom: true,
      minBottom: 8,
      child: SizedBox(
        height: 64,
        width: count * 86,
        child: Material(
          clipBehavior: Clip.antiAlias,
          color: scheme.surfaceContainer,
          shape: StadiumBorder(
            side: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: .42),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: LayoutBuilder(
              builder: (context, box) {
                final width = box.maxWidth / count;
                double slot(double dx) =>
                    (rtl ? box.maxWidth - dx : dx) / width - .5;

                void move(double dx) {
                  if (width <= 0) return;
                  _position.value = (slot(dx) - _grabOffset)
                      .clamp(0.0, count - 1.0)
                      .toDouble();
                }

                return Listener(
                  onPointerDown: (event) {
                    if (_pointer != null || width <= 0) return;
                    _pointer = event.pointer;
                    _downX = event.localPosition.dx;
                    _ignoreTap = false;
                    // Keep the point under the finger fixed, even as the pill shrinks.
                    final offset = slot(event.localPosition.dx) - _slotPosition;
                    _grabbed = offset.abs() <= .5;
                    _grabOffset = _grabbed ? offset : 0;
                    if (_grabbed && _position.value == _slotPosition) {
                      _position.stop();
                    }
                    _settle(_scale, .88);
                  },
                  onPointerMove: (event) {
                    // Preview even movements smaller than the drag recognizer's slop.
                    if (_pointer == event.pointer && (_grabbed || _dragging)) {
                      if (_grabbed &&
                          (event.localPosition.dx - _downX).abs() > 4) {
                        _ignoreTap = true;
                      }
                      move(event.localPosition.dx);
                    }
                  },
                  onPointerUp: (event) {
                    if (_pointer == event.pointer) _release(commit: _dragging);
                  },
                  onPointerCancel: (event) {
                    if (_pointer == event.pointer) _release(commit: false);
                  },
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragStart: (d) {
                      _dragging = true;
                      move(d.localPosition.dx);
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ExcludeSemantics(
                          child: AnimatedBuilder(
                            animation: Listenable.merge([_scale, _position]),
                            builder: (_, _) {
                              final pos = _slotPosition;
                              final x = (rtl ? count - 1 - pos : pos) * width;
                              final scale = _scale.value.clamp(0.0, 1.0);
                              // Convert travel beyond the rail to an inset on
                              // the inner side only. Paint and text share it.
                              final over =
                                  (_position.value - pos) * (rtl ? -1 : 1);
                              final inset = width * (1 - scale) / 2;
                              final rect = Rect.fromLTWH(
                                x + inset + (over > 0 ? over * width : 0),
                                box.maxHeight * (1 - scale) / 2,
                                width * (scale - over.abs()),
                                box.maxHeight * scale,
                              );
                              return Stack(
                                clipBehavior: Clip.none,
                                fit: StackFit.expand,
                                children: [
                                  Positioned.fromRect(
                                    rect: rect,
                                    child: DecoratedBox(
                                      decoration: ShapeDecoration(
                                        color: scheme.primary.withValues(
                                          alpha: .13,
                                        ),
                                        shape: const StadiumBorder(),
                                        shadows: [
                                          BoxShadow(
                                            blurRadius: 6,
                                            offset: const Offset(0, 2),
                                            color: scheme.primary.withValues(
                                              alpha: .06,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Cut the two glyph layers at the same moving edge.
                                  ClipPath(
                                    clipper: _SelectionClip(rect, false),
                                    child: base,
                                  ),
                                  ClipPath(
                                    clipper: _SelectionClip(rect, true),
                                    child: active,
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (int i = 0; i < count; i++)
                              Expanded(
                                child: Semantics(
                                  label: widget.destinations[i].label,
                                  button: true,
                                  selected: i == widget.selectedIndex,
                                  child: InkWell(
                                    customBorder: const StadiumBorder(),
                                    splashFactory: NoSplash.splashFactory,
                                    highlightColor: Colors.transparent,
                                    onTap: () => _tap(i),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectionClip extends CustomClipper<Path> {
  const _SelectionClip(this.rect, this.inside);
  final Rect rect;
  final bool inside;
  @override
  Path getClip(Size size) {
    final pill = const StadiumBorder().getOuterPath(rect);
    if (inside) return pill;
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addPath(pill, Offset.zero);
  }

  @override
  bool shouldReclip(_SelectionClip old) =>
      old.rect != rect || old.inside != inside;
}
