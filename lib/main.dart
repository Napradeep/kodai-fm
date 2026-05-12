import 'package:flutter/material.dart';
import 'package:kodai_fm/core/di/injection_container.dart' as di;
import 'package:kodai_fm/core/theme/app_theme.dart';

import 'package:kodai_fm/features/radio/presentation/pages/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize dependency injection which starts the audio service
  await di.init();

  runApp(const KodaiFmApp());
}

class KodaiFmApp extends StatelessWidget {
  const KodaiFmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kodai FM',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}
