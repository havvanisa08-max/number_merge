# Number Merge

"Yerleştir ve zincirle" tarzında, Android için geliştirilen 2D sayı birleştirme oyunu (Flutter).
İnternet olmadan tamamen oynanır; reklamlar yalnızca isteğe bağlı ek haklar içindir.

## Oyun kuralları
1. 5×5 tahta; oyun birkaç küçük blokla başlar.
2. Oyuncuya sıradaki blok verilir, bir sonraki de önizlemede görünür.
3. Oyuncu boş bir kareye dokunarak bloğu yerleştirir.
4. Blok, yatay/dikey komşu olan aynı sayılarla birleşir; hepsi yerleştirilen karede toplanır ve değer ikiye katlanır (2+2=4, 4+4=8…).
5. Yeni sayı komşularında eşini bulursa zincir devam eder; her zincir adımı puan çarpanını artırır.
6. **Cep:** Sıradaki blok, her hamlede bir kez cepteki blokla değiştirilebilir.
7. Gelen sayıların aralığı, ulaşılan en büyük sayıya göre büyür (2–8 ile başlar, en fazla 4–64).
8. Hamle sonrası boş kare kalmazsa oyun biter.
9. Puan: oluşan sayı × zincir adımı + 3 ve daha fazla blokluk gruplar için bonus.
10. **Geri al:** Son 3 hamleye kadar geri alınabilir (tahta, puan, sıra ve cep dahil). Her oyun 2 hakla başlar; hak bitince oyuncu isterse ödüllü reklam izleyip +1 hak alır. Oyun bittikten sonra da kullanılabilir.
11. **3 kare aç (kurtarma):** Oyun bittiğinde, oyun başına bir kez, ödüllü reklam izlenerek tahtadaki en küçük 3 blok kaldırılır ve oyun devam eder. Puan vermez.

## Reklamlar (AdMob)
- Yalnızca **ödüllü** reklam kullanılır; reklam asla kendiliğinden açılmaz, oyuncu bir butona basarak ister.
- Şu an **Google'ın resmi test kimlikleri** kullanılıyor (`lib/config/ad_config.dart` ve `android/app/src/main/AndroidManifest.xml`). Yayından önce AdMob panelinde oluşturulan gerçek kimliklerle değiştirilmeli; gerçek kimlikler herkese açık bir depoya konmamalı.
- Reklam göstermeden önce Google UMP izin akışı çalışır (gerekli bölgelerde izin formu).
- Çevrimdışıyken ya da reklam yüklenemezken reklamlı butonlar pasif görünür ("Reklam şu an yüklenemedi"); oyun etkilenmez.

## Dil desteği
- Arayüz **Türkçe** ve **İngilizce** (Flutter gen-l10n). Metinler `lib/l10n/app_tr.arb` ve
  `lib/l10n/app_en.arb` içinde; `flutter gen-l10n` (ya da `flutter pub get`) Dart
  dosyalarını yeniden üretir.
- Varsayılan: telefonun dili Türkçe ise Türkçe, diğer tüm dillerde İngilizce.
- Menüdeki **Dil** düğmesi: Otomatik / Türkçe / English; seçim kaydedilir.
- Yeni dil eklemek: `app_xx.arb` dosyası ekle, `lib/ui/locale.dart` içindeki `appLocales`
  listesine ve `android/app/src/main/res/xml/locales_config.xml` dosyasına ekle.

## Proje yapısı
```
lib/
  game/        Saf oyun motoru (Flutter'a bağımlı değil)
    models.dart   Pos, Tile, olaylar (TilePlaced, TilesMerged, TilesCleared, GameOver)
    engine.dart   Yerleştirme, zincir çözümü, cep, geri al, kurtarma, kayıt (JSON)
    spawner.dart  Sıradaki sayının ağırlıklı seçimi
  config/      Reklam kimlikleri (şimdilik test)
  services/    Kayıt (SharedPreferences), ses, titreşim, ödüllü reklam
  l10n/        Çeviri dosyaları (app_tr.arb, app_en.arb) ve üretilen Dart sınıfları
  ui/          Tema, dil seçimi (locale.dart), ekranlar (menü, oyun, nasıl oynanır), widget'lar
  main.dart    Uygulama girişi
assets/sounds/ Oyunun kendi ürettiği ses efektleri
assets/icon/, assets/splash/  İkon ve açılış ekranı kaynak görselleri
tool/gen_sounds.dart  Sesleri sıfırdan sentezleyen betik (dart run tool/gen_sounds.dart)
tool/gen_art.dart     İkon, açılış ve mağaza görsellerini çizen betik (flutter test tool/gen_art.dart)
test/          Motor, kayıt, menü, oyun ekranı, gezinme ve aşama 5 testleri
store/         Play Store: gizlilik politikası, mağaza metinleri, veri güvenliği, görseller
shots/         Emülatör ekran görüntüleri
```

## Çalıştırma
Flutter SDK kurulu olmalı.
```
flutter pub get
flutter test
flutter run
```

## Yayın (Google Play)
- Paket adı: `com.nisgame.numbermerge`; sürüm `pubspec.yaml` içindeki `version`
  satırından gelir (`1.0.0+2` = sürüm adı 1.0.0, sürüm kodu 2). Her yüklemede `+`
  sonrasını artır.
- Paket adı ve SDK sürümleri tek yerde: `android/app/build.gradle.kts` (hedef API 36,
  en düşük API 24). Paket adını değiştirirsen `MainActivity.kt` klasörünü de taşı.
- İmzalama: `android/key.properties` + `android/upload-keystore.jks` (git'e girmez,
  mutlaka yedekle; bkz. `android/BACKUP_README.txt`).
- Derleme: `flutter build appbundle --release` → `build/app/outputs/bundle/release/app-release.aab`
- İkon / açılış: `flutter test tool/gen_art.dart`, `dart run flutter_launcher_icons`,
  `dart run flutter_native_splash:create`
- Yayından önce: `lib/config/ad_config.dart` ve `AndroidManifest.xml` içindeki AdMob
  **test** kimliklerini kendi gerçek kimliklerinle değiştir.
