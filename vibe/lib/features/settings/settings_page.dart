import 'package:flutter/material.dart';

import '../../core/services/library_controller.dart';
import '../../core/settings/app_settings.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Réglages')),
          body: ListView(
            children: [
              SwitchListTile(
                title: const Text('Effets allégés'),
                subtitle: const Text(
                  'Coupe les animations de l’écran de lecture pour économiser la batterie',
                ),
                value: appSettings.lightEffects,
                onChanged: appSettings.setLightEffects,
              ),
              ListTile(
                leading: const Icon(Icons.refresh),
                title: const Text('Réanalyser mes musiques'),
                subtitle: const Text('Relance la détection des morceaux'),
                onTap: libraryController.requestAndScan,
              ),
              const ListTile(
                leading: Icon(Icons.equalizer),
                title: Text('Égaliseur'),
                subtitle: Text('Arrive en phase 9'),
              ),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Version'),
                subtitle: Text('Vibe 0.2.0 (lecteur, bibliothèque, images)'),
              ),
            ],
          ),
        );
      },
    );
  }
}
