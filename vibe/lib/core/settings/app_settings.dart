import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Réglages généraux de l'app (mémorisés).
class AppSettings extends ChangeNotifier {
  bool _lightEffects = false;
  int _sortIndex = 0;

  bool get lightEffects => _lightEffects;
  int get sortIndex => _sortIndex;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _lightEffects = prefs.getBool('light_effects') ?? false;
      _sortIndex = prefs.getInt('sort_index') ?? 0;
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

  Future<void> setSortIndex(int value) async {
    _sortIndex = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('sort_index', value);
    } catch (_) {}
  }
}

final appSettings = AppSettings();
