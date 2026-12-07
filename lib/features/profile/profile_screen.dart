import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/theme_controller.dart';
import '../../core/widgets/common.dart';
import '../../state/shop_controller.dart';
import '../theme_studio/theme_studio_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context, ShopController shop) async {
    final ctl = TextEditingController(text: shop.guestName);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pickup name'),
        content: TextField(
          controller: ctl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Your name'),
          onSubmitted: (v) => Navigator.of(ctx).pop(v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(ctl.text), child: const Text('Save')),
        ],
      ),
    );
    if (name != null) shop.setGuestName(name);
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final theme = context.watch<ThemeController>();
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    Widget stat(String value, String label) => Expanded(
          child: Column(children: [
            Text(value, style: text.headlineSmall?.copyWith(color: cs.primary)),
            Text(label, style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
          ]),
        );

    Widget tile(IconData icon, String title, String subtitle,
            {Widget? trailing, VoidCallback? onTap}) =>
        ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: cs.primary, size: 22),
          ),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(subtitle),
          trailing: trailing ?? Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
        );

    return SafeArea(
      bottom: false,
      child: ResponsiveCenter(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 2),
              child: Eyebrow('Account'),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  Row(children: [
                    Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [cs.primary, Color.lerp(cs.primary, Colors.black, .3)!],
                        ),
                      ),
                      child: Text(
                        shop.guestName.characters.first.toUpperCase(),
                        style: text.headlineMedium?.copyWith(color: cs.onPrimary),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(shop.guestName, style: text.headlineSmall),
                        Text('Cremora Club · Gold scoop',
                            style: TextStyle(color: cs.onSurfaceVariant)),
                      ]),
                    ),
                    IconButton(
                      tooltip: 'Edit name',
                      onPressed: () => _editName(context, shop),
                      icon: const Icon(Icons.edit_rounded),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  Row(children: [
                    stat('${shop.orders.length}', 'Orders'),
                    stat('${shop.favourites.length}', 'Favourites'),
                    stat('${shop.orders.fold<int>(0, (s, o) => s + o.itemCount) * 10}', 'Points'),
                  ]),
                ]),
              ),
            ),
            const SizedBox(height: 22),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 2),
              child: Eyebrow('Appearance'),
            ),
            const SizedBox(height: 10),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                tile(
                  Icons.palette_rounded,
                  'Theme Studio',
                  theme.accentName,
                  onTap: () => Navigator.of(context).push(ThemeStudioScreen.route()),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(color: cs.primary, shape: BoxShape.circle),
                    ),
                    Icon(Icons.chevron_right_rounded, color: cs.onSurfaceVariant),
                  ]),
                ),
                const Divider(indent: 18, endIndent: 18),
                tile(
                  theme.isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  'Dark mode',
                  theme.isDark ? 'On' : 'Off',
                  onTap: theme.toggleDark,
                  trailing: Switch.adaptive(value: theme.isDark, onChanged: (_) => theme.toggleDark()),
                ),
              ]),
            ),
            const SizedBox(height: 22),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 2),
              child: Eyebrow('About'),
            ),
            const SizedBox(height: 10),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                tile(Icons.storefront_rounded, 'Our parlour', 'Open daily · 11 am – 11 pm',
                    onTap: () => showCremoraToast(context, 'See you soon at the counter!',
                        icon: Icons.storefront_rounded)),
                const Divider(indent: 18, endIndent: 18),
                tile(Icons.eco_rounded, 'Allergens & ingredients', 'Fresh, local, transparent',
                    onTap: () => showAboutDialog(
                          context: context,
                          applicationName: 'Cremora',
                          applicationVersion: '1.0.0',
                          children: const [
                            Text('All flavours are churned daily. Pistachio and almond toppings '
                                'contain tree nuts. Mango sorbet is dairy-free.'),
                          ],
                        )),
              ]),
            ),
            const SizedBox(height: 28),
            const Center(child: CremoraLogo(size: 22)),
            const SizedBox(height: 4),
            Center(
              child: Text('Version 1.0.0',
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}
