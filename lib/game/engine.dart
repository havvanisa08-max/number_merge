import 'dart:collection';
import 'dart:math';

import 'models.dart';
import 'spawner.dart';

/// "Yerleştir ve zincirle" oyun motoru.
///
/// Kurallar:
/// * Oyuncu sıradaki bloğu boş bir hücreye yerleştirir.
/// * Yerleşen blok, yatay/dikey komşu olan aynı değerli bloklarla (bağlı grup)
///   birleşir; hepsi yerleştirilen hücrede toplanır ve değer ikiye katlanır.
/// * Yeni değer de komşularında eş bulursa zincir devam eder.
/// * Puan = oluşan değer × zincir adımı; 3+ blokluk gruplarda ek bonus.
/// * Cep: Oyuncu her hamlede bir kez sıradaki bloğu cepteki ile değiştirebilir.
/// * Çözümden sonra boş hücre kalmazsa oyun biter.
class GameEngine {
  final int size;
  final TileSpawner _spawner;

  List<Tile?> _cells = const [];
  int current = 0;
  int next = 0;
  int? held;
  bool holdUsedThisTurn = false;
  int score = 0;
  int moves = 0;
  bool isOver = false;
  int _nextId = 1;

  GameEngine._(this.size, this._spawner);

  static TileSpawner _makeSpawner(int? seed, TileSpawner? spawner) =>
      spawner ?? TileSpawner(seed == null ? null : Random(seed));

  /// Yeni bir oyunla başlayan motor.
  factory GameEngine({int size = 5, int? seed, TileSpawner? spawner}) =>
      GameEngine._(size, _makeSpawner(seed, spawner))..newGame();

  /// Testler ve kayıttan yükleme için belirli bir durumdan motor kurar.
  /// [values] satır satır `size*size` uzunluğunda; 0 boş hücredir.
  factory GameEngine.fromValues({
    required List<int> values,
    required int current,
    required int next,
    int size = 5,
    int? held,
    int score = 0,
    int moves = 0,
    bool holdUsedThisTurn = false,
    int? seed,
    TileSpawner? spawner,
  }) {
    if (values.length != size * size) {
      throw ArgumentError('values uzunluğu ${size * size} olmalı');
    }
    final e = GameEngine._(size, _makeSpawner(seed, spawner));
    e._cells = [for (final v in values) v == 0 ? null : e._newTile(v)];
    e.current = current;
    e.next = next;
    e.held = held;
    e.score = score;
    e.moves = moves;
    e.holdUsedThisTurn = holdUsedThisTurn;
    e.isOver = e.emptyCount == 0;
    return e;
  }

  // ---------------------------------------------------------------- Durum

  Tile? tileAt(Pos p) => _cells[_index(p)];

  /// Tahtadaki değerler (0 = boş), satır satır.
  List<int> get values => [for (final t in _cells) t?.value ?? 0];

  int get emptyCount => _cells.where((t) => t == null).length;

  int get highestTile =>
      _cells.fold<int>(0, (m, t) => t != null && t.value > m ? t.value : m);

  bool isEmpty(Pos p) => tileAt(p) == null;

  bool inBounds(Pos p) =>
      p.row >= 0 && p.row < size && p.col >= 0 && p.col < size;

