import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/constants/app_strings.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/providers/veya_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-edge friendly system chrome
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (_) {}

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const VeyaApp(),
    ),
  );
}

class VeyaApp extends ConsumerWidget {
  const VeyaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final a11y = ref.watch(accessibilityProvider);
    final lang = ref.watch(languageProvider);

    final light = AppTheme.applyAccessibility(AppTheme.lightTheme, a11y);
    final dark = AppTheme.applyAccessibility(AppTheme.darkTheme, a11y);

    return MaterialApp.router(
      title: 'VEYA',
      debugShowCheckedModeBanner: false,
      theme: light,
      darkTheme: dark,
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final minScale = a11y.blindAccessibility
            ? 1.22
            : (a11y.tremorControl ? 1.08 : 1.0);
        final currentScale = mq.textScaler.scale(1.0);
        final targetScale = currentScale < minScale ? minScale : currentScale;

        return VeyaLangScope(
          languageCode: lang,
          child: MediaQuery(
            data: mq.copyWith(
              textScaler: TextScaler.linear(targetScale.clamp(1.0, 1.55)),
              boldText: a11y.blindAccessibility || mq.boldText,
              disableAnimations: a11y.tremorControl || mq.disableAnimations,
              accessibleNavigation:
                  a11y.blindAccessibility || mq.accessibleNavigation,
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
