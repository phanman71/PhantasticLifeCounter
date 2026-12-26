import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/game.dart';

/// Keeps the game on the device, so that it survives a restart or reload.
class GameStore {
  GameStore(this._prefs);

  static const _key = 'game';

  final SharedPreferences _prefs;

  /// The saved game, or null if there is none that can be read.
  Game? load() {
    final saved = _prefs.getString(_key);
    if (saved == null) return null;
    try {
      return Game.fromJson(jsonDecode(saved) as Map<String, dynamic>);
    } catch (_) {
      // An unreadable save just means starting a fresh game.
      return null;
    }
  }

  void save(Game game) => _prefs.setString(_key, jsonEncode(game));
}
