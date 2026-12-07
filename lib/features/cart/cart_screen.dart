import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../state/builder_controller.dart';
import '../../state/shop_controller.dart';
import '../builder/builder_screen.dart';
import '../orders/order_tracking_screen.dart';
import '../treat/treat_view.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  static Route<void> route() => MaterialPageRoute(builder: (_) => const CartScreen());

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Center(
            child: CircleIconButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
        leadingWidth: 64,
        title: const Text('Your order'),
      ),
      body: ResponsiveCenter(
        child: shop.cart.isEmpty
            ? _Empty(onBuild: () {
                context.read<BuilderController>().reset();
                Navigator.of(context).pushReplacement(BuilderScreen.route());
              })
            : Column(children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    itemCount: shop.cart.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) {
                      final line = shop.cart[i];
                      return Dismissible(
                        key: ValueKey(line.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 24),
                          decoration: BoxDecoration(
                            color: cs.error,
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Icon(Icons.delete_outline_rounded, color: cs.onError),
                        ),
                        onDismissed: (_) {
                          final removed = shop.removeLine(line);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(
                              content: Text('${line.creation.displayName} removed'),
                              action: SnackBarAction(
                                label: 'Undo',
                                onPressed: () {
                                  if (removed != null) shop.restoreLine(removed);
                                },
                              ),
                            ));
                        },
                        child: _LineCard(line: line),
                      );
                    },
                  ),
                ),
                _Summary(shop: shop, text: text),
              ]),
      ),
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({required this.line});
  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final shop = context.read<ShopController>();
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Container(
            width: 84,
            height: 104,
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: .08),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(6),
            child: TreatView(creation: line.creation, animate: false),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(line.creation.displayName, style: text.titleMedium),
              const SizedBox(height: 4),
              Text(
                line.creation.summary,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 10),
              Row(children: [
                Text(money(line.total), style: text.titleMedium),
                const Spacer(),
                QuantityStepper(
                  value: line.quantity,
                  onChanged: (d) => shop.changeQuantity(line, d),
                ),
              ]),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.shop, required this.text});
  final ShopController shop;
  final TextTheme text;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget line(String a, String b, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Text(a, style: bold ? text.titleMedium : TextStyle(color: cs.onSurfaceVariant)),
            const Spacer(),
            Text(b, style: bold ? text.titleLarge : const TextStyle(fontWeight: FontWeight.w700)),
          ]),
        );
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: .06), blurRadius: 24, offset: const Offset(0, -6)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Icon(Icons.storefront_rounded, color: cs.primary, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Pick up at the counter · ready in ~4 min',
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13)),
            ),
          ]),
          const SizedBox(height: 12),
          line('Subtotal (${shop.cartCount} items)', money(shop.subtotal)),
          line('Service', money(shop.fee)),
          const Divider(height: 18),
          line('Total', money(shop.total), bold: true),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () {
              HapticFeedback.heavyImpact();
              final order = shop.placeOrder();
              Navigator.of(context).pushReplacement(OrderTrackingScreen.route(order));
            },
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('Place order'),
              const SizedBox(width: 10),
              Text('·  ${money(shop.total)}'),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onBuild});
  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: .1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.icecream_outlined, size: 54, color: cs.primary),
          ),
          const SizedBox(height: 20),
          Text('Your order is empty', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text('Build something delicious, scoop by scoop.',
              textAlign: TextAlign.center,
              style: TextStyle(color: cs.onSurfaceVariant)),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onBuild,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Build an ice cream'),
          ),
        ]),
      ),
    );
  }
}
