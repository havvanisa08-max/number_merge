/// Oyun motorunun temel veri tipleri.
///
/// Bu dosya Flutter'a bağımlı değildir; saf Dart'tır.
library;

/// Tahtadaki bir hücrenin konumu (satır, sütun).
class Pos {
  final int row;
  final int col;
  const Pos(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      other is Pos && other.row == row && other.col == col;

  @override
  int get hashCode => row * 1000 + col;

  @override
  String toString() => '($row,$col)';
}

/// Tahtadaki bir sayı bloğu. [id] animasyonlarda bloğu takip etmek için
/// kullanılır; aynı blok ekranda hareket ederken id'si değişmez.
class Tile {
  final int id;
  final int value;
  const Tile(this.id, this.value);

  @override
  String toString() => 'Tile#$id($value)';
}

/// Motorun arayüze bildirdiği olaylar. Arayüz bunları sırayla oynatarak
/// animasyon üretir; oyun mantığı arayüzden tamamen ayrıdır.
sealed class GameEvent {
  const GameEvent();
}

/// Oyuncu bir bloğu boş hücreye yerleştirdi.
class TilePlaced extends GameEvent {
  final Pos pos;
  final Tile tile;
  const TilePlaced(this.pos, this.tile);
}

/// Bir zincir adımı: [consumed] bloklar [target] hücresine kayıp yok oldu,
/// hedefteki blok [result] değerine yükseldi.
class TilesMerged extends GameEvent {
  final Pos target;

  /// Hedefe kayan (ve silinen) bloklar ile başladıkları hücreler.
  final List<(Tile, Pos)> consumed;

  /// Hedefteki eski blok.
  final Tile before;

  /// Birleşmeden sonra hedefte oluşan yeni blok.
  final Tile result;

  /// Zincirin kaçıncı adımı (1'den başlar).
  final int chainStep;

  /// Bu adımda kazanılan puan.
  final int points;

  const TilesMerged({
    required this.target,
    required this.consumed,
    required this.before,
    required this.result,
    required this.chainStep,
    required this.points,
  });

  /// Birleşen toplam blok sayısı (hedef dahil).
  int get groupSize => consumed.length + 1;
}

/// Kurtarma: en küçük bloklar tahtadan kaldırıldı ("3 kare aç").
class TilesCleared extends GameEvent {
  final List<(Tile, Pos)> cleared;
  const TilesCleared(this.cleared);

  List<Pos> get positions => [for (final (_, p) in cleared) p];
}

/// Tahtada boş yer kalmadı.
class GameOver extends GameEvent {
  final int finalScore;
  const GameOver(this.finalScore);
}

/// Bir hamlenin sonucu.
class MoveResult {
  final List<GameEvent> events;
  final int pointsGained;
  final int longestChain;
  final bool gameOver;
  const MoveResult({
    required this.events,
    required this.pointsGained,
    required this.longestChain,
    required this.gameOver,
  });
}
