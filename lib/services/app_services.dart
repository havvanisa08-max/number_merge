import 'package:flutter/widgets.dart';

import 'ads_service.dart';
import 'audio_service.dart';
import 'haptics_service.dart';
import 'storage_service.dart';

/// Uygulama genelindeki servisler. Widget ağacına [AppScope] ile verilir.
class AppServices {
  final StorageService storage;
  final HapticsService haptics;
  final AudioService audio;
  final RewardService rewards;

  AppServices({
    required this.storage,
    required this.haptics,
    required this.audio,
    required this.rewards,
  });

  static Future<AppServices> create() async {
    final storage = await StorageService.load();
    final audio = AudioService(storage);
    await audio.preload();
    final rewards = AdMobRewardService();
    // Reklamlar arka planda hazırlanır; oyunun açılmasını bekletmez.
    rewards.init();
    return AppServices(
      storage: storage,
      haptics: HapticsService(storage),
      audio: audio,
      rewards: rewards,
    );
  }

  /// Testler için: sessiz ses ve sahte reklam servisi.
  static Future<AppServices> forTest({RewardService? rewards}) async {
    final storage = await StorageService.load();
    return AppServices(
      storage: storage,
      haptics: HapticsService(storage),
      audio: AudioService.silent(storage),
      rewards: rewards ?? FakeRewardService(),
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
