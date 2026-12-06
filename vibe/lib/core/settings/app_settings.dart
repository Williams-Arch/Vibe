import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Réglages généraux de l'app (mémorisés).
class AppSettings extends ChangeNotifier {
  bool _lightEffects = false;

  bool get lightEffects => _lightEffects;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _lightEffects = prefs.getBool('light_effects') ?? false;
    } catch (_) {}
  }

  Future<void> setLightEffects(bool value) async {
    _lightEffects = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('light_effects', value);
    } catch (_) {}
  }
}

final appSettings = AppSettings();
