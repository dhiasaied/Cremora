import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/palette.dart';
import '../../core/theme/theme_controller.dart';
import '../../core/widgets/common.dart';
import '../../data/catalog.dart';
import '../../data/models.dart';
import '../treat/treat_view.dart';
import 'accent_picker.dart';

/// Full colour selector: curated presets plus a custom HSV mixer. Every
/// change is applied live to the whole app through [ThemeController].
class ThemeStudioScreen extends StatefulWidget {
  const ThemeStudioScreen({super.key});

  static Route<void> route() => MaterialPageRoute(builder: (_) => const ThemeStudioScreen());

  @override
  State<ThemeStudioScreen> createState() => _ThemeStudioScreenState();
}

class _ThemeStudioScreenState extends State<ThemeStudioScreen> {
  late HSVColor _hsv;

  static const _preview = Creation(
    base: Catalog.cup,
    scoops: [Catalog.strawberry, Catalog.vanilla],
    toppings: [Catalog.whipped, Catalog.cherry],
  );

  @override
  void initState() {
    super.initState();
    _hsv = HSVColor.fromColor(context.read<ThemeController>().accent);
  }

  void _apply(HSVColor hsv) {
    setState(() => _hsv = hsv);
    context.read<ThemeController>().setAccent(hsv.toColor());
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    // keep local HSV in sync when a preset is tapped
    if (theme.accent.argb != _hsv.toColor().argb) {
      _hsv = HSVColor.fromColor(theme.accent);
    }
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final hex =
        '#${theme.accent.argb.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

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
        title: const Text('Theme Studio'),
        actions: [
          TextButton(
            onPressed: () {
              theme.reset();
              showCremoraToast(context, 'Restored Royal Cobalt');
            },
            child: const Text('Reset'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ResponsiveCenter(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            // live preview card
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              height: 190,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [cs.primary, Color.lerp(cs.primary, Colors.black, .35)!],
                ),
              ),
              child: Row(children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CremoraLogo(size: 24, color: cs.onPrimary),
                        const Spacer(),
                        Text(theme.accentName,
                            style: text.headlineSmall?.copyWith(color: cs.onPrimary)),
                        Text(hex,
                            style: TextStyle(
                                color: cs.onPrimary.withValues(alpha: .75),
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 140, child: TreatView(creation: _preview, float: true)),
                const SizedBox(width: 8),
              ]),
            ),
            const SizedBox(height: 26),
            Text('Curated palettes', style: text.titleLarge),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: CremoraPalette.presets.length,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisExtent: 74,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (_, i) {
                final p = CremoraPalette.presets[i];
                final active = p.color.argb == theme.accent.argb;
                return Pressable(
                  onTap: () => theme.setAccent(p.color),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                          color: active ? p.color : cs.outlineVariant, width: active ? 2.5 : 1),
                    ),
                    child: Row(children: [
                      AccentDot(preset: p, size: 40),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                            Text(p.mood,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12)),
                          ],
                        ),
                      ),
                    ]),
                  ),
                );
              },
            ),
            const SizedBox(height: 28),
            Text('Mix your own', style: text.titleLarge),
            const SizedBox(height: 4),
            Text('Drag around the ring, then fine-tune.',
                style: TextStyle(color: cs.onSurfaceVariant)),
            const SizedBox(height: 18),
            Center(
              child: HueRing(
                hue: _hsv.hue,
                onChanged: (h) => _apply(_hsv.withHue(h)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.accent,
                    boxShadow: [
                      BoxShadow(color: theme.accent.withValues(alpha: .45), blurRadius: 24),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(hex,
                      style: TextStyle(
                          color: cs.onPrimary, fontWeight: FontWeight.w800, letterSpacing: 1)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _SliderRow(
              label: 'Richness',
              value: _hsv.saturation,
              min: .25,
              gradient: [
                _hsv.withSaturation(.25).toColor(),
                _hsv.withSaturation(1).toColor(),
              ],
              onChanged: (v) => _apply(_hsv.withSaturation(v)),
            ),
            _SliderRow(
              label: 'Depth',
              value: _hsv.value,
              min: .25,
              gradient: [
                _hsv.withValue(.25).toColor(),
                _hsv.withValue(1).toColor(),
              ],
              onChanged: (v) => _apply(_hsv.withValue(v)),
            ),
            const SizedBox(height: 16),
            Card(
              child: SwitchListTile.adaptive(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                secondary: Icon(theme.isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded),
                title: const Text('Dark mode', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('A late-night gelateria mood'),
                value: theme.isDark,
                onChanged: (_) => theme.toggleDark(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.gradient,
    this.min = 0,
  });

  final String label;
  final double value;
  final double min;
  final List<Color> gradient;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          SizedBox(
              width: 74,
              child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700))),
          Expanded(
            child: Stack(alignment: Alignment.center, children: [
              Container(
                height: 10,
                margin: const EdgeInsets.symmetric(horizontal: 22),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  gradient: LinearGradient(colors: gradient),
                ),
              ),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 0,
                  activeTrackColor: Colors.transparent,
                  inactiveTrackColor: Colors.transparent,
                  thumbColor: Colors.white,
                  overlayColor: gradient.last.withValues(alpha: .15),
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12, elevation: 4),
                ),
                child: Slider(value: value.clamp(min, 1), min: min, max: 1, onChanged: onChanged),
              ),
            ]),
          ),
        ]),
      );
}
