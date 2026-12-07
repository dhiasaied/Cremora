import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/models.dart';
import 'treat_art.dart';

/// Renders a creation and animates changes: new scoops drop in with a bounce,
/// toppings pop on, and base swaps squash-and-stretch. Optionally floats.
class TreatView extends StatefulWidget {
  const TreatView({
    super.key,
    required this.creation,
    this.accent,
    this.animate = true,
    this.float = false,
  });

  final Creation creation;
  final Color? accent;
  final bool animate;
  final bool float;

  @override
  State<TreatView> createState() => _TreatViewState();
}

class _TreatViewState extends State<TreatView> with TickerProviderStateMixin {
  late final _scoop = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 750), value: 1);
  late final _topping = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 520), value: 1);
  late final _base = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 600), value: 1);
  AnimationController? _float;

  @override
  void initState() {
    super.initState();
    _syncFloat();
  }

  void _syncFloat() {
    if (widget.float && _float == null) {
      _float = AnimationController(vsync: this, duration: const Duration(seconds: 4))
        ..repeat();
    } else if (!widget.float && _float != null) {
      _float!.dispose();
      _float = null;
    }
  }

  @override
  void didUpdateWidget(TreatView old) {
    super.didUpdateWidget(old);
    _syncFloat();
    if (!widget.animate) return;
    final a = old.creation, b = widget.creation;
    if (b.scoops.length > a.scoops.length) _scoop.forward(from: 0);
    if (b.toppings.length > a.toppings.length) _topping.forward(from: 0);
    if (a.base != b.base) _base.forward(from: 0);
  }

  @override
  void dispose() {
    _scoop.dispose();
    _topping.dispose();
    _base.dispose();
    _float?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent ?? Theme.of(context).colorScheme.primary;
    final listen = Listenable.merge([_scoop, _topping, _base, if (_float != null) _float]);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: listen,
        builder: (context, _) {
          final f = _float?.value ?? 0;
          return Transform.translate(
            offset: Offset(0, math.sin(f * math.pi * 2) * 5),
            child: Transform.rotate(
              angle: math.sin(f * math.pi * 2 + .6) * .012,
              child: CustomPaint(
                size: Size.infinite,
                painter: TreatPainter(
                  creation: widget.creation,
                  accent: accent,
                  scoopDrop: Curves.bounceOut.transform(_scoop.value),
                  toppingPop: Curves.easeOutBack.transform(_topping.value).clamp(0, 1.2),
                  basePop: Curves.elasticOut.transform(_base.value),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A round ingredient thumbnail.
class ItemThumb extends StatelessWidget {
  const ItemThumb({super.key, required this.item, this.size = 56, this.accent});

  final MenuItem item;
  final double size;
  final Color? accent;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: ThumbPainter(item, accent ?? Theme.of(context).colorScheme.primary),
        ),
      );
}
