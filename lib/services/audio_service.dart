import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'storage_service.dart';

/// Oyunun kısa ses efektleri. Sesler `assets/sounds/` altındadır ve
/// `tool/gen_sounds.dart` ile bu proje için üretilmiştir.
enum Sfx {
  place('place.wav'),
  merge1('merge1.wav'),
  merge2('merge2.wav'),
  merge3('merge3.wav'),
  merge4('merge4.wav'),
  merge5('merge5.wav'),
  hold('hold.wav'),
  tap('tap.wav'),
  gameOver('gameover.wav'),
  undo('undo.wav'),
  rescue('rescue.wav'),
  record('record.wav');

  final String file;
  const Sfx(this.file);

  /// Zincirin adımına göre yükselen birleşme sesi.
  static Sfx merge(int chainStep) => switch (chainStep) {
        <= 1 => merge1,
        2 => merge2,
        3 => merge3,
        4 => merge4,
        _ => merge5,
      };
}

class AudioService {
  final StorageService _storage;
  final bool _enabled;
  final Map<Sfx, List<AudioPlayer>> _players = {};
  final Map<Sfx, int> _cursor = {};

  /// Her ses için aynı anda çalabilecek kopya sayısı.
  static const _voices = 3;

  AudioService(this._storage) : _enabled = true;

  /// Testlerde kullanılır: hiçbir zaman ses çalmaz.
  AudioService.silent(this._storage) : _enabled = false;

  /// Oyunculara gecikmesiz çalmak için sesleri önceden yükler.
  Future<void> preload() async {
    if (!_enabled) return;
    try {
      await AudioPlayer.global.setAudioContext(AudioContextConfig(
        focus: AudioContextConfigFocus.mixWithOthers,
      ).build());
      for (final sfx in Sfx.values) {
        final list = <AudioPlayer>[];
        for (var i = 0; i < _voices; i++) {
          final p = AudioPlayer()
            ..setPlayerMode(PlayerMode.lowLatency)
            ..setReleaseMode(ReleaseMode.stop);
          await p.setSource(AssetSource('sounds/${sfx.file}'));
          list.add(p);
        }
        _players[sfx] = list;
      }
    } catch (e) {
      debugPrint('Ses yüklenemedi: $e');
    }
  }

  void play(Sfx sfx, {double volume = 0.8}) {
    if (!_enabled || !_storage.soundOn) return;
    final list = _players[sfx];
    if (list == null || list.isEmpty) return;
    final i = (_cursor[sfx] ?? 0) % list.length;
    _cursor[sfx] = i + 1;
    final player = list[i];
    () async {
      try {
        await player.stop();
        await player.setVolume(volume);
        await player.resume();
      } catch (e) {
        debugPrint('Ses çalınamadı: $e');
      }
    }();
  }
}
