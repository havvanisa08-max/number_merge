# Number Merge

"Yerleştir ve zincirle" tarzında, Android için geliştirilen 2D sayı birleştirme oyunu (Flutter).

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

## Proje yapısı
```
lib/
  game/        Saf oyun motoru (Flutter'a bağımlı değil)
    models.dart   Pos, Tile, olaylar (TilePlaced, TilesMerged, GameOver)
    engine.dart   Yerleştirme, BFS ile grup bulma, zincir çözümü, cep, kayıt
    spawner.dart  Sıradaki sayının ağırlıklı seçimi
  ui/          (Aşama 2+) ekranlar, widget'lar, tema
  services/    (Aşama 4) kayıt, ses, titreşim
  main.dart    Uygulama girişi
test/
  engine_test.dart
```

## Çalıştırma
Flutter SDK kurulu olmalı.
```
flutter create . --org com.numbermerge --platforms=android   # yalnızca ilk sefer, android/ klasörünü üretir
flutter pub get
flutter test
flutter run
```
