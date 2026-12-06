import 'package:flutter/material.dart';

/// Écran provisoire pour les fonctions qui arrivent dans les prochaines phases.
class SoonPlaceholder extends StatelessWidget {
  final IconData icon;
  final String message;

  const SoonPlaceholder({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: cs.primary),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
