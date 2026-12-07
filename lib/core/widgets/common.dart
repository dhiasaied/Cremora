import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Scales down slightly while pressed — gives every tappable a tactile feel.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.scale = .94});

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      );
}

/// Round icon button used in headers.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.badge,
    this.tooltip,
    this.filled = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final int? badge;
  final String? tooltip;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final disabled = onTap == null;
    Widget b = Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: filled ? cs.primary : cs.surfaceContainerLow,
          shape: BoxShape.circle,
          border: Border.all(color: filled ? cs.primary : cs.outlineVariant),
        ),
        child: Icon(
          icon,
          size: 20,
          color: filled
              ? cs.onPrimary
              : cs.onSurface.withValues(alpha: disabled ? .3 : 1),
        ),
      ),
    );
    if (badge != null && badge! > 0) {
      b = Stack(clipBehavior: Clip.none, children: [
        b,
        Positioned(
          right: -2,
          top: -2,
          child: TweenAnimationBuilder<double>(
            key: ValueKey(badge),
            tween: Tween(begin: 1.6, end: 1),
            duration: const Duration(milliseconds: 450),
            curve: Curves.elasticOut,
            builder: (_, s, child) => Transform.scale(scale: s, child: child),
            child: Container(
              constraints: const BoxConstraints(minWidth: 20),
              height: 20,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: cs.surface, width: 2),
              ),
              child: Text(
                '$badge',
                style: TextStyle(
                    color: cs.onPrimary, fontSize: 10, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      ]);
    }
    return tooltip == null ? b : Tooltip(message: tooltip!, child: b);
  }
}

/// The Cremora wordmark: a swashy serif with the accent drip dot.
class CremoraLogo extends StatelessWidget {
  const CremoraLogo({super.key, this.size = 26, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final c = color ?? cs.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'cremora',
          style: GoogleFonts.fraunces(
            fontSize: size,
            height: 1,
            fontWeight: FontWeight.w900,
            fontStyle: FontStyle.italic,
            letterSpacing: -size * .04,
            color: c,
          ),
        ),
        Padding(
          padding: EdgeInsets.only(left: size * .06, bottom: size * .12),
          child: Container(
            width: size * .22,
            height: size * .3,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(size * .11),
                topRight: Radius.circular(size * .11),
                bottomLeft: Radius.circular(size * .2),
                bottomRight: Radius.circular(size * .2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Small uppercase label like "FLAVOURS · 2/3".
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color),
      );
}

/// Tag chip: "Bestseller", "Vegan"…
class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: cs.primary.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: cs.primary, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .2),
      ),
    );
  }
}

/// Quantity stepper (− 2 +).
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget btn(IconData i, int d) => Pressable(
          onTap: () => onChanged(d),
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: d > 0 ? cs.primary : cs.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(i, size: 16, color: d > 0 ? cs.onPrimary : cs.onSurface),
          ),
        );
    return Row(mainAxisSize: MainAxisSize.min, children: [
      btn(Icons.remove_rounded, -1),
      SizedBox(
        width: 30,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
          child: Text('$value',
              key: ValueKey(value),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        ),
      ),
      btn(Icons.add_rounded, 1),
    ]);
  }
}

/// Constrains content on tablets / desktop web so the phone layout stays
/// elegant instead of stretching edge to edge.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter({super.key, required this.child, this.maxWidth = 560});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        // size to the child vertically so it works in bottom bars and sheets
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}

void showCremoraToast(BuildContext context, String message,
    {IconData icon = Icons.check_circle_rounded, double bottom = 0}) {
  final cs = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      duration: const Duration(milliseconds: 1600),
      margin: bottom > 0 ? EdgeInsets.fromLTRB(16, 0, 16, bottom) : null,
      content: Row(children: [
        Icon(icon, color: cs.primary == Colors.white ? Colors.black : _bright(cs.primary), size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(message)),
      ]),
    ));
}

Color _bright(Color c) => Color.lerp(c, Colors.white, .35)!;
