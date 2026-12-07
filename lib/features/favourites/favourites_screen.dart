import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../state/builder_controller.dart';
import '../../state/shop_controller.dart';
import '../builder/builder_screen.dart';
import '../home/creation_sheet.dart';
import '../treat/treat_view.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final favs = shop.favourites;

    return SafeArea(
      bottom: false,
      child: ResponsiveCenter(
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Eyebrow('Saved'),
                const SizedBox(height: 4),
                Text('Your favourites', style: text.displaySmall),
              ]),
            ),
          ),
          if (favs.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 0, 32, 120),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.favorite_border_rounded, size: 64, color: cs.primary),
                  const SizedBox(height: 16),
                  Text('No favourites yet', style: text.headlineSmall),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the heart on any creation — or on your own build — to keep it here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: cs.onSurfaceVariant),
                  ),
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: () {
                      context.read<BuilderController>().reset();
                      Navigator.of(context).push(BuilderScreen.route());
                    },
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Create one now'),
                  ),
                ]),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisExtent: 250,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                delegate: SliverChildBuilderDelegate(
                  childCount: favs.length,
                  (context, i) => _FavCard(creation: favs[i]),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

class _FavCard extends StatelessWidget {
  const _FavCard({required this.creation});
  final Creation creation;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final shop = context.read<ShopController>();
    return Pressable(
      onTap: () => showCreationSheet(context, creation),
      child: Container(
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: cs.outlineVariant),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Stack(children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: cs.primary.withValues(alpha: .07),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.all(8),
                  child: TreatView(creation: creation, animate: false),
                ),
              ),
              Positioned(
                right: 6,
                top: 6,
                child: Pressable(
                  onTap: () => shop.toggleFavourite(creation),
                  child: Icon(Icons.favorite_rounded, color: cs.primary),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(creation.displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 4),
            child: Row(children: [
              Text(money(creation.price),
                  style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800)),
              const Spacer(),
              Pressable(
                onTap: () {
                  shop.addToCart(creation);
                  showCremoraToast(context, '${creation.displayName} added to your order');
                },
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                  child: Icon(Icons.add_rounded, size: 18, color: cs.onPrimary),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
