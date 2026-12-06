import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_merge/game/engine.dart';
import 'package:number_merge/game/models.dart';
import 'package:number_merge/main.dart';
import 'package:number_merge/services/ads_service.dart';
import 'package:number_merge/services/app_services.dart';
import 'package:number_merge/ui/screens/game_screen.dart';
import 'package:number_merge/ui/screens/menu_screen.dart';
import 'package:number_merge/ui/screens/tutorial_screen.dart';
import 'package:number_merge/ui/locale.dart';
import 'package:number_merge/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _advance(WidgetTester tester, [int steps = 15]) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<AppServices> _pumpGame(
  WidgetTester tester,
  GameEngine engine, {
  FakeRewardService? rewards,
}) async {
  _phone(tester);
  SharedPreferences.setMockInitialValues({'tutorial_seen': true});
  final services = await AppServices.forTest(rewards: rewards);
  await tester.pumpWidget(AppScope(
    services: services,
    child: MaterialApp(
      theme: buildAppTheme(),
      locale: const Locale('tr'),
      supportedLocales: appLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: GameScreen(engine: engine),
    ),
  ));
  await _advance(tester, 5);
  return services;
}

/// Tek boş kare (0,0) bırakan, 2 ile eşleşmeyen dolu tahta.
List<int> _almostFull() => [
      0, 8, 16, 32, 64, //
      16, 32, 64, 128, 256,
      32, 64, 128, 256, 512,
      64, 128, 256, 512, 1024,
      128, 256, 512, 1024, 2048,
    ];

void main() {
  group('Eğitim', () {
    testWidgets('ilk oyundan önce bir kez gösterilir, sonra gösterilmez',
        (tester) async {
      _phone(tester);
      SharedPreferences.setMockInitialValues({'language': 'tr'});
      final services = await AppServices.forTest();
      await tester.pumpWidget(NumberMergeApp(services: services));
      await _advance(tester);

      await tester.tap(find.byKey(const ValueKey('play-button')));
      await _advance(tester, 5);
      expect(find.byType(TutorialScreen), findsOneWidget);
      expect(find.text('Boş kareye dokun'), findsOneWidget);

      // İleri, İleri, Başla.
      await tester.tap(find.byKey(const ValueKey('tutorial-next')));
      await _advance(tester, 5);
      expect(find.text('Eşleri birleştir'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tutorial-next')));
      await _advance(tester, 5);
      expect(find.text('Başla'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tutorial-next')));
      await _advance(tester, 10);

      expect(find.byType(TutorialScreen), findsNothing);
      expect(find.byType(GameScreen), findsOneWidget);
      expect(services.storage.tutorialSeen, isTrue);

      await tester.tap(find.byKey(const ValueKey('menu-button')));
      await _advance(tester);
      await tester.tap(find.byKey(const ValueKey('play-button')));
      await _advance(tester, 8);
      expect(find.byType(TutorialScreen), findsNothing);
      expect(find.byType(GameScreen), findsOneWidget);
    });

    testWidgets('Atla ile geçilir; menüdeki yardım düğmesi yeniden açar',
        (tester) async {
      _phone(tester);
      SharedPreferences.setMockInitialValues({'language': 'tr'});
      final services = await AppServices.forTest();
      await tester.pumpWidget(NumberMergeApp(services: services));
      await _advance(tester);

      await tester.tap(find.byKey(const ValueKey('help-button')));
      await _advance(tester, 5);
      expect(find.byType(TutorialScreen), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('tutorial-skip')));
      await _advance(tester, 5);
      expect(find.byType(TutorialScreen), findsNothing);
      expect(find.byType(MenuScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Geri al', () {
    testWidgets('hak varken hamleyi geri alır ve rozeti azaltır',
        (tester) async {
      final v = List<int>.filled(25, 0)..[1] = 2;
      final engine =
          GameEngine.fromValues(values: v, current: 2, next: 4, seed: 1);
      final rewards = FakeRewardService();
      await _pumpGame(tester, engine, rewards: rewards);

      await tester.tap(find.byKey(const ValueKey('slot-0-0')));
      await _advance(tester);
      expect(engine.score, 4);

      await tester.tap(find.byKey(const ValueKey('undo-button')));
      await _advance(tester, 6);
      expect(engine.score, 0);
      expect(engine.tileAt(const Pos(0, 1))!.value, 2);
      expect(engine.undosLeft, 1);
      expect(rewards.shows, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('hak bitince reklam teklif eder; izlenince geri alır',
        (tester) async {
      final engine = GameEngine(seed: 8);
      engine.undosLeft = 0;
      final rewards = FakeRewardService();
      await _pumpGame(tester, engine, rewards: rewards);

      final p = engine.allPositions.firstWhere(engine.isEmpty);
      await tester.tap(find.byKey(ValueKey('slot-${p.row}-${p.col}')));
      await _advance(tester);
      expect(engine.moves, 1);

      await tester.tap(find.byKey(const ValueKey('undo-button')));
      await _advance(tester, 4);
      expect(find.text('Geri al hakkın kalmadı'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('ad-offer-watch')));
      await _advance(tester, 6);
      expect(rewards.shows, 1);
      expect(engine.moves, 0);
      expect(engine.undosLeft, 0);
    });

    testWidgets('reklam yüklenemezse buton pasif, oyun etkilenmez',
        (tester) async {
      final engine = GameEngine(seed: 8)..undosLeft = 0;
      final rewards = FakeRewardService(ready: false);
      await _pumpGame(tester, engine, rewards: rewards);

      final p = engine.allPositions.firstWhere(engine.isEmpty);
      await tester.tap(find.byKey(ValueKey('slot-${p.row}-${p.col}')));
      await _advance(tester);
      await tester.tap(find.byKey(const ValueKey('undo-button')));
      await _advance(tester, 4);
      expect(find.text('Reklam şu an yüklenemedi'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('ad-offer-watch')),
          warnIfMissed: false);
      await _advance(tester, 3);
      expect(rewards.shows, 0);
      await tester.tap(find.byKey(const ValueKey('ad-offer-cancel')));
      await _advance(tester, 4);
      expect(engine.moves, 1);
    });
  });

  group('Oyun sonu', () {
    testWidgets('3 kare aç: reklamdan sonra en küçükler kalkar, oyun sürer',
        (tester) async {
      final engine = GameEngine.fromValues(
          values: _almostFull(), current: 2, next: 2, seed: 2);
      final rewards = FakeRewardService();
      await _pumpGame(tester, engine, rewards: rewards);

      await tester.tap(find.byKey(const ValueKey('slot-0-0')));
      await _advance(tester);
      expect(find.text('Oyun bitti'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('gameover-rescue')));
      await _advance(tester, 10);
      expect(rewards.shows, 1);
      expect(find.text('Oyun bitti'), findsNothing);
      expect(engine.isOver, isFalse);
      expect(engine.emptyCount, 3);
      expect(engine.rescueUsed, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('oyun sonunda Geri al oyunu geri getirir', (tester) async {
      final engine = GameEngine.fromValues(
          values: _almostFull(), current: 2, next: 2, seed: 2);
      await _pumpGame(tester, engine);

      await tester.tap(find.byKey(const ValueKey('slot-0-0')));
      await _advance(tester);
      expect(find.text('Oyun bitti'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('gameover-undo')));
      await _advance(tester, 6);
      expect(find.text('Oyun bitti'), findsNothing);
      expect(engine.isOver, isFalse);
      expect(engine.isEmpty(const Pos(0, 0)), isTrue);
    });
  });
}
