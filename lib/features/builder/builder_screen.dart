import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../state/builder_controller.dart';
import '../../state/shop_controller.dart';
import '../cart/cart_screen.dart';
import '../treat/treat_view.dart';
import 'arc_wheel.dart';

/// The heart of Cremora: build an ice cream scoop by scoop.
class BuilderScreen extends StatefulWidget {
  const BuilderScreen({super.key});

  static Route<void> route() => PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 520),
        reverseTransitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, __, ___) => const BuilderScreen(),
        transitionsBuilder: (_, a, __, child) {
          final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
          return FadeTransition(
            opacity: c,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, .08), end: Offset.zero).animate(c),
              child: child,
            ),
          );
        },
      );

  @override
  State<BuilderScreen> createState() => _BuilderScreenState();
}

class _BuilderScreenState extends State<BuilderScreen> {
  String? _addedSignature;

  void _primary(BuilderController b) {
    final result = b.addFocused();
    switch (result) {
      case AddResult.added:
        HapticFeedback.mediumImpact();
      case AddResult.removed:
        HapticFeedback.lightImpact();
      case AddResult.full:
        HapticFeedback.heavyImpact();
        showCremoraToast(
          context,
          b.step == BuildStep.flavours
              ? 'Max ${Creation.maxScoops} scoops — try a topping next!'
              : 'Up to ${Creation.maxToppings} toppings per creation',
          icon: Icons.info_rounded,
          bottom: 96,
        );
      case AddResult.advanced:
        HapticFeedback.lightImpact();
    }
  }

  void _addToOrder(BuilderController b, ShopController shop) {
    if (b.creation.scoops.isEmpty) {
      showCremoraToast(context, 'Add at least one scoop first',
          icon: Icons.icecream_outlined, bottom: 96);
      b.goTo(BuildStep.flavours);
      return;
    }
    HapticFeedback.mediumImpact();
    shop.addToCart(b.creation);
    setState(() => _addedSignature = b.creation.signature);
    showCremoraToast(context, '${b.creation.displayName} added to your order', bottom: 96);
  }

  @override
  Widget build(BuildContext context) {
    final b = context.watch<BuilderController>();
    final shop = context.watch<ShopController>();
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final justAdded = _addedSignature == b.creation.signature;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-.3, -.1),
            radius: 1.1,
            colors: [
              Color.lerp(cs.surface, cs.primary, .07)!,
              cs.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: ResponsiveCenter(
            child: Column(children: [
              _Header(
                onBack: () => Navigator.of(context).maybePop(),
                onUndo: b.canUndo ? b.undo : null,
                cartCount: shop.cartCount,
                onCart: () => Navigator.of(context).push(CartScreen.route()),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 6, 22, 0),
                child: Row(children: [
                  Expanded(
                    child: Text('Build your ice cream', style: text.headlineSmall),
                  ),
                  if (!b.creation.isEmpty)
                    TextButton.icon(
                      onPressed: b.clear,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Clear'),
                    ),
                ]),
              ),
              const SizedBox(height: 10),
              _StepTabs(current: b.step, onTap: b.goTo, creation: b.creation),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: b.step == BuildStep.finish
                      ? _FinishPanel(key: const ValueKey('finish'), builder: b)
                      : _Stage(key: const ValueKey('stage'), builder: b),
                ),
              ),
              if (b.step != BuildStep.finish)
                _FocusInfo(builder: b, onPrimary: () => _primary(b)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                child: _OrderButton(
                  total: b.creation.price,
                  delta: b.focused != null && b.step != BuildStep.base && !b.isSelected(b.focused!)
                      ? b.focused!.price
                      : null,
                  justAdded: justAdded,
                  cartCount: shop.cartCount,
                  onAdd: () => _addToOrder(b, shop),
                  onView: () => Navigator.of(context).push(CartScreen.route()),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.onBack,
    required this.onUndo,
    required this.cartCount,
    required this.onCart,
  });

  final VoidCallback onBack;
  final VoidCallback? onUndo;
  final int cartCount;
  final VoidCallback onCart;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Row(children: [
          CircleIconButton(icon: Icons.arrow_back_rounded, onTap: onBack, tooltip: 'Back'),
          const Spacer(),
          const CremoraLogo(size: 26),
          const Spacer(),
          CircleIconButton(icon: Icons.undo_rounded, onTap: onUndo, tooltip: 'Undo'),
          const SizedBox(width: 8),
          CircleIconButton(
            icon: Icons.shopping_bag_outlined,
            onTap: onCart,
            badge: cartCount,
            tooltip: 'Your order',
          ),
        ]),
      );
}

class _StepTabs extends StatelessWidget {
  const _StepTabs({required this.current, required this.onTap, required this.creation});

  final BuildStep current;
  final ValueChanged<BuildStep> onTap;
  final Creation creation;

