import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/engine.dart';

/// Cihazda kalıcı olarak saklanan her şey: rekor, en büyük blok, ayarlar ve
/// yarım kalan oyun. İnternet gerekmez; veriler SharedPreferences'tadır.
class StorageService extends ChangeNotifier {
  static const _kBest = 'best_score';
  static const _kHighest = 'highest_tile';
  static const _kSound = 'sound_on';
  static const _kVibration = 'vibration_on';
  static const _kGame = 'saved_game';
  static const _kGamesPlayed = 'games_played';

  final SharedPreferences _prefs;

  StorageService._(this._prefs);

  static Future<StorageService> load() async =>
      StorageService._(await SharedPreferences.getInstance());

  // ------------------------------------------------------------ İstatistik

  int get bestScore => _prefs.getInt(_kBest) ?? 0;
  int get highestTile => _prefs.getInt(_kHighest) ?? 0;
  int get gamesPlayed => _prefs.getInt(_kGamesPlayed) ?? 0;

  /// Skoru ve en büyük bloğu kaydeder. Yeni rekor kırıldıysa `true` döner.
  bool recordProgress({required int score, required int highestTile}) {
    var changed = false;
    var newBest = false;
    if (score > bestScore) {
      _prefs.setInt(_kBest, score);
      changed = newBest = true;
    }
    if (highestTile > this.highestTile) {
      _prefs.setInt(_kHighest, highestTile);
      changed = true;
    }
    if (changed) notifyListeners();
    return newBest;
  }

  void recordGameFinished() {
    _prefs.setInt(_kGamesPlayed, gamesPlayed + 1);
  }

  // ------------------------------------------------------------ Ayarlar

  bool get soundOn => _prefs.getBool(_kSound) ?? true;
  bool get vibrationOn => _prefs.getBool(_kVibration) ?? true;

  set soundOn(bool v) {
    _prefs.setBool(_kSound, v);
    notifyListeners();
  }

  set vibrationOn(bool v) {
    _prefs.setBool(_kVibration, v);
    notifyListeners();
  }

  // ------------------------------------------------------------ Dil

  static const _kLanguage = 'language';

  /// Oyuncunun seçtiği dil kodu (`'tr'`, `'en'`); `null` = telefonun dili.
  String? get languageCode => _prefs.getString(_kLanguage);

  set languageCode(String? code) {
    if (code == null) {
      _prefs.remove(_kLanguage);
    } else {
      _prefs.setString(_kLanguage, code);
    }
    notifyListeners();
  }

  // ------------------------------------------------------------ Eğitim

  static const _kTutorial = 'tutorial_seen';

  bool get tutorialSeen => _prefs.getBool(_kTutorial) ?? false;

  set tutorialSeen(bool v) {
    _prefs.setBool(_kTutorial, v);
    notifyListeners();
  }

  // ------------------------------------------------------------ Kayıtlı oyun

  bool get hasSavedGame => _prefs.containsKey(_kGame);

  /// Bitmemiş oyunu kaydeder; bitmiş oyun kaydı siler.
  Future<void> saveGame(GameEngine engine) async {
    if (engine.isOver) {
      await clearGame();
      return;
    }
    final had = hasSavedGame;
    await _prefs.setString(_kGame, jsonEncode(engine.toJson()));
    if (!had) notifyListeners();
  }

  /// Kayıtlı oyunu yükler. Kayıt yoksa ya da bozuksa `null` döner.
  GameEngine? loadGame() {
    final raw = _prefs.getString(_kGame);
    if (raw == null) return null;
    try {
      final engine =
          GameEngine.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      return engine.isOver ? null : engine;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearGame() async {
    if (!hasSavedGame) return;
    await _prefs.remove(_kGame);
    notifyListeners();
  }
}
