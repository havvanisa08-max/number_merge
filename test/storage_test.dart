import 'package:flutter_test/flutter_test.dart';
import 'package:number_merge/game/engine.dart';
import 'package:number_merge/game/models.dart';
import 'package:number_merge/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('varsayılanlar: rekor 0, ses ve titreşim açık, kayıt yok', () async {
    final s = await StorageService.load();
    expect(s.bestScore, 0);
    expect(s.highestTile, 0);
    expect(s.soundOn, isTrue);
    expect(s.vibrationOn, isTrue);
    expect(s.hasSavedGame, isFalse);
    expect(s.loadGame(), isNull);
  });

  test('rekor yalnızca artınca güncellenir ve kalıcıdır', () async {
    final s = await StorageService.load();
    expect(s.recordProgress(score: 120, highestTile: 32), isTrue);
    expect(s.recordProgress(score: 80, highestTile: 64), isFalse);
    expect(s.bestScore, 120);
    expect(s.highestTile, 64);

    final again = await StorageService.load();
    expect(again.bestScore, 120);
    expect(again.highestTile, 64);
  });

  test('ayarlar kaydedilir ve dinleyicilere bildirilir', () async {
    final s = await StorageService.load();
    var notified = 0;
    s.addListener(() => notified++);
    s.soundOn = false;
    s.vibrationOn = false;
    expect(notified, 2);

    final again = await StorageService.load();
    expect(again.soundOn, isFalse);
    expect(again.vibrationOn, isFalse);
  });

  test('yarım oyun kaydedilip aynen geri yüklenir', () async {
    final s = await StorageService.load();
    final engine = GameEngine(seed: 42);
    final empty = engine.allPositions.firstWhere(engine.isEmpty);
    engine.place(empty);
    engine.useHold();
    await s.saveGame(engine);
    expect(s.hasSavedGame, isTrue);

    final restored = (await StorageService.load()).loadGame()!;
    expect(restored.values, engine.values);
    expect(restored.score, engine.score);
    expect(restored.current, engine.current);
    expect(restored.next, engine.next);
    expect(restored.held, engine.held);
    expect(restored.holdUsedThisTurn, isTrue);
    expect(restored.moves, engine.moves);
  });

  test('biten oyun kaydedilmez, eski kayıt silinir', () async {
    final s = await StorageService.load();
    await s.saveGame(GameEngine(seed: 1));
    expect(s.hasSavedGame, isTrue);

    final values = List<int>.generate(25, (i) => 1 << (1 + i % 12));
    values[0] = 0;
    values[1] = 8;
    values[5] = 16;
    final over = GameEngine.fromValues(values: values, current: 2, next: 2);
    over.place(const Pos(0, 0));
    expect(over.isOver, isTrue);
    await s.saveGame(over);
    expect(s.hasSavedGame, isFalse);
  });

  test('bozuk kayıt güvenle yok sayılır', () async {
    SharedPreferences.setMockInitialValues({'saved_game': '{bozuk'});
    final s = await StorageService.load();
    expect(s.loadGame(), isNull);
  });
}
