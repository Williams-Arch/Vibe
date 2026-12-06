import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/services/library_controller.dart';
import '../../core/services/player_controller.dart';
import '../../core/settings/app_settings.dart';

class _DiagRow {
  final String label;
  final String value;
  final bool ok;
  const _DiagRow(this.label, this.value, this.ok);
}

String _fr(PermissionStatus s) {
  if (s.isGranted) return 'autorisé';
  if (s.isPermanentlyDenied) return 'refusé (définitif)';
  if (s.isLimited) return 'limité';
  return 'refusé';
}

Future<_DiagRow> _perm(String label, Permission p) async {
  try {
    final s = await p.status;
    return _DiagRow(label, _fr(s), s.isGranted);
  } catch (_) {
    return _DiagRow(label, 'inconnu', false);
  }
}

Future<List<_DiagRow>> _loadDiag() async {
  final rows = <_DiagRow>[
    await _perm('Notifications', Permission.notification),
    await _perm('Musique et audio', Permission.audio),
    await _perm('Stockage (anciens Android)', Permission.storage),
    await _perm('Sans restriction batterie', Permission.ignoreBatteryOptimizations),
  ];
  final player = playerController.player;
  rows.add(
    _DiagRow(
      'Lecteur',
      '${player.processingState.name}${player.playing ? ', en lecture' : ''}',
      true,
    ),
  );
  return rows;
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late Future<List<_DiagRow>> _diag = _loadDiag();

  void _refresh() => setState(() => _diag = _loadDiag());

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
              const Divider(),
              ListTile(
                leading: const Icon(Icons.battery_charging_full),
                title: const Text('Autoriser en arrière-plan'),
                subtitle: const Text(
                  'Évite que le téléphone coupe la musique quand tu quittes l’app',
                ),
                onTap: () async {
                  try {
                    await Permission.ignoreBatteryOptimizations.request();
                  } catch (_) {}
                  _refresh();
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_applications),
                title: const Text('Ouvrir les réglages de Vibe'),
                subtitle: const Text('Notifications, batterie, autorisations'),
                onTap: openAppSettings,
              ),
              ExpansionTile(
                leading: const Icon(Icons.health_and_safety_outlined),
                title: const Text('Diagnostic de la lecture'),
                onExpansionChanged: (open) {
                  if (open) _refresh();
                },
                children: [
                  FutureBuilder<List<_DiagRow>>(
                    future: _diag,
                    builder: (context, snap) {
                      final rows = snap.data;
                      if (rows == null) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: LinearProgressIndicator(),
                        );
                      }
                      return Column(
                        children: [
                          for (final r in rows)
                            ListTile(
                              dense: true,
                              leading: Icon(
                                r.ok ? Icons.check_circle : Icons.cancel,
                                color: r.ok ? Colors.green : Colors.redAccent,
                              ),
                              title: Text(r.label),
                              subtitle: Text(r.value),
                            ),
                          TextButton(
                            onPressed: _refresh,
                            child: const Text('Actualiser'),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
              const Divider(),
              const ListTile(
                leading: Icon(Icons.equalizer),
                title: Text('Égaliseur'),
                subtitle: Text('Arrive en phase 9'),
              ),
              const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Version'),
                subtitle: Text('Vibe 0.3.0'),
              ),
            ],
          ),
        );
      },
    );
  }
}