  String _count(BuildStep s) => switch (s) {
        BuildStep.flavours => creation.scoops.isEmpty ? '' : ' ${creation.scoops.length}',
        BuildStep.toppings => creation.toppings.isEmpty ? '' : ' ${creation.toppings.length}',
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          for (final s in BuildStep.values) ...[
            Pressable(
              onTap: () => onTap(s),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: s == current ? cs.primary : cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: s == current ? cs.primary : cs.outlineVariant),
                ),
                child: Text(
                  '${s.index + 1}  ${s.label}${_count(s)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: s == current ? cs.onPrimary : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

/// Treat preview on the left, arc wheel on the right.
class _Stage extends StatelessWidget {
  const _Stage({super.key, required this.builder});
  final BuilderController builder;

  @override
  Widget build(BuildContext context) {
    final b = builder;
    return LayoutBuilder(builder: (context, box) {
      final wheelW = (box.maxWidth * .34).clamp(120.0, 170.0);
      return Stack(children: [
        Positioned(
          left: 8,
          top: 8,
          bottom: 40,
          right: wheelW - 24,
          child: TreatView(creation: b.creation, float: true),
        ),
        Positioned(
          left: 20,
          bottom: 4,
          right: wheelW,
          child: _LayerChips(builder: b),
        ),
        Positioned(
          right: 0,
          top: 0,
          bottom: 0,
          width: wheelW,
          child: ArcWheel(
            items: b.items,
            focusIndex: b.focusIndex,
            onFocus: b.focus,
            onActivate: () => b.addFocused(),
            countOf: (item) => switch (item.category) {
              MenuCategory.base => 0,
              MenuCategory.flavour => b.scoopCount(item),
              MenuCategory.topping => b.isSelected(item) ? 1 : 0,
            },
          ),
        ),
      ]);
    });
  }
}

/// Small removable chips for each layer currently in the creation.
class _LayerChips extends StatelessWidget {
  const _LayerChips({required this.builder});
  final BuilderController builder;

  @override
  Widget build(BuildContext context) {
    final c = builder.creation;
    final cs = Theme.of(context).colorScheme;
    final chips = <Widget>[
      for (var i = 0; i < c.scoops.length; i++)
        _chip(context, c.scoops[i], () => builder.removeScoopAt(i)),
      for (final t in c.toppings) _chip(context, t, () => builder.removeTopping(t)),
    ];
    if (chips.isEmpty) {
      return Text(
        builder.step == BuildStep.base ? 'Spin the wheel to pick a base' : 'Tap + to add',
        style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12),
      );
    }
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }

  Widget _chip(BuildContext context, MenuItem item, VoidCallback onRemove) {
    final cs = Theme.of(context).colorScheme;
    return Pressable(
      onTap: onRemove,
      child: Container(
        padding: const EdgeInsets.fromLTRB(3, 3, 8, 3),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          ItemThumb(item: item, size: 26),
          const SizedBox(width: 2),
          Icon(Icons.close_rounded, size: 14, color: cs.onSurfaceVariant),
        ]),
      ),
    );
  }
}

/// Name, price and the round "+" for the focused wheel item.
class _FocusInfo extends StatelessWidget {
  const _FocusInfo({required this.builder, required this.onPrimary});
  final BuilderController builder;
  final VoidCallback onPrimary;

