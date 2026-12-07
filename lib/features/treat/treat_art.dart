import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/models.dart';

/// Vector illustrations for every Cremora ingredient. Everything is drawn in
/// a 240 × 360 design space so a whole treat can be scaled to any size.
abstract final class TreatArt {
  static const designSize = Size(240, 360);
  static const cx = 120.0;
  static const scoopR = 50.0;
  static const scoopStep = 52.0;

  static Color lighten(Color c, [double a = .2]) => Color.lerp(c, Colors.white, a)!;
  static Color darken(Color c, [double a = .2]) => Color.lerp(c, Colors.black, a)!;

  /// Y coordinate of the first scoop's centre for a given base.
  static double seatY(BaseKind kind) => switch (kind) {
        BaseKind.cup => 186,
        BaseKind.waffleBowl => 172,
        _ => 176,
      };

  static Offset scoopCenter(BaseKind kind, int i) =>
      Offset(cx + (i.isOdd ? -3 : 3) * (i == 0 ? 0 : 1), seatY(kind) - i * scoopStep);

  // ───────────────────────────── Bases ─────────────────────────────────────

  static void groundShadow(Canvas c, BaseKind kind) {
    final y = switch (kind) {
      BaseKind.cup => 326.0,
      BaseKind.waffleBowl => 300.0,
      _ => 354.0,
    };
    final w = switch (kind) {
      BaseKind.cup => 120.0,
      BaseKind.waffleBowl => 130.0,
      _ => 70.0,
    };
    c.drawOval(
      Rect.fromCenter(center: Offset(cx, y), width: w, height: 12),
      Paint()
        ..color = Colors.black.withValues(alpha: .16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }

  /// Draws the base. For cups, [front] draws only the rim that overlaps the
  /// scoops (call once with front=false before scoops and once after).
  static void drawBase(Canvas c, MenuItem base, Color accent, {bool front = false}) {
    switch (base.base!) {
      case BaseKind.waffleCone:
      case BaseKind.sugarCone:
      case BaseKind.dippedCone:
        if (!front) _cone(c, base);
      case BaseKind.cup:
        _cup(c, accent, front: front);
      case BaseKind.waffleBowl:
        if (!front) _bowl(c, base);
    }
  }

  static Path _conePath() => Path()
    ..moveTo(66, 198)
    ..lineTo(174, 198)
    ..lineTo(124.5, 344)
    ..quadraticBezierTo(120, 354, 115.5, 344)
    ..close();

  static void _cone(Canvas c, MenuItem item) {
    final color = item.color;
    final shade = item.shade ?? darken(color, .3);
    final kind = item.base!;
    final body = _conePath();
    final bounds = body.getBounds();

    c.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(colors: [
          darken(color, .12),
          lighten(color, .12),
          color,
          darken(color, .22),
        ], stops: const [0, .35, .6, 1])
            .createShader(bounds),
    );

    c.save();
    c.clipPath(body);
    if (kind == BaseKind.sugarCone) {
      final ridge = Paint()
        ..color = shade.withValues(alpha: .35)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      for (var y = 210.0; y < 350; y += 11) {
        c.drawPath(
          Path()
            ..moveTo(60, y)
            ..quadraticBezierTo(cx, y + 6, 180, y),
          ridge,
        );
      }
    } else {
      _waffleGrid(c, bounds, shade, spacing: 15);
    }
    // soft side shading for volume
    c.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(colors: [
          Colors.black.withValues(alpha: .18),
          Colors.transparent,
          Colors.transparent,
          Colors.black.withValues(alpha: .22),
        ], stops: const [0, .3, .7, 1])
            .createShader(bounds),
    );
    c.restore();

    // rim
    final rim = RRect.fromLTRBR(61, 186, 179, 206, const Radius.circular(9));
    c.drawRRect(
      rim,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [lighten(color, .1), darken(color, .18)],
        ).createShader(rim.outerRect),
    );
    if (kind != BaseKind.sugarCone) {
      c.save();
      c.clipRRect(rim);
      _waffleGrid(c, rim.outerRect, shade, spacing: 10, width: 1.6);
      c.restore();
    }

