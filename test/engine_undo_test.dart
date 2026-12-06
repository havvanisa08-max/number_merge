import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:number_merge/game/engine.dart';
import 'package:number_merge/game/models.dart';

List<int> empty() => List<int>.filled(25, 0);

/// Tek boş kare (0,0) bırakan, hiçbir 2 ile eşleşmeyen dolu tahta.
List<int> almostFull() => [
      0, 8, 16, 32, 64, //
      16, 32, 64, 128, 256,
      32, 64, 128, 256, 512,
      64, 128, 256, 512, 1024,
      128, 256, 512, 1024, 2048,
    ];

void main() {
  group('Geri al', () {
    test('son hamleyi tahta, puan, kuyruk ve cep dahil geri yükler', () {
      final v = empty()..[1] = 2;
      final e = GameEngine.fromValues(
          values: v, current: 2, next: 4, held: 8, seed: 1);
      final before = jsonEncode(e.values);
      e.useHold(); // current<->held
      e.place(const Pos(0, 0));
      expect(e.score, greaterThanOrEqualTo(0));
      expect(e.moves, 1);

      expect(e.canUndo, isTrue);
      expect(e.undo(), isTrue);
      expect(jsonEncode(e.values), before);
      expect(e.score, 0);
      expect(e.moves, 0);
      expect(e.current, 8);
      expect(e.next, 4);
      expect(e.held, 2);
      expect(e.holdUsedThisTurn, isTrue);
    });

    test('birleşmeli hamlenin puanı da geri alınır', () {
      final v = empty()..[1] = 2;
      final e = GameEngine.fromValues(values: v, current: 2, next: 2, seed: 1);
      e.place(const Pos(0, 0));
      expect(e.score, 4);
      e.undo();
      expect(e.score, 0);
      expect(e.tileAt(const Pos(0, 1))!.value, 2);
      expect(e.isEmpty(const Pos(0, 0)), isTrue);
    });

    test('hak sayısı azalır, sıfırın altına inmez', () {
      final e = GameEngine(seed: 3);
      expect(e.undosLeft, GameEngine.startingUndos);
      for (var i = 0; i < 3; i++) {
        e.place(e.allPositions.firstWhere(e.isEmpty));
      }
      expect(e.undo(), isTrue);
      expect(e.undo(), isTrue);
      expect(e.undosLeft, 0);
      expect(e.canUndo, isFalse);
      expect(e.undo(), isFalse);
      expect(e.undosLeft, 0);

      e.addUndo(1);
      expect(e.undosLeft, 1);
      expect(e.undo(), isTrue);
      expect(e.moves, 0);
    });

    test('en fazla 3 hamle geriye gidilir', () {
      final e = GameEngine(seed: 5)..addUndo(10);
      for (var i = 0; i < 5; i++) {
        e.place(e.allPositions.firstWhere(e.isEmpty));
      }
      expect(e.undoDepth, GameEngine.maxHistory);
      var n = 0;
      while (e.undo()) {
        n++;
      }
      expect(n, 3);
      expect(e.moves, 2);
    });

    test('oyun bittikten sonra geri al oyunu yeniden açar', () {
      final e = GameEngine.fromValues(
          values: almostFull(), current: 2, next: 2, seed: 1);
      final r = e.place(const Pos(0, 0))!;
      expect(r.gameOver, isTrue);
      expect(e.isOver, isTrue);

      expect(e.undo(), isTrue);
      expect(e.isOver, isFalse);
      expect(e.isEmpty(const Pos(0, 0)), isTrue);
    });

    test('yeni oyun hakları ve geçmişi sıfırlar', () {
      final e = GameEngine(seed: 2);
      e.place(e.allPositions.firstWhere(e.isEmpty));
      e.undo();
      e.newGame();
      expect(e.undosLeft, GameEngine.startingUndos);
      expect(e.canUndo, isFalse);
      expect(e.rescueUsed, isFalse);
    });
  });

  group('Kurtarma (3 kare aç)', () {
    test('en küçük blokları kaldırır ve oyunu açar, puan vermez', () {
      final e = GameEngine.fromValues(
          values: almostFull(), current: 2, next: 2, seed: 1);
      e.place(const Pos(0, 0));
      expect(e.isOver, isTrue);
      final score = e.score;

      final cleared = e.clearSmallest(3)!;
      // En küçükler: 2 (0,0), 8 (0,1), 16 (0,2) — eşitlikte konum sırası.
      expect(cleared.positions, const [Pos(0, 0), Pos(0, 1), Pos(0, 2)]);
      expect(e.emptyCount, 3);
      expect(e.isOver, isFalse);
      expect(e.score, score);
      expect(e.rescueUsed, isTrue);
    });

    test('eşit değerlerde satır-sütun sırası kullanılır', () {
      final v = empty()
        ..[24] = 4
        ..[3] = 4
        ..[12] = 4
        ..[7] = 8;
      final e = GameEngine.fromValues(values: v, current: 2, next: 2);
      final cleared = e.clearSmallest(2)!;
      expect(cleared.positions, const [Pos(0, 3), Pos(2, 2)]);
      expect(e.tileAt(const Pos(4, 4))!.value, 4);
    });

    test('oyun başına yalnızca bir kez kullanılabilir', () {
      final e = GameEngine(seed: 4);
      expect(e.clearSmallest(3), isNotNull);
      expect(e.clearSmallest(3), isNull);
      e.newGame();
      expect(e.clearSmallest(3), isNotNull);
    });
  });

  group('Kayıt', () {
    test('yeni alanlar JSON ile korunur ve geri al çalışmaya devam eder', () {
      final e = GameEngine(seed: 9);
      e.place(e.allPositions.firstWhere(e.isEmpty));
      e.place(e.allPositions.firstWhere(e.isEmpty));
      e.undo();
      e.clearSmallest(1);
      e.place(e.allPositions.firstWhere(e.isEmpty));

      final json = jsonDecode(jsonEncode(e.toJson())) as Map<String, dynamic>;
      final r = GameEngine.fromJson(json);
      expect(r.undosLeft, e.undosLeft);
      expect(r.rescueUsed, isTrue);
      expect(r.undoDepth, e.undoDepth);
      expect(r.values, e.values);

      final expected = GameEngine.fromJson(json)..undo();
      expect(r.undo(), isTrue);
      expect(r.values, expected.values);
      expect(r.moves, e.moves - 1);
    });

    test('eski (v1) kayıt yeni alanlar olmadan yüklenir', () {
      final old = {
        'v': 1,
        'size': 5,
        'cells': [2, ...List.filled(24, 0)],
        'current': 4,
        'next': 8,
        'held': null,
        'holdUsed': false,
        'score': 50,
        'moves': 7,
      };
      final e = GameEngine.fromJson(old);
      expect(e.score, 50);
      expect(e.undosLeft, GameEngine.startingUndos);
      expect(e.rescueUsed, isFalse);
      expect(e.canUndo, isFalse);
    });
  });
}
