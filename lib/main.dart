import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'services/settings_storage.dart';
import 'screens/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SettingsStorage().load();
  runApp(const NebulumiApp());
}

class NebulumiApp extends StatelessWidget {
  const NebulumiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Star Catching Game',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
