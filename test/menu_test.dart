import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_merge/game/engine.dart';
import 'package:number_merge/main.dart';
import 'package:number_merge/services/app_services.dart';
import 'package:number_merge/ui/screens/game_screen.dart';
import 'package:number_merge/ui/screens/menu_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppServices> _pumpApp(
  WidgetTester tester, [
  Map<String, Object> prefs = const {},
]) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues(
      {'tutorial_seen': true, 'language': 'tr', ...prefs});
  final services = await AppServices.forTest();
  await tester.pumpWidget(NumberMergeApp(services: services));
  await _advance(tester);
  return services;
}

Future<void> _advance(WidgetTester tester, [int steps = 15]) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('menü açılır: Oyna, Yeni oyun, rekor ve ayarlar görünür',
      (tester) async {
    await _pumpApp(tester, {'best_score': 345, 'highest_tile': 64});

    expect(find.byType(MenuScreen), findsOneWidget);
    expect(find.text('Oyna'), findsOneWidget);
    expect(find.text('Yeni oyun'), findsOneWidget);
    expect(find.text('345'), findsOneWidget);
    expect(find.text('Kaldığın yerden devam et'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ses ve titreşim düğmeleri ayarı değiştirir', (tester) async {
    final services = await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('sound-toggle')));
    await _advance(tester, 3);
    expect(services.storage.soundOn, isFalse);
    expect(find.byIcon(Icons.volume_off_rounded), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('vibration-toggle')));
    await _advance(tester, 3);
    expect(services.storage.vibrationOn, isFalse);
  });

  testWidgets('Oyna kayıtlı oyunu sürdürür, geri tuşu kaydedip menüye döner',
      (tester) async {
    final saved = GameEngine.fromValues(
      values: [2, ...List.filled(24, 0)],
      current: 4,
      next: 8,
      score: 777,
    );
    final services = await _pumpApp(
      tester,
      {'saved_game': jsonEncode(saved.toJson())},
    );
    expect(find.text('Kaldığın yerden devam et'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('play-button')));
    await _advance(tester);
    expect(find.byType(GameScreen), findsOneWidget);
    expect(find.text('777'), findsWidgets);

    // Bir hamle yap, sonra sistem geri tuşuyla menüye dön.
    await tester.tap(find.byKey(const ValueKey('slot-4-4')));
    await _advance(tester);
    await tester.binding.handlePopRoute();
    await _advance(tester);

    expect(find.byType(MenuScreen), findsOneWidget);
    final reloaded = services.storage.loadGame()!;
    expect(reloaded.values[24], 4);
    expect(reloaded.moves, 1);
  });

  testWidgets('Yeni oyun eski kaydı siler ve temiz oyun açar', (tester) async {
    final saved = GameEngine.fromValues(
      values: [2, ...List.filled(24, 0)],
      current: 4,
      next: 8,
      score: 999,
    );
    final services = await _pumpApp(
      tester,
      {'saved_game': jsonEncode(saved.toJson())},
    );

    await tester.tap(find.byKey(const ValueKey('new-game-button')));
    await _advance(tester);

    expect(find.byType(GameScreen), findsOneWidget);
    expect(find.text('999'), findsNothing);
    expect(services.storage.hasSavedGame, isFalse);

    await tester.tap(find.byKey(const ValueKey('menu-button')));
    await _advance(tester);
    expect(find.byType(MenuScreen), findsOneWidget);
    expect(services.storage.hasSavedGame, isTrue);
  });
}