    if (kind == BaseKind.dippedCone) {
      final choc = item.shade!;
      final dip = Path()..moveTo(56, 180);
      dip.lineTo(184, 180);
      dip.lineTo(158, 238);
      // wavy drip edge, right → left
      final pts = <Offset>[
        const Offset(152, 244),
        const Offset(144, 236),
        const Offset(138, 258),
        const Offset(130, 240),
        const Offset(120, 246),
        const Offset(110, 236),
        const Offset(102, 262),
        const Offset(95, 240),
        const Offset(86, 244),
      ];
      for (var i = 0; i < pts.length; i++) {
        final p = pts[i];
        dip.quadraticBezierTo(p.dx + 4, p.dy + (i.isEven ? 6 : -2), p.dx, p.dy);
      }
      dip.lineTo(82, 238);
      dip.close();
      c.save();
      c.clipPath(Path.combine(PathOperation.union, body, Path()..addRRect(rim)));
      c.drawPath(
        dip,
        Paint()
          ..shader = LinearGradient(colors: [
            darken(choc, .25),
            lighten(choc, .18),
            choc,
            darken(choc, .35),
          ], stops: const [0, .35, .6, 1])
              .createShader(const Rect.fromLTRB(56, 180, 184, 262)),
      );
      c.drawPath(
        Path()
          ..moveTo(82, 196)
          ..quadraticBezierTo(86, 222, 96, 236),
        Paint()
          ..color = Colors.white.withValues(alpha: .28)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
      c.restore();
    }
  }

  static void _waffleGrid(Canvas c, Rect r, Color shade,
      {double spacing = 14, double width = 2.2}) {
    final dark = Paint()
      ..color = shade.withValues(alpha: .6)
      ..strokeWidth = width
      ..style = PaintingStyle.stroke;
    final light = Paint()
      ..color = Colors.white.withValues(alpha: .22)
      ..strokeWidth = width * .6
      ..style = PaintingStyle.stroke;
    final h = r.height + r.width;
    for (var d = -h; d < h; d += spacing) {
      final a1 = Offset(r.left + d, r.top);
      final a2 = Offset(r.left + d + h, r.top + h);
      final b1 = Offset(r.right - d, r.top);
      final b2 = Offset(r.right - d - h, r.top + h);
      c.drawLine(a1, a2, dark);
      c.drawLine(b1, b2, dark);
      c.drawLine(a1.translate(1.6, 0), a2.translate(1.6, 0), light);
      c.drawLine(b1.translate(-1.6, 0), b2.translate(-1.6, 0), light);
    }
  }

