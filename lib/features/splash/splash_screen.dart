import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/widgets/common.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../shell/main_shell.dart';
import '../treat/treat_view.dart';

/// Brand intro: scoops drop onto a cone one by one, then the wordmark rises.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _sequence = [Catalog.strawberry, Catalog.vanilla, Catalog.chocolate];
  Creation _creation = const Creation(base: Catalog.waffleCone);
  bool _showText = false;
  final _timers = <Timer>[];

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < _sequence.length; i++) {
      _timers.add(Timer(Duration(milliseconds: 350 + i * 420), () {
        setState(() => _creation =
            _creation.copyWith(scoops: [..._creation.scoops, _sequence[i]]));
      }));
    }
    _timers.add(Timer(const Duration(milliseconds: 1700), () {
      setState(() => _creation = _creation.copyWith(toppings: [Catalog.cherry]));
    }));
    _timers.add(Timer(const Duration(milliseconds: 1500), () => setState(() => _showText = true)));
    _timers.add(Timer(const Duration(milliseconds: 2900), _go));
  }

  void _go() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 600),
      pageBuilder: (_, __, ___) => const MainShell(),
      transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: GestureDetector(
        onTap: _go,
        child: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: .9,
              colors: [Color.lerp(cs.surface, cs.primary, .12)!, cs.surface],
            ),
          ),
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(width: 200, height: 300, child: TreatView(creation: _creation)),
              const SizedBox(height: 18),
              AnimatedOpacity(
                opacity: _showText ? 1 : 0,
                duration: const Duration(milliseconds: 500),
                child: AnimatedSlide(
                  offset: _showText ? Offset.zero : const Offset(0, .4),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutBack,
                  child: Column(children: [
                    const CremoraLogo(size: 48),
                    const SizedBox(height: 8),
                    Text('Crafted scoop by scoop',
                        style: TextStyle(
                          color: cs.onSurfaceVariant,
                          letterSpacing: 1.4,
                          fontWeight: FontWeight.w600,
                        )),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
