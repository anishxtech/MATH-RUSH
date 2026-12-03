import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_config.dart';

/// Local persistence for settings and high scores. Notifies listeners on
/// change so the UI (theme, high scores) updates immediately.
class StorageService extends ChangeNotifier {
  StorageService._(this._prefs);

  static late StorageService instance;

  static Future<void> init() async {
    instance = StorageService._(await SharedPreferences.getInstance());
  }

  final SharedPreferences _prefs;

  static const _kSound = 'sound';
  static const _kVibration = 'vibration';
  static const _kTheme = 'theme';
  static const _kLastMode = 'last_mode';
  static const _kLastDifficulty = 'last_difficulty';
  static const _kHighScorePrefix = 'hs_';
  static const _kTutorialSeen = 'tutorial_seen';

  bool get soundEnabled => _prefs.getBool(_kSound) ?? true;
  bool get vibrationEnabled => _prefs.getBool(_kVibration) ?? true;

  /// False until the player has closed the How to Play screen once.
  bool get tutorialSeen => _prefs.getBool(_kTutorialSeen) ?? false;

  Future<void> markTutorialSeen() => _prefs.setBool(_kTutorialSeen, true);

  ThemeMode get themeMode {
    final name = _prefs.getString(_kTheme);
    return ThemeMode.values.firstWhere(
      (m) => m.name == name,
      orElse: () => ThemeMode.system,
    );
  }

  GameMode get lastMode {
    final name = _prefs.getString(_kLastMode);
    return GameMode.values.firstWhere(
      (m) => m.name == name,
      orElse: () => GameMode.quick,
    );
  }

  Difficulty get lastDifficulty {
    final name = _prefs.getString(_kLastDifficulty);
    return Difficulty.values.firstWhere(
      (d) => d.name == name,
      orElse: () => Difficulty.easy,
    );
  }

  Future<void> setSoundEnabled(bool value) async {
    await _prefs.setBool(_kSound, value);
    notifyListeners();
  }

  Future<void> setVibrationEnabled(bool value) async {
    await _prefs.setBool(_kVibration, value);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_kTheme, mode.name);
    notifyListeners();
  }

  Future<void> setLastSelection(GameMode mode, Difficulty difficulty) async {
    await _prefs.setString(_kLastMode, mode.name);
    await _prefs.setString(_kLastDifficulty, difficulty.name);
  }

  String _hsKey(GameMode mode, Difficulty difficulty) =>
      '$_kHighScorePrefix${mode.name}_${difficulty.name}';

  int highScore(GameMode mode, Difficulty difficulty) =>
      _prefs.getInt(_hsKey(mode, difficulty)) ?? 0;

  /// Saves [score] if it beats the stored best. Returns true for a new record.
  Future<bool> submitScore(
    GameMode mode,
    Difficulty difficulty,
    int score,
  ) async {
    if (!mode.isTimed || score <= highScore(mode, difficulty)) return false;
    await _prefs.setInt(_hsKey(mode, difficulty), score);
    notifyListeners();
    return true;
  }

  Future<void> resetHighScores() async {
    final keys = _prefs
        .getKeys()
        .where((k) => k.startsWith(_kHighScorePrefix))
        .toList();
    for (final k in keys) {
      await _prefs.remove(k);
    }
    notifyListeners();
  }
}
