import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _lightEffects = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Réglages')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Effets allégés'),
            subtitle: const Text(
              'Moins d\'animations pour économiser la batterie (sera actif avec les thèmes animés)',
            ),
            value: _lightEffects,
            onChanged: (v) => setState(() => _lightEffects = v),
          ),
          const ListTile(
            leading: Icon(Icons.equalizer),
            title: Text('Égaliseur'),
            subtitle: Text('Arrive en phase 9'),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Version'),
            subtitle: Text('Vibe 0.1.0 (phases 1 et 2)'),
          ),
        ],
      ),
    );
  }
}