  static void _cup(Canvas c, Color accent, {required bool front}) {
    if (!front) {
      final body = Path()
        ..moveTo(60, 200)
        ..lineTo(180, 200)
        ..lineTo(165, 312)
        ..quadraticBezierTo(163, 322, 153, 322)
        ..lineTo(87, 322)
        ..quadraticBezierTo(77, 322, 75, 312)
        ..close();
      final b = body.getBounds();
      c.drawPath(
        body,
        Paint()
          ..shader = LinearGradient(colors: [
            const Color(0xFFE9E3DA),
            Colors.white,
            const Color(0xFFF6F1EA),
            const Color(0xFFD9D1C5),
          ], stops: const [0, .35, .65, 1])
              .createShader(b),
      );
      c.save();
      c.clipPath(body);
      // signature accent wave band
      final band = Path()..moveTo(40, 258);
      for (var x = 40.0; x < 200; x += 20) {
        band.quadraticBezierTo(x + 5, 248, x + 10, 258);
        band.quadraticBezierTo(x + 15, 268, x + 20, 258);
      }
      band
        ..lineTo(200, 340)
        ..lineTo(40, 340)
        ..close();
      c.drawPath(
        band,
        Paint()
          ..shader = LinearGradient(colors: [
            darken(accent, .2),
            lighten(accent, .1),
            accent,
            darken(accent, .3),
          ], stops: const [0, .35, .6, 1])
              .createShader(b),
      );
      // dotted motif
      final dot = Paint()..color = Colors.white.withValues(alpha: .55);
      for (var y = 282.0; y < 320; y += 13) {
        for (var x = 76.0 + (y % 26 == 0 ? 0 : 6); x < 170; x += 12) {
          c.drawCircle(Offset(x, y), 1.6, dot);
        }
      }
      c.restore();
      // interior shadow behind scoops
      c.drawOval(
        const Rect.fromLTRB(60, 192, 180, 214),
        Paint()..color = const Color(0xFFCFC6B8),
      );
    } else {
      final rim = RRect.fromLTRBR(54, 196, 186, 212, const Radius.circular(8));
      c.drawRRect(
        rim,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [lighten(accent, .25), darken(accent, .15)],
          ).createShader(rim.outerRect),
      );
      c.drawLine(
        const Offset(64, 200),
        const Offset(130, 200),
        Paint()
          ..color = Colors.white.withValues(alpha: .45)
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  static void _bowl(Canvas c, MenuItem item) {
    final color = item.color;
    final shade = item.shade ?? darken(color, .3);
    final body = Path()..moveTo(34, 190);
    // fluted top edge
    const n = 8;
    const w = (206 - 34) / n;
    for (var i = 0; i < n; i++) {
      final x = 34 + i * w;
      body.quadraticBezierTo(x + w / 2, 176, x + w, 190);
    }
    body
      ..cubicTo(204, 256, 166, 296, 120, 296)
      ..cubicTo(74, 296, 36, 256, 34, 190)
      ..close();
    final b = body.getBounds();
    c.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(colors: [
          darken(color, .15),
          lighten(color, .12),
          color,
          darken(color, .25),
        ], stops: const [0, .35, .6, 1])
            .createShader(b),
    );
    c.save();
    c.clipPath(body);
    _waffleGrid(c, b, shade, spacing: 15);
    c.drawRect(
      b,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Colors.black.withValues(alpha: .2)],
        ).createShader(b),
    );
    c.restore();
  }

  // ───────────────────────────── Scoops ────────────────────────────────────

  static Path scoopPath(Offset o, double r) {
    final oval = Rect.fromCenter(center: o, width: r * 2.08, height: r * 1.9);
    const a = 0.41;
    final path = Path()..arcTo(oval, math.pi - a, math.pi + 2 * a, true);
    final ruffleY = o.dy + r * .38;
    final xr = path.getBounds().right - 1;
    final xl = o.dx - (xr - o.dx);
    const n = 7;
    final step = (xr - xl) / n;
    for (var k = 0; k < n; k++) {
      final x0 = xr - k * step;
      final bump = r * (k.isEven ? .22 : .17);
      path.quadraticBezierTo(x0 - step / 2, ruffleY + bump, x0 - step, ruffleY);
    }
    path.close();
    return path;
  }

  static void drawScoop(Canvas c, Offset o, double r, MenuItem item, int seed,
      {bool castShadow = true}) {
    final path = scoopPath(o, r);
    final shade = item.shade ?? darken(item.color, .25);
    if (castShadow) {
      c.drawPath(
        path.shift(const Offset(0, 7)),
        Paint()
          ..color = Colors.black.withValues(alpha: .2)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }
    final b = path.getBounds();
    c.drawPath(
      path,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.4, -.55),
          radius: 1.0,
          colors: [lighten(item.color, .22), item.color, shade],
          stops: const [0, .45, 1],
        ).createShader(b),
    );

    c.save();
    c.clipPath(path);
    _pattern(c, o, r, item, seed);
    // bottom ruffle shading
    c.drawRect(
      Rect.fromLTRB(b.left, o.dy + r * .2, b.right, b.bottom),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, darken(shade, .2).withValues(alpha: .55)],
        ).createShader(Rect.fromLTRB(b.left, o.dy + r * .2, b.right, b.bottom)),
    );
    c.restore();

    // glossy highlight
    final hl = Rect.fromCenter(center: o, width: r * 1.6, height: r * 1.45);
    c.drawArc(
      hl,
      3.55,
      .75,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: .5)
        ..strokeWidth = r * .09
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke,
    );
    c.drawCircle(
      o.translate(-r * .1, -r * .68),
      r * .05,
      Paint()..color = Colors.white.withValues(alpha: .55),
    );
  }

  static void _pattern(Canvas c, Offset o, double r, MenuItem item, int seed) {
    final rnd = math.Random(seed);
    final d = item.detail ?? darken(item.color, .4);
    Offset pt() {
      final ang = rnd.nextDouble() * math.pi * 2;
      final rad = math.sqrt(rnd.nextDouble()) * r * .95;
      return o + Offset(math.cos(ang) * rad, math.sin(ang) * rad * .85);
    }

    switch (item.pattern) {
      case ScoopPattern.plain:
        // subtle creamy texture
        final p = Paint()..color = Colors.white.withValues(alpha: .08);
        for (var i = 0; i < 14; i++) {
          c.drawCircle(pt(), 2 + rnd.nextDouble() * 4, p);
        }
      case ScoopPattern.specks:
        final p = Paint()..color = d.withValues(alpha: .7);
        for (var i = 0; i < 55; i++) {
          c.drawCircle(pt(), r * (.012 + rnd.nextDouble() * .016), p);
        }
      case ScoopPattern.chips:
        final p = Paint()..color = d;
        for (var i = 0; i < 16; i++) {
          final q = pt();
          c.save();
          c.translate(q.dx, q.dy);
          c.rotate(rnd.nextDouble() * math.pi);
          c.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset.zero,
                  width: r * (.08 + rnd.nextDouble() * .07),
                  height: r * (.05 + rnd.nextDouble() * .04)),
              Radius.circular(r * .015),
            ),
            p,
          );
          c.restore();
        }
      case ScoopPattern.chunks:
        for (var i = 0; i < 11; i++) {
          final q = pt();
          final s = r * (.05 + rnd.nextDouble() * .06);
          c.drawCircle(q, s, Paint()..color = d.withValues(alpha: .85));
          c.drawCircle(q.translate(-s * .3, -s * .3), s * .35,
              Paint()..color = Colors.white.withValues(alpha: .35));
        }
      case ScoopPattern.swirl:
      case ScoopPattern.ripple:
        final thick = item.pattern == ScoopPattern.ripple ? .14 : .1;
        final p = Paint()
          ..color = d.withValues(alpha: .8)
          ..strokeWidth = r * thick
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke;
        for (var k = 0; k < 2; k++) {
          final y0 = o.dy - r * .45 + k * r * .55 + rnd.nextDouble() * r * .1;
          final path = Path()..moveTo(o.dx - r * 1.1, y0);
          for (var x = -1.1; x < 1.1; x += .4) {
            path.quadraticBezierTo(
              o.dx + (x + .2) * r,
              y0 + (rnd.nextBool() ? 1 : -1) * r * .22,
              o.dx + (x + .4) * r,
              y0,
            );
          }
          c.drawPath(path, p);
          c.drawPath(
            path.shift(Offset(0, -r * thick * .35)),
            Paint()
              ..color = Colors.white.withValues(alpha: .25)
              ..strokeWidth = r * .025
              ..style = PaintingStyle.stroke,
          );
        }
    }
  }

  // ──────────────────────────── Toppings ───────────────────────────────────

  /// Draws [t] on a dome centred at [o] with radius [r]. Returns the new
  /// peak height so stacked toppings (whipped → cherry) sit correctly.
  static double drawTopping(Canvas c, Offset o, double r, MenuItem t, double peakY, int seed) {
    final rnd = math.Random(seed);
    Offset onDome({double minR = .15, double maxR = .9, double maxY = .05}) {
      while (true) {
        final ang = -math.pi + rnd.nextDouble() * math.pi;
        final rad = (minR + rnd.nextDouble() * (maxR - minR)) * r;
        final p = o + Offset(math.cos(ang) * rad, math.sin(ang) * rad * .9);
        if (p.dy < o.dy + r * maxY) return p;
      }
    }

    switch (t.topping!) {
      case ToppingKind.fudge:
      case ToppingKind.caramel:
        final fudge = t.topping == ToppingKind.fudge;
        final col = t.color;
        final paint = Paint()
          ..shader = RadialGradient(
            center: const Alignment(-.4, -.6),
            colors: [lighten(col, .3), col, darken(col, .3)],
          ).createShader(Rect.fromCircle(center: o, radius: r));
        if (fudge) {
          final oval = Rect.fromCenter(center: o, width: r * 2.14, height: r * 1.96);
          final cap = Path()..arcTo(oval, math.pi + .05, math.pi - .1, true);
          final y = o.dy - r * .02;
          final drips = [.25, .55, .35, .7, .3, .5, .2];
          final xr = o.dx + r * 1.05, xl = o.dx - r * 1.05;
          final step = (xr - xl) / drips.length;
          for (var i = 0; i < drips.length; i++) {
            final x = xr - i * step;
            final len = r * drips[i] * (.7 + rnd.nextDouble() * .5);
            cap.cubicTo(x - step * .1, y + len, x - step * .9, y + len, x - step, y);
          }
          cap.close();
          c.drawPath(cap, paint);
        } else {
          final p = Paint()
            ..shader = paint.shader
            ..strokeWidth = r * .1
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke;
          for (var k = 0; k < 3; k++) {
            final y0 = o.dy - r * (.7 - k * .3);
            final half = r * math.sqrt(math.max(0, 1 - math.pow((y0 - o.dy) / r, 2)));
            final path = Path()..moveTo(o.dx - half, y0 + r * .1);
            path.cubicTo(o.dx - half * .3, y0 - r * .25, o.dx + half * .3,
                y0 + r * .35, o.dx + half, y0 - r * .05);
            c.drawPath(path, p);
          }
          for (final dx in [-.55, .2, .7]) {
            final x = o.dx + dx * r;
            final top = o.dy + r * .05;
            c.drawLine(Offset(x, top), Offset(x, top + r * (.25 + rnd.nextDouble() * .3)), p);
          }
        }
        c.drawArc(
          Rect.fromCenter(center: o, width: r * 1.5, height: r * 1.35),
          3.7,
          .6,
          false,
          Paint()
            ..color = Colors.white.withValues(alpha: .45)
            ..strokeWidth = r * .06
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke,
        );
      case ToppingKind.sprinkles:
        const cols = [
          Color(0xFFFF5D8F),
          Color(0xFFFFD23F),
          Color(0xFF3EC1FF),
          Color(0xFF7BE07B),
          Color(0xFFB07CFF),
          Color(0xFFFFFFFF),
        ];
        for (var i = 0; i < 36; i++) {
          final p = onDome();
          c.save();
          c.translate(p.dx, p.dy);
          c.rotate(rnd.nextDouble() * math.pi);
          c.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset.zero, width: r * .16, height: r * .055),
                Radius.circular(r * .03)),
            Paint()..color = cols[i % cols.length],
          );
          c.restore();
        }
      case ToppingKind.curls:
        for (var i = 0; i < 10; i++) {
          final p = onDome(maxR: .8);
          final rect = Rect.fromCircle(center: p, radius: r * (.07 + rnd.nextDouble() * .05));
          final start = rnd.nextDouble() * math.pi * 2;
          c.drawArc(
              rect,
              start,
              4.2,
              false,
              Paint()
                ..color = t.color
                ..strokeWidth = r * .07
                ..strokeCap = StrokeCap.round
                ..style = PaintingStyle.stroke);
          c.drawArc(
              rect.deflate(r * .02),
              start + .4,
              2,
              false,
              Paint()
                ..color = lighten(t.color, .4)
                ..strokeWidth = r * .02
                ..style = PaintingStyle.stroke);
        }
      case ToppingKind.almonds:
        for (var i = 0; i < 11; i++) {
          final p = onDome();
          c.save();
          c.translate(p.dx, p.dy);
          c.rotate(rnd.nextDouble() * math.pi);
          final rect = Rect.fromCenter(center: Offset.zero, width: r * .2, height: r * .11);
          c.drawOval(rect, Paint()..color = t.color);
          c.drawOval(
              rect,
              Paint()
                ..color = darken(t.color, .3)
                ..strokeWidth = r * .02
                ..style = PaintingStyle.stroke);
          c.drawLine(Offset(-r * .05, 0), Offset(r * .05, 0),
              Paint()..color = darken(t.color, .2)..strokeWidth = r * .012);
          c.restore();
        }
      case ToppingKind.whipped:
        final base = math.min(peakY + r * .12, o.dy - r * .55);
        final tiers = [
          (w: r * 1.55, h: r * .42, y: base),
          (w: r * 1.15, h: r * .38, y: base - r * .26),
          (w: r * .72, h: r * .32, y: base - r * .48),
        ];
        for (final tier in tiers) {
          final rect = Rect.fromCenter(
              center: Offset(o.dx, tier.y), width: tier.w, height: tier.h);
          c.drawOval(
            rect,
            Paint()
              ..shader = const RadialGradient(
                center: Alignment(-.3, -.6),
                colors: [Colors.white, Color(0xFFF7F2EA), Color(0xFFD9D1C4)],
                stops: [0, .55, 1],
              ).createShader(rect),
          );
          for (var k = -2; k <= 2; k++) {
            c.drawArc(
              rect.deflate(2),
              math.pi * .25 + k * .22,
              .3,
              false,
              Paint()
                ..color = const Color(0xFFD8CFC0)
                ..strokeWidth = 1.2
                ..style = PaintingStyle.stroke,
            );
          }
        }
        final tipBase = base - r * .6;
        final tip = Path()
          ..moveTo(o.dx - r * .2, tipBase + r * .06)
          ..quadraticBezierTo(o.dx - r * .05, tipBase - r * .12, o.dx + r * .12, tipBase - r * .26)
          ..quadraticBezierTo(o.dx + r * .1, tipBase - r * .04, o.dx + r * .2, tipBase + r * .06)
          ..close();
        c.drawPath(tip, Paint()..color = const Color(0xFFFBF8F3));
        return tipBase - r * .2;
      case ToppingKind.berries:
        final spots = [
          o + Offset(-r * .45, -r * .62),
          o + Offset(r * .4, -r * .68),
          o + Offset(-r * .05, -r * .85),
          o + Offset(r * .7, -r * .3),
          o + Offset(-r * .75, -r * .25),
        ];
        for (var i = 0; i < spots.length; i++) {
          final p = spots[i];
          if (i.isEven) {
            final br = r * .13;
            c.drawCircle(
              p,
              br,
              Paint()
                ..shader = RadialGradient(
                  center: const Alignment(-.4, -.4),
                  colors: [const Color(0xFF7D86D8), t.color, const Color(0xFF1F1D55)],
                ).createShader(Rect.fromCircle(center: p, radius: br)),
            );
            c.drawCircle(p.translate(0, -br * .55), br * .22,
                Paint()..color = const Color(0xFF1C1A40));
          } else {
            for (var k = 0; k < 7; k++) {
              final a = k / 7 * math.pi * 2;
              final q = p + Offset(math.cos(a) * r * .08, math.sin(a) * r * .09);
              c.drawCircle(q, r * .06, Paint()..color = const Color(0xFFD42A4E));
              c.drawCircle(q.translate(-r * .02, -r * .02), r * .02,
                  Paint()..color = Colors.white.withValues(alpha: .45));
            }
            c.drawCircle(p, r * .06, Paint()..color = const Color(0xFFE0405F));
          }
        }
      case ToppingKind.cherry:
        final cr = r * .24;
        final p = Offset(o.dx + 2, math.min(peakY, o.dy - r * .82) - cr * .55);
        c.drawPath(
          Path()
            ..moveTo(p.dx, p.dy - cr * .8)
            ..cubicTo(p.dx + 2, p.dy - cr * 2, p.dx + cr * 1.1, p.dy - cr * 2.5,
                p.dx + cr * 1.5, p.dy - cr * 2.6),
          Paint()
            ..color = const Color(0xFF4F6B22)
            ..strokeWidth = r * .05
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke,
        );
        c.drawCircle(
          p.translate(0, 4),
          cr,
          Paint()
            ..color = Colors.black.withValues(alpha: .2)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        );
        c.drawCircle(
          p,
          cr,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-.35, -.4),
              colors: [const Color(0xFFFF5A6A), t.color, const Color(0xFF7A0010)],
              stops: const [0, .55, 1],
            ).createShader(Rect.fromCircle(center: p, radius: cr)),
        );
        c.drawOval(
          Rect.fromCenter(center: p.translate(-cr * .35, -cr * .35), width: cr * .45, height: cr * .3),
          Paint()..color = Colors.white.withValues(alpha: .7),
        );
        return p.dy - cr * 2.6;
    }
    return peakY;
  }

  /// Draws a whole creation in design space.
  static void drawCreation(
    Canvas c,
    Creation creation,
    Color accent, {
    double scoopDrop = 1,
    double toppingPop = 1,
    double basePop = 1,
  }) {
    final kind = creation.base.base!;
    groundShadow(c, kind);

    c.save();
    final pivot = Offset(cx, seatY(kind) + 80);
    final s = .9 + .1 * basePop;
    c.translate(pivot.dx, pivot.dy);
    c.scale(s);
    c.translate(-pivot.dx, -pivot.dy);
    drawBase(c, creation.base, accent);
    c.restore();

    final n = creation.scoops.length;
    for (var i = 0; i < n; i++) {
      var o = scoopCenter(kind, i);
      final newest = i == n - 1;
      if (newest && scoopDrop < 1) {
        o = o.translate(0, -(1 - scoopDrop) * 260);
      }
      drawScoop(c, o, scoopR, creation.scoops[i], creation.scoops[i].id.hashCode ^ (i * 977),
          castShadow: i > 0 || kind != BaseKind.cup);
    }

    if (kind == BaseKind.cup) drawBase(c, creation.base, accent, front: true);

    // toppings sit on the top scoop, or on the base when there are none
    final top = n == 0
        ? Offset(cx, seatY(kind) + 14)
        : scoopCenter(kind, n - 1);
    final r = n == 0 ? scoopR * .8 : scoopR;
    var peak = top.dy - r * .9;
    final ordered = [...creation.toppings]
      ..sort((a, b) => a.topping!.index.compareTo(b.topping!.index));
    final newestTopping = creation.toppings.isEmpty ? null : creation.toppings.last;
    for (final t in ordered) {
      final isNew = t == newestTopping && toppingPop < 1;
      if (isNew) {
        c.saveLayer(
          null,
          Paint()..color = Colors.white.withValues(alpha: toppingPop.clamp(0, 1)),
        );
        c.translate(0, -(1 - toppingPop) * 40);
      }
      peak = drawTopping(c, top, r, t, peak, t.id.hashCode ^ n);
      if (isNew) c.restore();
    }
  }

  /// Small icon used by the selection wheel and lists.
  static void drawThumb(Canvas c, Size size, MenuItem item, Color accent) {
    c.save();
    switch (item.category) {
      case MenuCategory.base:
        final scale = size.height / 230;
        final shift = item.base == BaseKind.cup || item.base == BaseKind.waffleBowl ? 160.0 : 175.0;
        c.translate(size.width / 2 - TreatArt.cx * scale, size.height / 2 - shift * scale);
        c.scale(scale);
        drawBase(c, item, accent);
        if (item.base == BaseKind.cup) drawBase(c, item, accent, front: true);
      case MenuCategory.flavour:
        final r = size.width * .36;
        drawScoop(c, Offset(size.width / 2, size.height * .5), r, item, item.id.hashCode,
            castShadow: false);
      case MenuCategory.topping:
        final r = size.width * .42;
        final o = Offset(size.width / 2, size.height * .66);
        // neutral cream mound to show the topping on
        drawScoop(
          c,
          o,
          r,
          const MenuItem(
            id: 'mound',
            name: '',
            description: '',
            price: 0,
            category: MenuCategory.flavour,
            color: Color(0xFFF6EBD7),
            shade: Color(0xFFDCC8A6),
          ),
          7,
          castShadow: false,
        );
        drawTopping(c, o, r, item, o.dy - r * .9, item.id.hashCode);
    }
    c.restore();
  }
}

