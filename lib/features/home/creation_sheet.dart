import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../state/builder_controller.dart';
import '../../state/shop_controller.dart';
import '../builder/builder_screen.dart';
import '../treat/treat_view.dart';

/// Bottom sheet showing a creation with "Remix" and "Add to order" actions.
Future<void> showCreationSheet(BuildContext context, Creation c) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (_) => _CreationSheet(creation: c),
    );

class _CreationSheet extends StatefulWidget {
  const _CreationSheet({required this.creation});
  final Creation creation;

  @override
  State<_CreationSheet> createState() => _CreationSheetState();
}

class _CreationSheetState extends State<_CreationSheet> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final c = widget.creation;
    final shop = context.watch<ShopController>();
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final fav = shop.isFavourite(c);

    return ResponsiveCenter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: cs.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 260,
            decoration: BoxDecoration(
              gradient: RadialGradient(colors: [
                cs.primary.withValues(alpha: .16),
                cs.primary.withValues(alpha: 0),
              ]),
            ),
            child: TreatView(creation: c, float: true),
          ),
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Eyebrow('Signature'),
                Text(c.displayName, style: text.headlineMedium),
              ]),
            ),
            IconButton.filledTonal(
              tooltip: 'Favourite',
              onPressed: () => shop.toggleFavourite(c),
              icon: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: fav ? cs.primary : null),
            ),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final i in [c.base, ...c.scoops, ...c.toppings])
              Container(
                padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: cs.outlineVariant),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  ItemThumb(item: i, size: 28),
                  const SizedBox(width: 6),
                  Text(i.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                ]),
              ),
          ]),
          const SizedBox(height: 18),
          Row(children: [
            Text(money(c.price * _qty), style: text.headlineSmall),
            const Spacer(),
            QuantityStepper(
              value: _qty,
              onChanged: (d) => setState(() => _qty = (_qty + d).clamp(1, 20)),
            ),
          ]),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  context.read<BuilderController>().load(c);
                  Navigator.of(context)
                    ..pop()
                    ..push(BuilderScreen.route());
                },
                icon: const Icon(Icons.tune_rounded),
                label: const Text('Remix'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  shop.addToCart(c, quantity: _qty);
                  Navigator.of(context).pop();
                  showCremoraToast(context, '${c.displayName} × $_qty added to your order');
                },
                icon: const Icon(Icons.shopping_bag_rounded),
                label: const Text('Add to order'),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
