import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/splash/splash_screen.dart';
import 'state/builder_controller.dart';
import 'state/shop_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (_) {
    // Persistence is optional; the app still works in-memory.
  }
  runApp(CremoraApp(prefs: prefs));
}

class CremoraApp extends StatelessWidget {
  const CremoraApp({super.key, this.prefs});

  final SharedPreferences? prefs;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController(prefs)),
        ChangeNotifierProvider(create: (_) => BuilderController()),
        ChangeNotifierProvider(create: (_) => ShopController()),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) {
          final light = AppTheme.build(theme.accent, Brightness.light);
          final dark = AppTheme.build(theme.accent, Brightness.dark);
          return AnnotatedRegion<SystemUiOverlayStyle>(
            value: theme.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
            child: MaterialApp(
              title: 'Cremora',
              debugShowCheckedModeBanner: false,
              theme: light,
              darkTheme: dark,
              themeMode: theme.mode,
              themeAnimationDuration: const Duration(milliseconds: 450),
              themeAnimationCurve: Curves.easeOutCubic,
              home: const SplashScreen(),
            ),
          );
        },
      ),
    );
  }
}
