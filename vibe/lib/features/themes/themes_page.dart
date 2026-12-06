import 'package:flutter/material.dart';

import '../../core/theme/vibe_theme.dart';

class ThemesPage extends StatelessWidget {
  const ThemesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, _) {
        final current = themeController.current;
        return Scaffold(
          appBar: AppBar(title: const Text('Thèmes')),
          body: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: VibeThemes.all.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final t = VibeThemes.all[i];
              final selected = t.id == current.id;
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => themeController.select(t),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: t.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected
                          ? t.primary
                          : t.textSecondary.withAlpha(60),
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      _Dot(t.primary),
                      const SizedBox(width: 6),
                      _Dot(t.secondary),
                      const SizedBox(width: 6),
                      _Dot(t.background),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.name,
                              style: TextStyle(
                                color: t.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              t.mood,
                              style: TextStyle(
                                color: t.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (selected)
                        Icon(Icons.check_circle, color: t.primary),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;

  const _Dot(this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24),
      ),
    );
  }
}
