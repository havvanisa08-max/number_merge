/// Reklam kimlikleri.
///
/// ŞU AN YALNIZCA GOOGLE'IN RESMİ TEST KİMLİKLERİ KULLANILIYOR.
/// Kaynak: https://developers.google.com/admob/android/test-ads
///         https://developers.google.com/admob/flutter/quick-start
///
/// TODO(yayın): Play Store'a çıkmadan önce AdMob panelinde uygulamayı ve
/// "Ödüllü" reklam birimini oluşturup aşağıdaki iki kimliği gerçekleriyle
/// değiştir. Uygulama kimliği ayrıca
/// android/app/src/main/AndroidManifest.xml içindeki
/// com.google.android.gms.ads.APPLICATION_ID değerinde de güncellenmeli.
/// Gerçek kimlikleri herkese açık bir depoya koyma.
class AdConfig {
  AdConfig._();

  /// Google örnek AdMob uygulama kimliği (Android).
  static const androidAppId = 'ca-app-pub-3940256099942544~3347511713';

  /// Google test "Ödüllü reklam" birimi (Android).
  static const androidRewardedUnitId = 'ca-app-pub-3940256099942544/5224354917';
}
