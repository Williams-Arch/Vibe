import 'package:flutter/material.dart';

import 'core/theme/vibe_theme.dart';
import 'features/splash/splash_page.dart';

void main() {
  runApp(const VibeApp());
}

class VibeApp extends StatelessWidget {
  const VibeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        return MaterialApp(
          title: 'Vibe',
          debugShowCheckedModeBanner: false,
          theme: themeController.current.toThemeData(),
          home: const SplashPage(),
        );
      },
    );
  }
}
