import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../treat/treat_view.dart';

/// Live (simulated) kitchen progress for a placed order.
class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key, required this.order});
  final Order order;

  static Route<void> route(Order o) => PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, __, ___) => OrderTrackingScreen(order: o),
        transitionsBuilder: (_, a, __, child) => FadeTransition(
          opacity: a,
          child: ScaleTransition(
            scale: Tween(begin: .96, end: 1.0)
                .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
      );

  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  late final Timer _timer;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.order;
    final stage = o.stageAt(DateTime.now());
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final (title, subtitle) = switch (stage) {
      OrderStage.received => ('Order received', 'We\'ve got it — warming up the scoops.'),
      OrderStage.scooping => ('Scooping now', 'Your creations are being hand-built.'),
      OrderStage.ready => ('Ready for pickup!', 'Show this code at the counter.'),
      OrderStage.collected => ('Enjoy!', 'Thanks for choosing Cremora.'),
    };

    return Scaffold(
      body: SafeArea(
        child: ResponsiveCenter(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(children: [
                CircleIconButton(
                  icon: Icons.close_rounded,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
                const Spacer(),
                const CremoraLogo(size: 24),
                const Spacer(),
                const SizedBox(width: 44),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                children: [
                  SizedBox(
                    height: 260,
                    child: Stack(alignment: Alignment.center, children: [
                      _Pulse(color: cs.primary, active: stage.index < 2),
                      PageView.builder(
                        itemCount: o.lines.length,
                        onPageChanged: (i) => setState(() => _page = i),
                        itemBuilder: (_, i) => Padding(
                          padding: const EdgeInsets.all(16),
                          child: TreatView(creation: o.lines[i].creation, float: true),
                        ),
                      ),
                    ]),
                  ),
                  if (o.lines.length > 1)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < o.lines.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _page ? 18 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: i == _page ? cs.primary : cs.outlineVariant,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 18),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: Column(
                      key: ValueKey(stage),
                      children: [
                        Text(title, style: text.displaySmall, textAlign: TextAlign.center),
                        const SizedBox(height: 6),
                        Text(subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: cs.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  _Stepper(stage: stage),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Eyebrow('Pickup code'),
                          const SizedBox(height: 4),
                          Text(o.id, style: text.headlineMedium?.copyWith(color: cs.primary)),
                        ]),
                        const Spacer(),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text('${o.itemCount} item${o.itemCount == 1 ? '' : 's'}',
                              style: TextStyle(color: cs.onSurfaceVariant)),
                          Text(money(o.total), style: text.titleLarge),
                        ]),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: FilledButton(
                onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                child: const Text('Back to home'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.stage});
  final OrderStage stage;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    const labels = ['Received', 'Scooping', 'Ready'];
    const icons = [Icons.receipt_long_rounded, Icons.icecream_rounded, Icons.done_all_rounded];
    return Row(children: [
      for (var i = 0; i < 3; i++) ...[
        Column(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i <= stage.index ? cs.primary : cs.surfaceContainer,
            ),
            child: Icon(icons[i],
                size: 22, color: i <= stage.index ? cs.onPrimary : cs.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Text(labels[i],
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: i <= stage.index ? cs.onSurface : cs.onSurfaceVariant,
              )),
        ]),
        if (i < 2)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: i < stage.index ? 1 : 0),
                  duration: const Duration(milliseconds: 700),
                  builder: (_, v, __) => LinearProgressIndicator(
                    value: v,
                    minHeight: 4,
                    color: cs.primary,
                    backgroundColor: cs.surfaceContainer,
                  ),
                ),
              ),
            ),
          ),
      ],
    ]);
  }
}

class _Pulse extends StatefulWidget {
  const _Pulse({required this.color, required this.active});
  final Color color;
  final bool active;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Stack(alignment: Alignment.center, children: [
          for (final off in [0.0, .5])
            Builder(builder: (_) {
              final t = (_c.value + off) % 1;
              return Container(
                width: 140 + 120 * t,
                height: 140 + 120 * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withValues(alpha: (widget.active ? .16 : .08) * (1 - t)),
                ),
              );
            }),
          Container(
            width: 170,
            height: 170,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: widget.color.withValues(alpha: .1),
            ),
          ),
        ]),
      );
}
