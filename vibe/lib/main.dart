import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';

import 'core/services/track_style_store.dart';
import 'core/services/user_data_store.dart';
import 'core/settings/app_settings.dart';
import 'core/theme/vibe_theme.dart';
import 'features/splash/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.williams.vibe.channel.audio',
    androidNotificationChannelName: 'Lecture Vibe',
    androidNotificationOngoing: true,
  );
  await Future.wait([
    themeController.load(),
    appSettings.load(),
    trackStyleStore.load(),
    userDataStore.load(),
  ]);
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
