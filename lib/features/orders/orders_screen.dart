import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../state/shop_controller.dart';
import '../treat/treat_view.dart';
import 'order_tracking_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late final Timer _tick = Timer.periodic(const Duration(seconds: 2), (_) {
    if (mounted) setState(() {});
  });

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<ShopController>().orders;
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();

    return SafeArea(
      bottom: false,
      child: ResponsiveCenter(
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Eyebrow('History'),
                const SizedBox(height: 4),
                Text('Your orders', style: text.displaySmall),
              ]),
            ),
          ),
          if (orders.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 120),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.receipt_long_outlined, size: 64, color: cs.primary),
                  const SizedBox(height: 16),
                  Text('No orders yet', style: text.headlineSmall),
                  const SizedBox(height: 8),
                  Text('Orders you place appear here with live kitchen progress.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: cs.onSurfaceVariant)),
                ]),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
              sliver: SliverList.separated(
                itemCount: orders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final o = orders[i];
                  final stage = o.stageAt(now);
                  final (label, color) = switch (stage) {
                    OrderStage.received => ('Received', cs.tertiary),
                    OrderStage.scooping => ('Scooping', cs.primary),
                    OrderStage.ready => ('Ready', const Color(0xFF2FA86B)),
                    OrderStage.collected => ('Collected', cs.onSurfaceVariant),
                  };
                  return Pressable(
                    scale: .98,
                    onTap: () => Navigator.of(context).push(OrderTrackingScreen.route(o)),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(children: [
                          SizedBox(
                            width: 70,
                            height: 86,
                            child: Stack(children: [
                              for (var k = 0; k < o.lines.length.clamp(0, 3); k++)
                                Positioned(
                                  left: k * 14.0,
                                  top: 0,
                                  bottom: 0,
                                  width: 50,
                                  child: TreatView(creation: o.lines[k].creation, animate: false),
                                ),
                            ]),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(o.id, style: text.titleMedium),
                              const SizedBox(height: 2),
                              Text(
                                '${o.itemCount} item${o.itemCount == 1 ? '' : 's'} · ${TimeOfDay.fromDateTime(o.placedAt).format(context)}',
                                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: .12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(label,
                                      style: TextStyle(
                                          color: color, fontWeight: FontWeight.w800, fontSize: 12)),
                                ]),
                              ),
                            ]),
                          ),
                          Text(money(o.total), style: text.titleMedium),
                          const SizedBox(width: 4),
                          Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                        ]),
                      ),
                    ),
                  );
                },
              ),
            ),
        ]),
      ),
    );
  }
}
