import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/models.dart';
import '../treat/treat_view.dart';

/// A vertical carousel whose items ride along an arc hugging the right edge
/// of the screen. Drag, fling, scroll-wheel or tap to bring an item into
/// focus; the focused item is enlarged and ringed in the accent colour.
class ArcWheel extends StatefulWidget {
  const ArcWheel({
    super.key,
    required this.items,
    required this.focusIndex,
    required this.onFocus,
    required this.onActivate,
    required this.countOf,
  });

  final List<MenuItem> items;
  final int focusIndex;
  final ValueChanged<int> onFocus;

  /// Tapping the already-focused item.
  final VoidCallback onActivate;

  /// How many times an item is in the creation (badge).
  final int Function(MenuItem) countOf;

  @override
  State<ArcWheel> createState() => _ArcWheelState();
}

class _ArcWheelState extends State<ArcWheel> with SingleTickerProviderStateMixin {
  static const spacing = 78.0;

  late final AnimationController _ctl =
      AnimationController.unbounded(vsync: this, value: widget.focusIndex.toDouble())
        ..addListener(_onTick);
  bool _dragging = false;
  int _lastReported = -1;

  double get _pos => _ctl.value;

  @override
  void initState() {
    super.initState();
    _lastReported = widget.focusIndex;
  }

  @override
  void didUpdateWidget(ArcWheel old) {
    super.didUpdateWidget(old);
    if (old.items != widget.items) {
      _ctl.stop();
      _ctl.value = widget.focusIndex.toDouble();
      _lastReported = widget.focusIndex;
    } else if (!_dragging &&
        widget.focusIndex != _lastReported &&
        widget.focusIndex.toDouble() != _pos.roundToDouble()) {
      _animateTo(widget.focusIndex);
    }
  }

  void _onTick() {
    final i = _pos.round().clamp(0, widget.items.length - 1);
    if (i != _lastReported) {
      _lastReported = i;
      HapticFeedback.selectionClick();
      widget.onFocus(i);
    }
  }

  void _animateTo(int i) {
    final target = i.clamp(0, widget.items.length - 1).toDouble();
    _ctl.animateTo(
      target,
      duration: Duration(milliseconds: (380 + (target - _pos).abs() * 40).clamp(380, 800).toInt()),
      curve: Curves.easeOutBack,
    );
  }

  void _dragUpdate(double dy) {
    _dragging = true;
    _ctl.stop();
    var next = _pos - dy / spacing;
    // rubber band at the ends
    final max = widget.items.length - 1.0;
    if (next < 0) next = next * .5;
    if (next > max) next = max + (next - max) * .5;
    _ctl.value = next;
  }

  void _dragEnd(double velocity) {
    _dragging = false;
    final projected = _pos - velocity / spacing * .18;
    _animateTo(projected.round());
  }

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return LayoutBuilder(builder: (context, box) {
      final w = box.maxWidth, h = box.maxHeight;
      final radius = math.max(h * .7, 260.0);
      final centerX = w - 50 + radius;
      final centerY = h / 2;
      final step = spacing / radius;

      return Listener(
        onPointerSignal: (e) {
          if (e is PointerScrollEvent) {
            _animateTo((_pos + e.scrollDelta.dy.sign).round());
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragUpdate: (d) => _dragUpdate(d.delta.dy),
          onVerticalDragEnd: (d) => _dragEnd(d.velocity.pixelsPerSecond.dy),
          child: AnimatedBuilder(
            animation: _ctl,
            builder: (context, _) {
              final children = <Widget>[];
              final order = List.generate(widget.items.length, (i) => i)
                ..sort((a, b) => (b - _pos).abs().compareTo((a - _pos).abs()));
              for (final i in order) {
                final d = i - _pos;
                if (d.abs() > 4.5) continue;
                final theta = d * step;
                final x = centerX - radius * math.cos(theta);
                final y = centerY + radius * math.sin(theta);
                final focus = (1 - d.abs()).clamp(0.0, 1.0);
                final size = 52 + 26 * focus - d.abs().clamp(0, 3) * 2;
                final opacity = (1 - (d.abs() - 1).clamp(0, 4) * .22).clamp(0.0, 1.0);
                final item = widget.items[i];
                final count = widget.countOf(item);
                children.add(Positioned(
                  left: x - size / 2,
                  top: y - size / 2,
                  width: size,
                  height: size,
                  child: Opacity(
                    opacity: opacity,
                    child: GestureDetector(
                      onTap: () {
                        if (i == _pos.round()) {
                          widget.onActivate();
                        } else {
                          _animateTo(i);
                        }
                      },
                      child: _Bubble(
                        item: item,
                        focus: focus,
                        count: count,
                        accent: cs.primary,
                      ),
                    ),
                  ),
                ));
              }
              return Stack(clipBehavior: Clip.none, children: children);
            },
          ),
        ),
      );
    });
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.item,
    required this.focus,
    required this.count,
    required this.accent,
  });

  final MenuItem item;
  final double focus;
  final int count;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color.lerp(cs.surfaceContainerLow, accent, focus * .9),
            border: Border.all(
              color: Color.lerp(cs.outlineVariant, accent, focus)!,
              width: 1 + focus * 3,
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: .35 * focus),
                blurRadius: 18 * focus,
                offset: Offset(0, 6 * focus),
              ),
            ],
          ),
          padding: EdgeInsets.all(3 + focus * 3),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Color.lerp(cs.surfaceContainerLow, Colors.white, .6),
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: ItemThumb(item: item, accent: accent),
            ),
          ),
        ),
      ),
      if (count > 0)
        Positioned(
          right: -2,
          top: -2,
          child: Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: cs.onSurface,
              shape: BoxShape.circle,
              border: Border.all(color: cs.surface, width: 2),
            ),
            child: count > 1
                ? Text('$count',
                    style: TextStyle(
                        color: cs.surface, fontSize: 10, fontWeight: FontWeight.w800))
                : Icon(Icons.check_rounded, size: 12, color: cs.surface),
          ),
        ),
    ]);
  }
}
