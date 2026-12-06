import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../config/ad_config.dart';

/// Ödüllü reklam servisi. Oyun bu servis olmadan da (çevrimdışı, reklam
/// yüklenemezken) tamamen oynanabilir; reklam yalnızca isteğe bağlı ek
/// haklar için kullanılır ve asla kendiliğinden gösterilmez.
abstract class RewardService extends ChangeNotifier {
  Future<void> init();

  /// Gösterilmeye hazır bir reklam var mı?
  bool get isReady;

  /// Reklamı gösterir; oyuncu ödülü hak ettiyse `true` döner.
  Future<bool> showRewarded();
}

class AdMobRewardService extends RewardService {
  RewardedAd? _ad;
  bool _loading = false;
  bool _canRequestAds = false;
  int _failures = 0;
  Timer? _retry;

  @override
  bool get isReady => _ad != null;

  @override
  Future<void> init() async {
    try {
      await _gatherConsent();
      _canRequestAds = await ConsentInformation.instance.canRequestAds();
      if (!_canRequestAds) return;
      await MobileAds.instance.initialize();
      _load();
    } catch (e) {
      debugPrint('Reklam başlatılamadı: $e');
    }
  }

  /// Google UMP: gerekiyorsa (ör. AB/EEA) izin formunu gösterir.
  Future<void> _gatherConsent() {
    final done = Completer<void>();
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () {
        ConsentForm.loadAndShowConsentFormIfRequired((error) {
          if (error != null) debugPrint('İzin formu: ${error.message}');
          if (!done.isCompleted) done.complete();
        });
      },
      (error) {
        debugPrint('İzin bilgisi alınamadı: ${error.message}');
        if (!done.isCompleted) done.complete();
      },
    );
    return done.future.timeout(const Duration(seconds: 15), onTimeout: () {});
  }

  void _load() {
    if (!_canRequestAds || _loading || _ad != null) return;
    _loading = true;
    RewardedAd.load(
      adUnitId: AdConfig.androidRewardedUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _loading = false;
          _failures = 0;
          _ad = ad;
          notifyListeners();
        },
        onAdFailedToLoad: (error) {
          _loading = false;
          _ad = null;
          _failures++;
          debugPrint('Reklam yüklenemedi: ${error.message}');
          notifyListeners();
          // Çevrimdışıyken pili yormamak için giderek seyrekleşen deneme.
          final wait = Duration(seconds: (15 * _failures).clamp(15, 300));
          _retry?.cancel();
          _retry = Timer(wait, _load);
        },
      ),
    );
  }

  @override
  Future<bool> showRewarded() async {
    final ad = _ad;
    if (ad == null) {
      _load();
      return false;
    }
    _ad = null;
    notifyListeners();

    final result = Completer<bool>();
    var earned = false;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        if (!result.isCompleted) result.complete(earned);
        _load();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        if (!result.isCompleted) result.complete(false);
        _load();
      },
    );
    try {
      await ad.show(onUserEarnedReward: (_, __) => earned = true);
    } catch (e) {
      debugPrint('Reklam gösterilemedi: $e');
      if (!result.isCompleted) result.complete(false);
      _load();
    }
    return result.future;
  }

  @override
  void dispose() {
    _retry?.cancel();
    _ad?.dispose();
    super.dispose();
  }
}

/// Testler için: reklam göstermeden sonucu taklit eder.
class FakeRewardService extends RewardService {
  bool ready;
  bool rewardResult;
  int shows = 0;

  FakeRewardService({this.ready = true, this.rewardResult = true});

  @override
  Future<void> init() async {}

  @override
  bool get isReady => ready;

  @override
  Future<bool> showRewarded() async {
    if (!ready) return false;
    shows++;
    return rewardResult;
  }
}