  Iterable<Pos> get allPositions sync* {
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        yield Pos(r, c);
      }
    }
  }

  // ---------------------------------------------------------------- Oyun

  /// Tahtayı temizler ve birbirine değmeyen 3 küçük blokla başlar.
  void newGame() {
    _cells = List<Tile?>.filled(size * size, null);
    score = 0;
    moves = 0;
    held = null;
    holdUsedThisTurn = false;
    isOver = false;

    var placed = 0;
    var guard = 0;
    while (placed < 3 && guard++ < 200) {
      final p = Pos(_spawner.nextInt(size), _spawner.nextInt(size));
      if (!isEmpty(p)) continue;
      final v = _spawner.nextInt(2) == 0 ? 2 : 4;
      if (_neighbors(p).any((n) => tileAt(n)?.value == v)) continue;
      _cells[_index(p)] = _newTile(v);
      placed++;
    }
    current = _spawner.next(highestTile);
    next = _spawner.next(highestTile);
  }

  /// Sıradaki bloğu [p] hücresine yerleştirir ve zinciri çözer.
  /// Hücre dolu ya da oyun bitmişse `null` döner (hamle geçersiz).
  MoveResult? place(Pos p) {
    if (isOver || !inBounds(p) || !isEmpty(p)) return null;

    final events = <GameEvent>[];
    final placedTile = _newTile(current);
    _cells[_index(p)] = placedTile;
    events.add(TilePlaced(p, placedTile));

    var gained = 0;
    var chain = 0;
    while (true) {
      final target = tileAt(p)!;
      final group = _connectedGroup(p);
      if (group.length < 2) break;

      chain++;
      final consumed = <(Tile, Pos)>[];
      for (final q in group) {
        if (q == p) continue;
        consumed.add((tileAt(q)!, q));
        _cells[_index(q)] = null;
      }
      final result = _newTile(target.value * 2);
      _cells[_index(p)] = result;

      final extra = group.length - 2; // 3+ grup bonusu
      final points = result.value * chain + extra * result.value;
      gained += points;
      events.add(TilesMerged(
        target: p,
        consumed: consumed,
        before: target,
        result: result,
        chainStep: chain,
        points: points,
      ));
    }

    score += gained;
    moves++;
    holdUsedThisTurn = false;
    current = next;
    next = _spawner.next(highestTile);

    if (emptyCount == 0) {
      isOver = true;
      events.add(GameOver(score));
    }

    return MoveResult(
      events: events,
      pointsGained: gained,
      longestChain: chain,
      gameOver: isOver,
    );
  }

  /// Cep: sıradaki bloğu cebe koyar (cep boşsa kuyruktan yenisi gelir)
  /// ya da cepteki ile yer değiştirir. Her hamlede bir kez kullanılabilir.
  bool useHold() {
    if (isOver || holdUsedThisTurn) return false;
    if (held == null) {
      held = current;
      current = next;
      next = _spawner.next(highestTile);
    } else {
      final tmp = held!;
      held = current;
      current = tmp;
    }
    holdUsedThisTurn = true;
    return true;
  }

  // ---------------------------------------------------------------- Kayıt

  Map<String, dynamic> toJson() => {
        'v': 1,
        'size': size,
        'cells': values,
        'current': current,
        'next': next,
        'held': held,
        'holdUsed': holdUsedThisTurn,
        'score': score,
        'moves': moves,
      };

  static GameEngine fromJson(Map<String, dynamic> json, {int? seed}) {
    return GameEngine.fromValues(
      size: json['size'] as int,
      values: (json['cells'] as List).cast<int>(),
      current: json['current'] as int,
      next: json['next'] as int,
      held: json['held'] as int?,
      holdUsedThisTurn: json['holdUsed'] as bool? ?? false,
      score: json['score'] as int,
      moves: json['moves'] as int? ?? 0,
      seed: seed,
    );
  }

  // ---------------------------------------------------------------- Yardımcı

  int _index(Pos p) => p.row * size + p.col;

  Tile _newTile(int value) => Tile(_nextId++, value);

  Iterable<Pos> _neighbors(Pos p) sync* {
    for (final d in const [(-1, 0), (1, 0), (0, -1), (0, 1)]) {
      final n = Pos(p.row + d.$1, p.col + d.$2);
      if (inBounds(n)) yield n;
    }
  }

  /// [start] ile aynı değerdeki bağlı bloklar (BFS / taşma doldurma).
  List<Pos> _connectedGroup(Pos start) {
    final value = tileAt(start)?.value;
    if (value == null) return const [];
    final seen = <Pos>{start};
    final queue = Queue<Pos>()..add(start);
    final group = <Pos>[];
    while (queue.isNotEmpty) {
      final p = queue.removeFirst();
      group.add(p);
      for (final n in _neighbors(p)) {
        if (!seen.contains(n) && tileAt(n)?.value == value) {
          seen.add(n);
          queue.add(n);
        }
      }
    }
    return group;
  }
}
