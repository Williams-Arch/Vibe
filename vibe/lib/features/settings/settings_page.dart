import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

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
              const _BackgroundSection(),
              const ListTile(
                leading: Icon(Icons.equalizer),
                title: Text('Égaliseur'),
                subtitle: Text('Arrive en phase 9'),
              ),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Version'),
                subtitle: Text('Vibe 0.3.1 (arrière-plan, minuterie, tri, titres propres)'),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Diagnostic et réglages pour que la musique reste active en arrière-plan.
class _BackgroundSection extends StatefulWidget {
  const _BackgroundSection();

  @override
  State<_BackgroundSection> createState() => _BackgroundSectionState();
}

class _BackgroundSectionState extends State<_BackgroundSection>
    with WidgetsBindingObserver {
  bool? _notif;
  bool? _battery;
  bool? _audio;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    bool? n, b, a;
    try {
      n = await Permission.notification.isGranted;
    } catch (_) {}
    try {
      b = await Permission.ignoreBatteryOptimizations.isGranted;
    } catch (_) {}
    try {
      a = (await Permission.audio.isGranted) ||
          (await Permission.storage.isGranted);
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _notif = n;
      _battery = b;
      _audio = a;
    });
  }

  Future<void> _allowBackground() async {
    try {
      await Permission.notification.request();
      await Permission.ignoreBatteryOptimizations.request();
    } catch (_) {}
    await _refresh();
  }

  Widget _row(String label, bool? ok) {
    final icon = ok == null
        ? Icons.help_outline
        : (ok ? Icons.check_circle : Icons.cancel);
    final color = ok == null
        ? Colors.grey
        : (ok ? Colors.greenAccent : Colors.redAccent);
    return ListTile(
      dense: true,
      leading: Icon(icon, color: color),
      title: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(),
        ListTile(
          leading: const Icon(Icons.bolt),
          title: const Text('Autoriser en arrière-plan'),
          subtitle: const Text(
            'Notifications et exemption de batterie pour que la musique ne s’arrête pas',
          ),
          onTap: _allowBackground,
        ),
        ListTile(
          leading: const Icon(Icons.settings_applications),
          title: const Text('Ouvrir les réglages de Vibe'),
          subtitle: const Text('Batterie : choisis « Sans restriction »'),
          onTap: () => openAppSettings(),
        ),
        _row('Accès aux musiques', _audio),
        _row('Notifications autorisées', _notif),
        _row('Batterie sans restriction', _battery),
        const Divider(),
      ],
    );
  }
}
