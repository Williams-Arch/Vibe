import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Un thème Vibe = une palette de couleurs.
/// (Les mises en page spéciales de l'écran de lecture viendront plus tard.)
class VibeTheme {
  final String id;
  final String name;
  final String mood;
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color primary;
  final Color secondary;
  final Color textPrimary;
  final Color textSecondary;

  const VibeTheme({
    required this.id,
    required this.name,
    required this.mood,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.primary,
    required this.secondary,
    required this.textPrimary,
    required this.textSecondary,
  });

  ThemeData toThemeData() {
    final base = brightness == Brightness.dark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);
    final onPrimary =
        ThemeData.estimateBrightnessForColor(primary) == Brightness.dark
            ? Colors.white
            : Colors.black;
    final onSecondary =
        ThemeData.estimateBrightnessForColor(secondary) == Brightness.dark
            ? Colors.white
            : Colors.black;
    return base.copyWith(
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: primary,
        onPrimary: onPrimary,
        secondary: secondary,
        onSecondary: onSecondary,
        error: const Color(0xFFE24B4A),
        onError: Colors.white,
        surface: surface,
        onSurface: textPrimary,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primary.withAlpha(70),
      ),
    );
  }
}

class VibeThemes {
  static const neonGreen = VibeTheme(
    id: 'neon_green',
    name: 'Neon Green',
    mood: 'Moderne et minimaliste',
    brightness: Brightness.dark,
    background: Color(0xFF212428),
    surface: Color(0xFF2A2D32),
    primary: Color(0xFF22E06B),
    secondary: Color(0xFF16A34A),
    textPrimary: Color(0xFFF2F4F5),
    textSecondary: Color(0xFF8A9199),
  );

  static const cyberpunk = VibeTheme(
    id: 'cyberpunk',
    name: 'Cyberpunk',
    mood: 'Futuriste et lumineux',
    brightness: Brightness.dark,
    background: Color(0xFF0B0716),
    surface: Color(0xFF161028),
    primary: Color(0xFFFF2BD6),
    secondary: Color(0xFF00E5FF),
    textPrimary: Color(0xFFF5EEFF),
    textSecondary: Color(0xFF9C8FBF),
  );

  static const sunset = VibeTheme(
    id: 'sunset',
    name: 'Sunset',
    mood: 'Chaleureux et doux',
    brightness: Brightness.dark,
    background: Color(0xFF1C1209),
    surface: Color(0xFF2A1B0E),
    primary: Color(0xFFFF9F1C),
    secondary: Color(0xFFFFC857),
    textPrimary: Color(0xFFFFF3E0),
    textSecondary: Color(0xFFC49A6C),
  );

  static const luxuryGold = VibeTheme(
    id: 'luxury_gold',
    name: 'Luxury Gold',
    mood: 'Élégant et premium',
    brightness: Brightness.dark,
    background: Color(0xFF14110D),
    surface: Color(0xFF1F1A14),
    primary: Color(0xFFC9A24B),
    secondary: Color(0xFF8C6B2F),
    textPrimary: Color(0xFFF3E9D2),
    textSecondary: Color(0xFFA89A7C),
  );

  static const glass = VibeTheme(
    id: 'glass',
    name: 'Glass',
    mood: 'Verre dépoli et lumière',
    brightness: Brightness.dark,
    background: Color(0xFF10141C),
    surface: Color(0xFF1B2230),
    primary: Color(0xFF8FB8FF),
    secondary: Color(0xFFCFE0FF),
    textPrimary: Color(0xFFEAF1FF),
    textSecondary: Color(0xFF8C9AB5),
  );

  static const minimalDark = VibeTheme(
    id: 'minimal_dark',
    name: 'Minimal sombre',
    mood: 'Sobre et épuré',
    brightness: Brightness.dark,
    background: Color(0xFF0E0E0E),
    surface: Color(0xFF181818),
    primary: Color(0xFFFFFFFF),
    secondary: Color(0xFF9E9E9E),
    textPrimary: Color(0xFFF5F5F5),
    textSecondary: Color(0xFF8E8E8E),
  );

  static const minimalLight = VibeTheme(
    id: 'minimal_light',
    name: 'Minimal clair',
    mood: 'Lumineux et simple',
    brightness: Brightness.light,
    background: Color(0xFFF6F6F4),
    surface: Color(0xFFFFFFFF),
    primary: Color(0xFF111111),
    secondary: Color(0xFF555555),
    textPrimary: Color(0xFF111111),
    textSecondary: Color(0xFF666666),
  );

  static const all = <VibeTheme>[
    neonGreen,
    cyberpunk,
    sunset,
    luxuryGold,
    glass,
    minimalDark,
    minimalLight,
  ];
}

/// Garde le thème choisi, le mémorise et prévient l'app quand il change.
class ThemeController extends ChangeNotifier {
  VibeTheme _current = VibeThemes.neonGreen;

  VibeTheme get current => _current;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getString('theme_id');
      if (id != null) {
        for (final t in VibeThemes.all) {
          if (t.id == id) _current = t;
        }
      }
    } catch (_) {}
  }

  void select(VibeTheme theme) {
    _current = theme;
    notifyListeners();
    _save();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('theme_id', _current.id);
    } catch (_) {}
  }
}

final themeController = ThemeController();
