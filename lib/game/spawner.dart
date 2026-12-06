import 'dart:math';

/// Oyuncuya verilecek sıradaki sayıyı seçer.
///
/// Gelen sayıların aralığı, tahtadaki en büyük sayıyla birlikte yavaşça
/// büyür. Küçük sayılar daha sık gelir.
class TileSpawner {
  final Random _random;

  TileSpawner([Random? random]) : _random = random ?? Random();

  /// Gelebilecek en büyük üs (2^üs). 8 ile 64 arasında tutulur.
  static int maxExponentFor(int highestTile) {
    final highestExp = highestTile <= 1 ? 1 : _log2(highestTile);
    return (highestExp - 3).clamp(3, 6);
  }

  /// Gelebilecek en küçük üs. Oyun ilerledikçe 2'ler gelmez olur.
  static int minExponentFor(int highestTile) =>
      max(1, maxExponentFor(highestTile) - 4);

  /// [highestTile] tahtadaki en büyük değere göre yeni bir sayı üretir.
  int next(int highestTile) {
    final minExp = minExponentFor(highestTile);
    final maxExp = maxExponentFor(highestTile);
    // Ağırlıklar: en küçük üs en ağır. Örn. 1..3 için 4,2,1.
    final weights = <int>[
      for (var e = minExp; e <= maxExp; e++) 1 << (maxExp - e),
    ];
    final total = weights.fold<int>(0, (a, b) => a + b);
    var roll = _random.nextInt(total);
    for (var i = 0; i < weights.length; i++) {
      if (roll < weights[i]) return 1 << (minExp + i);
      roll -= weights[i];
    }
    return 1 << maxExp; // Buraya ulaşılmaz.
  }

  int nextInt(int max) => _random.nextInt(max);

  static int _log2(int v) {
    var e = 0;
    while ((1 << (e + 1)) <= v) {
      e++;
    }
    return e;
  }
}
