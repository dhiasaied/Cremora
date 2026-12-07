import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/palette.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/common.dart';
import 'theme_studio_screen.dart';

/// A tappable swatch for one preset; shows a check when active.
class AccentDot extends StatelessWidget {
  const AccentDot({super.key, required this.preset, this.size = 48});
  final AccentPreset preset;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final active = theme.accent.argb == preset.color.argb;
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: preset.name,
      child: Pressable(
        onTap: () {
          HapticFeedback.selectionClick();
          theme.setAccent(preset.color);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: size,
          height: size,
          padding: EdgeInsets.all(active ? 4 : 0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
                color: active ? preset.color : cs.outlineVariant, width: active ? 2.5 : 1),
          ),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color.lerp(preset.color, Colors.white, .25)!, preset.color],
              ),
            ),
            child: AnimatedScale(
              scale: active ? 1 : 0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOutBack,
              child: Icon(Icons.check_rounded,
                  size: size * .4, color: CremoraPalette.onColor(preset.color)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quick colour sheet reachable from any header.
Future<void> showAccentSheet(BuildContext context) => showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (ctx) {
        final theme = ctx.watch<ThemeController>();
        return ResponsiveCenter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text('Pick your colour',
                      style: Theme.of(ctx).textTheme.headlineSmall),
                ),
                Text(theme.accentName,
                    style: TextStyle(
                        color: Theme.of(ctx).colorScheme.primary,
                        fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 6),
              Text('Cremora repaints every screen instantly.',
                  style: TextStyle(color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
              const SizedBox(height: 18),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final p in CremoraPalette.presets) AccentDot(preset: p, size: 54),
                ],
              ),
              const SizedBox(height: 18),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dark mode', style: TextStyle(fontWeight: FontWeight.w700)),
                value: theme.isDark,
                onChanged: (_) => theme.toggleDark(),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(ThemeStudioScreen.route());
                },
                icon: const Icon(Icons.colorize_rounded),
                label: const Text('Open Theme Studio · custom colour'),
              ),
            ]),
          ),
        );
      },
    );

/// Circular hue ring with a draggable knob.
class HueRing extends StatelessWidget {
  const HueRing({super.key, required this.hue, required this.onChanged, this.size = 220, this.child});

  final double hue;
  final ValueChanged<double> onChanged;
  final double size;
  final Widget? child;

  void _handle(Offset local) {
    final c = Offset(size / 2, size / 2);
    final v = local - c;
    var deg = math.atan2(v.dy, v.dx) * 180 / math.pi;
    if (deg < 0) deg += 360;
    onChanged(deg);
  }

  @override
  Widget build(BuildContext context) {
    final ring = size * .11;
    final a = hue * math.pi / 180;
    final knobR = size / 2 - ring / 2;
    return GestureDetector(
      onPanDown: (d) => _handle(d.localPosition),
      onPanUpdate: (d) => _handle(d.localPosition),
      child: SizedBox.square(
        dimension: size,
        child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: _HueRingPainter(ring))),
          if (child != null)
            Positioned.fill(
              child: Padding(padding: EdgeInsets.all(ring + 14), child: child),
            ),
          Positioned(
            left: size / 2 + math.cos(a) * knobR - ring * .75,
            top: size / 2 + math.sin(a) * knobR - ring * .75,
            child: Container(
              width: ring * 1.5,
              height: ring * 1.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 3))],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _HueRingPainter extends CustomPainter {
  _HueRingPainter(this.ring);
  final double ring;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final colors = [
      for (var h = 0; h <= 360; h += 30) HSVColor.fromAHSV(1, h % 360.0, 1, 1).toColor(),
    ];
    canvas.drawCircle(
      rect.center,
      size.width / 2 - ring / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ring
        ..shader = SweepGradient(colors: colors).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_HueRingPainter old) => old.ring != ring;
}