  @override
  Widget build(BuildContext context) {
    final b = builder;
    final item = b.focused;
    if (item == null) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final selected = b.isSelected(item);

    final eyebrow = switch (b.step) {
      BuildStep.base => 'Base',
      BuildStep.flavours => 'Flavours · ${b.creation.scoops.length}/${Creation.maxScoops}',
      BuildStep.toppings => 'Toppings · ${b.creation.toppings.length}/${Creation.maxToppings}',
      BuildStep.finish => '',
    };

    final (IconData icon, String tip) = switch (b.step) {
      BuildStep.base => (Icons.check_rounded, 'Use this base'),
      BuildStep.toppings when selected => (Icons.remove_rounded, 'Remove topping'),
      _ => (Icons.add_rounded, 'Add'),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 6, 20, 0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            transitionBuilder: (child, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, .25), end: Offset.zero).animate(a),
                child: child,
              ),
            ),
            layoutBuilder: (cur, prev) => Stack(
              alignment: Alignment.bottomLeft,
              children: [...prev, if (cur != null) cur],
            ),
            child: Column(
              key: ValueKey(item.id),
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(children: [
                  Eyebrow(eyebrow),
                  if (item.tag != null) ...[const SizedBox(width: 8), TagChip(item.tag!)],
                ]),
                const SizedBox(height: 4),
                Text(item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.headlineSmall?.copyWith(fontSize: 26)),
                const SizedBox(height: 2),
                Text(
                  '${b.step == BuildStep.base ? '' : '+'}${money(item.price)}  ·  ${item.description}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Tooltip(
          message: tip,
          child: Pressable(
            onTap: onPrimary,
            scale: .86,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: selected && b.step == BuildStep.toppings ? cs.onSurface : cs.primary,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withValues(alpha: .4),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (c, a) => RotationTransition(
                  turns: Tween(begin: .5, end: 1.0).animate(a),
                  child: ScaleTransition(scale: a, child: c),
                ),
                child: Icon(icon,
                    key: ValueKey(icon),
                    color: selected && b.step == BuildStep.toppings
                        ? cs.surface
                        : cs.onPrimary,
                    size: 28),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _OrderButton extends StatelessWidget {
  const _OrderButton({
    required this.total,
    required this.delta,
    required this.justAdded,
    required this.cartCount,
    required this.onAdd,
    required this.onView,
  });

  final double total;
  final double? delta;
  final bool justAdded;
  final int cartCount;
  final VoidCallback onAdd;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final on = cs.onPrimary;
    return Pressable(
      scale: .97,
      onTap: justAdded ? onView : onAdd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: justAdded ? cs.onSurface : cs.primary,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: cs.primary.withValues(alpha: .35),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: justAdded
              ? Row(key: const ValueKey('view'), children: [
                  Icon(Icons.shopping_bag_rounded, color: cs.surface, size: 20),
                  const SizedBox(width: 10),
                  Text('View order',
                      style: TextStyle(
                          color: cs.surface, fontWeight: FontWeight.w800, fontSize: 16)),
                  const Spacer(),
                  Text('$cartCount item${cartCount == 1 ? '' : 's'}',
                      style: TextStyle(color: cs.surface.withValues(alpha: .7))),
                  const SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, color: cs.surface, size: 20),
                ])
              : Row(key: const ValueKey('add'), children: [
                  Text('Add to order',
                      style: TextStyle(color: on, fontWeight: FontWeight.w800, fontSize: 16)),
                  const Spacer(),
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: delta == null ? 0 : 1,
                    child: Text('+${money(delta ?? 0)}',
                        style: TextStyle(
                            color: on.withValues(alpha: .7),
                            fontWeight: FontWeight.w600,
                            fontSize: 13)),
                  ),
                  const SizedBox(width: 12),
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: total),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, __) => Text(money(v),
                        style: TextStyle(
                            color: on, fontWeight: FontWeight.w800, fontSize: 17)),
                  ),
                ]),
        ),
      ),
    );
  }
}

/// Final review: name it, favourite it, see the breakdown.
class _FinishPanel extends StatefulWidget {
  const _FinishPanel({super.key, required this.builder});
  final BuilderController builder;

  @override
  State<_FinishPanel> createState() => _FinishPanelState();
}

class _FinishPanelState extends State<_FinishPanel> {
  late final _name = TextEditingController(text: widget.builder.creation.name ?? '');

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.builder;
    final c = b.creation;
    final shop = context.watch<ShopController>();
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final fav = shop.isFavourite(c);

    Widget row(MenuItem i, String group) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            ItemThumb(item: i, size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(i.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(group, style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
              ]),
            ),
            Text(money(i.price), style: const TextStyle(fontWeight: FontWeight.w700)),
          ]),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      children: [
        SizedBox(height: 230, child: TreatView(creation: c, float: true)),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: TextField(
                    controller: _name,
                    onChanged: b.rename,
                    textCapitalization: TextCapitalization.words,
                    style: text.titleLarge,
                    decoration: InputDecoration(
                      hintText: 'Name your creation',
                      border: InputBorder.none,
                      isDense: true,
                      prefixIcon: Icon(Icons.edit_rounded, size: 18, color: cs.onSurfaceVariant),
                      prefixIconConstraints: const BoxConstraints(minWidth: 28),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: fav ? 'Remove from favourites' : 'Save to favourites',
                  onPressed: () {
                    final now = shop.toggleFavourite(c);
                    showCremoraToast(
                      context,
                      now ? 'Saved to favourites' : 'Removed from favourites',
                      icon: now ? Icons.favorite_rounded : Icons.heart_broken_rounded,
                      bottom: 96,
                    );
                  },
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                    child: Icon(
                      fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      key: ValueKey(fav),
                      color: fav ? cs.primary : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ]),
              const Divider(height: 18),
              row(c.base, 'Base'),
              for (final s in c.scoops) row(s, 'Scoop'),
              for (final t in c.toppings) row(t, 'Topping'),
              if (c.scoops.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: OutlinedButton.icon(
                    onPressed: () => b.goTo(BuildStep.flavours),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add a scoop'),
                  ),
                ),
              const Divider(height: 18),
              Row(children: [
                Text('Total', style: text.titleMedium),
                const Spacer(),
                Text(money(c.price), style: text.titleLarge),
              ]),
            ]),
          ),
        ),
      ],
    );
  }
}
