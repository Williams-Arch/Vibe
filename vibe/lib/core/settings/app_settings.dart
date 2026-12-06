import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/sort_mode.dart';

/// Réglages généraux de l'app (mémorisés).
class AppSettings extends ChangeNotifier {
  bool _lightEffects = false;
  SortMode _sortMode = SortMode.recent;

  bool get lightEffects => _lightEffects;
  SortMode get sortMode => _sortMode;

  Future<void> setSortMode(SortMode mode) async {
    _sortMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('sort_mode', mode.index);
    } catch (_) {}
  }

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _lightEffects = prefs.getBool('light_effects') ?? false;
      final si = prefs.getInt('sort_mode');
      if (si != null && si >= 0 && si < SortMode.values.length) {
        _sortMode = SortMode.values[si];
      }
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
