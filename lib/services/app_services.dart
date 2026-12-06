import 'package:flutter/widgets.dart';

import 'audio_service.dart';
import 'haptics_service.dart';
import 'storage_service.dart';

/// Uygulama genelindeki servisler. Widget ağacına [AppScope] ile verilir.
class AppServices {
  final StorageService storage;
  final HapticsService haptics;
  final AudioService audio;

  AppServices({
    required this.storage,
    required this.haptics,
    required this.audio,
  });

  static Future<AppServices> create() async {
    final storage = await StorageService.load();
    final audio = AudioService(storage);
    await audio.preload();
    return AppServices(
      storage: storage,
      haptics: HapticsService(storage),
      audio: audio,
    );
  }

  /// Testler için: sessiz ses servisi.
  static Future<AppServices> forTest() async {
    final storage = await StorageService.load();
    return AppServices(
      storage: storage,
      haptics: HapticsService(storage),
      audio: AudioService.silent(storage),
    );
  }
}

class AppScope extends InheritedWidget {
  final AppServices services;

  const AppScope({super.key, required this.services, required super.child});

  static AppServices of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.services;

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}
