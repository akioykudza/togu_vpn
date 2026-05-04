import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/theme/app_theme.dart';
import 'app/theme/colors.dart';
import 'models/settings.dart';
import 'screens/shell_screen.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const ToguApp(),
    ),
  );
}

class ToguApp extends ConsumerWidget {
  const ToguApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final accent = AccentPalette.byId(settings.accentId);

    final dark = AppTheme.buildDark(accent);
    final light = AppTheme.buildLight(accent);

    final mode = switch (settings.brightness) {
      AppBrightness.dark => ThemeMode.dark,
      AppBrightness.light => ThemeMode.light,
      AppBrightness.system => ThemeMode.system,
    };

    return MaterialApp(
      title: 'Togu',
      debugShowCheckedModeBanner: false,
      theme: light,
      darkTheme: dark,
      themeMode: mode,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ru'),
        Locale('en'),
      ],
      locale: switch (settings.language) {
        AppLanguage.ru => const Locale('ru'),
        AppLanguage.en => const Locale('en'),
        AppLanguage.system => null,
      },
      builder: (context, child) {
        final density = settings.density.multiplier;
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(density),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const ShellScreen(),
    );
  }
}
