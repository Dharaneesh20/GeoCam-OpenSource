import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geocam/core/theme/neo_theme.dart';
import 'package:geocam/features/settings/settings_model.dart';
import 'package:geocam/features/splash/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettings();
  await settings.load();
  runApp(
    ProviderScope(
      overrides: [settingsProvider.overrideWith((_) => settings)],
      child: const GeoCamApp(),
    ),
  );
}

class GeoCamApp extends ConsumerWidget {
  const GeoCamApp({super.key, this.home});

  final Widget? home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return MaterialApp(
      title: 'GeoCam',
      debugShowCheckedModeBanner: false,
      theme: NeoTheme.light(),
      darkTheme: NeoTheme.dark(),
      themeMode: settings.flutterThemeMode,
      home: home ?? const SplashPage(),
    );
  }
}
