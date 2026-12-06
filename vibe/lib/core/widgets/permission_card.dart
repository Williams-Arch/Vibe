import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../services/library_controller.dart';

/// Carte qui explique pourquoi Vibe demande l'accès aux musiques.
class PermissionCard extends StatelessWidget {
  const PermissionCard({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final denied = libraryController.permanentlyDenied;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.primary.withAlpha(120)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.library_music, size: 44, color: cs.primary),
          const SizedBox(height: 12),
          const Text(
            'Vibe a besoin d’accéder à tes musiques pour les afficher et les lire. '
            'Rien ne quitte ton téléphone.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              if (denied) {
                openAppSettings();
              } else {
                libraryController.requestAndScan();
              }
            },
            child: Text(denied ? 'Ouvrir les réglages' : 'Autoriser l’accès'),
          ),
        ],
      ),
    );
  }
}
