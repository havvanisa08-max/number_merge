import 'package:flutter_test/flutter_test.dart';
import 'package:number_merge/game/engine.dart';
import 'package:number_merge/game/models.dart';
import 'package:number_merge/game/spawner.dart';

/// 5x5 tahtayı okunabilir biçimde kurmak için yardımcı.
List<int> board(List<List<int>> rows) => [for (final r in rows) ...r];

List<int> empty() => List<int>.filled(25, 0);

void main() {
  group('Birleşme', () {
    test('2 yanına 2 koyulunca yerleştirilen hücrede 4 olur', () {
      final v = empty()..[1] = 2; // (0,1)
      final e = GameEngine.fromValues(values: v, current: 2, next: 2, seed: 1);
      final r = e.place(const Pos(0, 0))!;

      expect(e.tileAt(const Pos(0, 0))!.value, 4);
      expect(e.tileAt(const Pos(0, 1)), isNull);
      expect(r.pointsGained, 4);
      expect(e.score, 4);
      expect(r.longestChain, 1);
      expect(r.events.whereType<TilesMerged>().single.consumed.single.$2,
          const Pos(0, 1));
    });

    test('farklı sayılar birleşmez', () {
      final v = empty()..[1] = 4;
      final e = GameEngine.fromValues(values: v, current: 2, next: 2, seed: 1);
      final r = e.place(const Pos(0, 0))!;
      expect(e.tileAt(const Pos(0, 0))!.value, 2);
      expect(e.tileAt(const Pos(0, 1))!.value, 4);
      expect(r.pointsGained, 0);
    });

    test('çapraz komşu birleşmez', () {
      final v = empty()..[6] = 2; // (1,1)
      final e = GameEngine.fromValues(values: v, current: 2, next: 2, seed: 1);
      e.place(const Pos(0, 0));
      expect(e.tileAt(const Pos(1, 1))!.value, 2);
      expect(e.tileAt(const Pos(0, 0))!.value, 2);
    });

    test('zincirleme: 2 -> 4 -> 8, puan 4x1 + 8x2', () {
      final v = board([
        [0, 4, 0, 0, 0],
        [2, 0, 0, 0, 0],
        [0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0],
      ]);
      final e = GameEngine.fromValues(values: v, current: 2, next: 2, seed: 1);
      final r = e.place(const Pos(0, 0))!;
      expect(e.tileAt(const Pos(0, 0))!.value, 8);
      expect(e.emptyCount, 24);
      expect(r.longestChain, 2);
      expect(r.pointsGained, 4 * 1 + 8 * 2);
      final merges = r.events.whereType<TilesMerged>().toList();
      expect(merges.map((m) => m.result.value), [4, 8]);
      expect(merges.map((m) => m.chainStep), [1, 2]);
    });

    test('3 blokluk grup tek adımda ikiye katlanır ve bonus verir', () {
      final v = board([
        [0, 2, 0, 0, 0],
        [2, 0, 0, 0, 0],
        [0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0],
      ]);
      final e = GameEngine.fromValues(values: v, current: 2, next: 2, seed: 1);
      final r = e.place(const Pos(0, 0))!;
      expect(e.tileAt(const Pos(0, 0))!.value, 4);
      expect(e.emptyCount, 24);
      // 4 x zincir 1 + 1 ekstra blok x 4
      expect(r.pointsGained, 8);
      expect(r.events.whereType<TilesMerged>().single.groupSize, 3);
    });

    test('bağlı grup dolaylı komşuları da kapsar', () {
      final v = board([
        [0, 2, 2, 0, 0],
        [0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0],
      ]);
      final e = GameEngine.fromValues(values: v, current: 2, next: 2, seed: 1);
      e.place(const Pos(0, 0));
      expect(e.values.where((x) => x != 0).toList(), [4]);
    });
  });

  group('Hamle kuralları', () {
    test('dolu hücreye yerleştirme geçersiz', () {
      final v = empty()..[0] = 8;
      final e = GameEngine.fromValues(values: v, current: 2, next: 4, seed: 1);
      expect(e.place(const Pos(0, 0)), isNull);
      expect(e.current, 2);
      expect(e.moves, 0);
    });

    test('tahta dışı geçersiz', () {
      final e = GameEngine.fromValues(values: empty(), current: 2, next: 4);
      expect(e.place(const Pos(5, 0)), isNull);
    });

    test('hamleden sonra sıradaki blok kuyruktan gelir', () {
      final e = GameEngine.fromValues(values: empty(), current: 2, next: 8);
      e.place(const Pos(2, 2));
      expect(e.current, 8);
      expect(e.moves, 1);
    });

    test('son boş hücre birleşmeden dolarsa oyun biter', () {
      // Satranç deseni: hiçbir komşu eşit değil.
      final v = [
        for (var i = 0; i < 25; i++) ((i ~/ 5) + (i % 5)).isEven ? 16 : 32
      ];
      v[24] = 0; // (4,4) boş; komşuları 32
      final e = GameEngine.fromValues(values: v, current: 2, next: 2, seed: 1);
      final r = e.place(const Pos(4, 4))!;
      expect(r.gameOver, isTrue);
      expect(e.isOver, isTrue);
      expect(r.events.last, isA<GameOver>());
      expect(e.place(const Pos(0, 0)), isNull);
    });

    test('son hücre birleşmeyle boşalırsa oyun sürer', () {
      final v = [
        for (var i = 0; i < 25; i++) ((i ~/ 5) + (i % 5)).isEven ? 16 : 32
      ];
      v[24] = 0;
      final e = GameEngine.fromValues(values: v, current: 32, next: 2, seed: 1);
      final r = e.place(const Pos(4, 4))!;
      expect(r.gameOver, isFalse);
      expect(e.tileAt(const Pos(4, 4))!.value, 64);
      expect(e.emptyCount, 2);
    });
  });

  group('Cep', () {
    test('boş cebe koyunca kuyruk ilerler', () {
      final e = GameEngine.fromValues(values: empty(), current: 2, next: 8);
      expect(e.useHold(), isTrue);
      expect(e.held, 2);
      expect(e.current, 8);
    });

    test('hamle başına bir kez kullanılabilir', () {
      final e = GameEngine.fromValues(
          values: empty(), current: 2, next: 8, held: 16);
      expect(e.useHold(), isTrue);
      expect(e.current, 16);
      expect(e.held, 2);
      expect(e.useHold(), isFalse);
      e.place(const Pos(0, 0));
      expect(e.useHold(), isTrue);
    });
  });

  group('Yeni oyun ve üretici', () {
    test('yeni oyun 3 blokla ve eşleşmesiz başlar', () {
      for (var seed = 0; seed < 50; seed++) {
        final e = GameEngine(seed: seed);
        expect(e.emptyCount, 22);
        expect(e.score, 0);
        expect(e.isOver, isFalse);
      }
    });

    test('üretici aralığı ilerledikçe büyür', () {
      expect(TileSpawner.maxExponentFor(2), 3); // en fazla 8
      expect(TileSpawner.minExponentFor(2), 1); // en az 2
      expect(TileSpawner.maxExponentFor(512), 6); // en fazla 64
      expect(TileSpawner.minExponentFor(512), 2); // en az 4
      final s = TileSpawner();
      for (var i = 0; i < 500; i++) {
        expect([2, 4, 8], contains(s.next(16)));
      }
    });

    test('oyun bitene kadar rastgele oynanabilir', () {
      final e = GameEngine(seed: 42);
      var guard = 0;
      while (!e.isOver && guard++ < 10000) {
        final p = e.allPositions.firstWhere(e.isEmpty);
        expect(e.place(p), isNotNull);
      }
      // Her hamle geçerli olmalı; oyun ya biter ya da sınırda durur.
      expect(e.moves, greaterThan(0));
      expect(e.isOver || guard > 10000, isTrue);
    });
  });

  test('JSON kayıt/yükleme durumu korur', () {
    final e = GameEngine(seed: 7);
    e.place(e.allPositions.firstWhere(e.isEmpty));
    e.useHold();
    final copy = GameEngine.fromJson(e.toJson());
    expect(copy.values, e.values);
    expect(copy.current, e.current);
    expect(copy.next, e.next);
    expect(copy.held, e.held);
    expect(copy.score, e.score);
    expect(copy.holdUsedThisTurn, isTrue);
  });
}