/// Paints a full creation scaled to fit its box.
class TreatPainter extends CustomPainter {
  TreatPainter({
    required this.creation,
    required this.accent,
    this.scoopDrop = 1,
    this.toppingPop = 1,
    this.basePop = 1,
  });

  final Creation creation;
  final Color accent;
  final double scoopDrop;
  final double toppingPop;
  final double basePop;

  @override
  void paint(Canvas canvas, Size size) {
    final ds = TreatArt.designSize;
    final s = math.min(size.width / ds.width, size.height / ds.height);
    canvas.save();
    canvas.translate((size.width - ds.width * s) / 2, (size.height - ds.height * s) / 2);
    canvas.scale(s);
    TreatArt.drawCreation(canvas, creation, accent,
        scoopDrop: scoopDrop, toppingPop: toppingPop, basePop: basePop);
    canvas.restore();
  }

  @override
  bool shouldRepaint(TreatPainter oldDelegate) =>
      oldDelegate.creation != creation ||
      oldDelegate.accent != accent ||
      oldDelegate.scoopDrop != scoopDrop ||
      oldDelegate.toppingPop != toppingPop ||
      oldDelegate.basePop != basePop;
}

class ThumbPainter extends CustomPainter {
  ThumbPainter(this.item, this.accent);
  final MenuItem item;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) => TreatArt.drawThumb(canvas, size, item, accent);

  @override
  bool shouldRepaint(ThumbPainter oldDelegate) => oldDelegate.item != item || oldDelegate.accent != accent;
}

