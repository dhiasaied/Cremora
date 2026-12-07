import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/palette.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/common.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../state/builder_controller.dart';
import '../../state/shop_controller.dart';
import '../builder/builder_screen.dart';
import '../cart/cart_screen.dart';
import '../theme_studio/accent_picker.dart';
import '../treat/treat_view.dart';
import 'creation_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  void _startBuilding(BuildContext context) {
    context.read<BuilderController>().reset();
    Navigator.of(context).push(BuilderScreen.route());
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: ResponsiveCenter(
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 16, 0),
              child: Row(children: [
                const CremoraLogo(size: 30),
                const Spacer(),
                CircleIconButton(
                  icon: Icons.palette_outlined,
                  tooltip: 'Theme colour',
                  onTap: () => showAccentSheet(context),
                ),
                const SizedBox(width: 8),
                CircleIconButton(
                  icon: Icons.shopping_bag_outlined,
                  badge: shop.cartCount,
                  tooltip: 'Your order',
                  onTap: () => Navigator.of(context).push(CartScreen.route()),
                ),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${_greeting()}, ${shop.guestName}',
                    style: TextStyle(color: cs.onSurfaceVariant, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('What are we\nscooping today?', style: text.displaySmall),
              ]),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: _HeroCard(onStart: () => _startBuilding(context)),
            ),
          ),
          SliverToBoxAdapter(child: _SectionTitle('Signature creations', action: 'Build your own', onAction: () => _startBuilding(context))),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 268,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: Catalog.signatures.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (_, i) => _SignatureCard(creation: Catalog.signatures[i]),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: _SectionTitle('Flavours of the season')),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 128,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: Catalog.flavours.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final f = Catalog.flavours[i];
                  return Pressable(
                    onTap: () {
                      context
                          .read<BuilderController>()
                          .load(Creation(base: Catalog.waffleCone, scoops: [f]));
                      Navigator.of(context).push(BuilderScreen.route());
                    },
                    child: SizedBox(
                      width: 84,
                      child: Column(children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerLow,
                            shape: BoxShape.circle,
                            border: Border.all(color: cs.outlineVariant),
                          ),
                          padding: const EdgeInsets.all(6),
                          child: ItemThumb(item: f),
                        ),
                        const SizedBox(height: 8),
                        Text(f.name,
                            maxLines: 2,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, height: 1.2)),
                      ]),
                    ),
                  );
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: _PromoBanner(),
            ),
          ),
          const SliverToBoxAdapter(child: _ThemeTeaser()),
          const SliverToBoxAdapter(child: SizedBox(height: 120)),
        ]),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 26, 12, 12),
        child: Row(children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
        ]),
      );
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.onStart});
  final VoidCallback onStart;

  static const _demo = Creation(
    base: Catalog.waffleCone,
    scoops: [Catalog.chocolate, Catalog.caramel, Catalog.vanilla],
    toppings: [Catalog.fudge, Catalog.cherry],
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final on = cs.onPrimary;
    return Pressable(
      scale: .98,
      onTap: onStart,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        height: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(cs.primary, Colors.white, .12)!,
              cs.primary,
              Color.lerp(cs.primary, Colors.black, .3)!,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: cs.primary.withValues(alpha: .35),
              blurRadius: 30,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Stack(children: [
          Positioned(
            right: -40,
            top: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .08),
              ),
            ),
          ),
          const Positioned(
            right: 0,
            top: 4,
            bottom: 4,
            width: 150,
            child: TreatView(creation: _demo, float: true),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 150, 22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Eyebrow('Scoop by scoop', color: on.withValues(alpha: .75)),
              const SizedBox(height: 8),
              Text('Build your\nown ice cream',
                  style: Theme.of(context)
                      .textTheme
                      .headlineMedium
                      ?.copyWith(color: on, fontSize: 26)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: on,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('Start building',
                      style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800)),
                  const SizedBox(width: 6),
                  Icon(Icons.arrow_forward_rounded, size: 18, color: cs.primary),
                ]),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _SignatureCard extends StatelessWidget {
  const _SignatureCard({required this.creation});
  final Creation creation;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final shop = context.watch<ShopController>();
    final fav = shop.isFavourite(creation);
    return Pressable(
      onTap: () => showCreationSheet(context, creation),
      child: Container(
        width: 176,
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Stack(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: .07),
                  borderRadius: BorderRadius.circular(22),
                ),
                padding: const EdgeInsets.all(8),
                child: TreatView(creation: creation, animate: false),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(creation.displayName,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 2),
                Row(children: [
                  Text(money(creation.price),
                      style: TextStyle(color: cs.primary, fontWeight: FontWeight.w800)),
                  const Spacer(),
                  Text('${creation.scoops.length} scoops',
                      style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
                ]),
              ]),
            ),
          ]),
          Positioned(
            right: 14,
            top: 14,
            child: Pressable(
              onTap: () => shop.toggleFavourite(creation),
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: cs.surfaceContainerLow, shape: BoxShape.circle),
                child: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    size: 18, color: fav ? cs.primary : cs.onSurfaceVariant),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cs.onSurface,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
          child: Icon(Icons.local_offer_rounded, color: cs.onPrimary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Golden hour · 3–5 pm',
                style: TextStyle(color: cs.surface, fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 2),
            Text('Third scoop on us when you build a triple.',
                style: TextStyle(color: cs.surface.withValues(alpha: .7), fontSize: 13)),
          ]),
        ),
      ]),
    );
  }
}

class _ThemeTeaser extends StatelessWidget {
  const _ThemeTeaser();

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 26, 0, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Row(children: [
            Expanded(
              child: Text('Make it yours', style: Theme.of(context).textTheme.titleLarge),
            ),
            Text(theme.accentName,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
          ]),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: CremoraPalette.presets.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) => AccentDot(preset: CremoraPalette.presets[i], size: 52),
          ),
        ),
      ]),
    );
  }
}
