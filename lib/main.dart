import 'package:flutter/material.dart';
import 'package:appforge/appforge.dart';

import 'core/theme/cockpit_theme.dart';
import 'core/translations/autoforge_translations.dart';
import 'core/services/telemetry_controller.dart';
import 'modules/cockpit/views/cockpit_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize POSIX crash-safe atomic AppStorage for default and in-car telemetry
  await App.initStorage();
  await AppStorage.init(container: 'autoforge_car');

  // 2. Register core TelemetryController in AppLocator service registry
  App.put(TelemetryController(), permanent: true);

  // 3. Start background connectivity monitor for connected car LTE/5G state
  App.startConnectivityMonitor();

  // 4. Run application wrapped in MasterApp root container
  runApp(const AutoForgeApp());
}

class AutoForgeApp extends StatelessWidget {
  const AutoForgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MasterApp(
      title: 'AutoForge Cockpit',
      // Automotive baseline widescreen display geometry (16:9 / 1280x720)
      designSize: const Size(1280, 720),
      // World-class BiDi & Arabic engine
      translations: AutoForgeTranslations(),
      initialLocale: const Locale('en'),
      fallbackLocale: const Locale('en'),
      persistLocale: true,
      // High-contrast automotive theme definitions
      theme: CockpitTheme.lightTheme,
      darkTheme: CockpitTheme.darkTheme,
      themeMode: ThemeMode.dark,
      persistTheme: true,
      debugShowCheckedModeBanner: false,
      home: const CockpitHomeScreen(),
    );
  }
}
