import 'package:flutter/services.dart';

import 'storage_service.dart';

/// Titreşim geri bildirimi. Ayarlardan kapatılmışsa hiçbir şey yapmaz.
class HapticsService {
  final StorageService _storage;

  HapticsService(this._storage);

  bool get _on => _storage.vibrationOn;

  void place() {
    if (_on) HapticFeedback.lightImpact();
  }

  void merge(int chainStep) {
    if (!_on) return;
    chainStep >= 3
        ? HapticFeedback.heavyImpact()
        : HapticFeedback.mediumImpact();
  }

  void select() {
    if (_on) HapticFeedback.selectionClick();
  }

  void gameOver() {
    if (_on) HapticFeedback.heavyImpact();
  }
}
