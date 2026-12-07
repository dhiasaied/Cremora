import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import '../../state/builder_controller.dart';
import '../../state/shop_controller.dart';
import '../builder/builder_screen.dart';
import '../favourites/favourites_screen.dart';
import '../home/home_screen.dart';
import '../orders/orders_screen.dart';
import '../profile/profile_screen.dart';

/// Root with a floating pill navigation bar and a central "create" button.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _pages = [
    HomeScreen(),
    FavouritesScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        switchInCurve: Curves.easeOutCubic,
        transitionBuilder: (child, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, .02), end: Offset.zero).animate(a),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(_index), child: _pages[_index]),
      ),
      bottomNavigationBar: _NavBar(
        index: _index,
        onSelect: (i) => setState(() => _index = i),
        onCreate: () {
          context.read<BuilderController>().reset();
          Navigator.of(context).push(BuilderScreen.route());
        },
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.index, required this.onSelect, required this.onCreate});

  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final orders = context.select<ShopController, int>((s) => s.orders.length);

    Widget item(int i, IconData icon, IconData active, String label, {int badge = 0}) {
      final sel = index == i;
      return Expanded(
        child: Semantics(
          button: true,
          selected: sel,
          label: label,
          child: Pressable(
            onTap: () => onSelect(i),
            child: SizedBox(
              height: 64,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Badge(
                  isLabelVisible: badge > 0,
                  label: Text('$badge'),
                  backgroundColor: cs.primary,
                  textColor: cs.onPrimary,
                  child: Icon(sel ? active : icon,
                      color: sel ? cs.primary : cs.onSurfaceVariant, size: 24),
                ),
                const SizedBox(height: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: sel ? 16 : 0,
                  height: 4,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: ResponsiveCenter(
        maxWidth: 520,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            height: 72,
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: BorderRadius.circular(36),
              border: Border.all(color: cs.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .08),
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(children: [
              item(0, Icons.home_outlined, Icons.home_rounded, 'Home'),
              item(1, Icons.favorite_border_rounded, Icons.favorite_rounded, 'Favourites'),
              Tooltip(
                message: 'Build an ice cream',
                child: Pressable(
                  onTap: onCreate,
                  scale: .9,
                  child: Container(
                    width: 58,
                    height: 58,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: cs.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: cs.primary.withValues(alpha: .45),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Icon(Icons.icecream_rounded, color: cs.onPrimary, size: 28),
                  ),
                ),
              ),
              item(2, Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Orders',
                  badge: orders),
              item(3, Icons.person_outline_rounded, Icons.person_rounded, 'Profile'),
            ]),
          ),
        ),
      ),
    );
  }
}
