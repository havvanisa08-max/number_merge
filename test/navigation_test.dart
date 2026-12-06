import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_merge/main.dart';
import 'package:number_merge/services/app_services.dart';
import 'package:number_merge/ui/screens/game_screen.dart';
import 'package:number_merge/ui/screens/menu_screen.dart';
import 'package:number_merge/ui/screens/tutorial_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Hızlı/çift dokunuşlar ekran yığınını bozmamalı (release'te emülatörde
// görülen siyah ekran hatası).

Future<void> _pumpApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'language': 'tr'});
  final services = await AppServices.forTest();
  await tester.pumpWidget(NumberMergeApp(services: services));
  await _advance(tester);
}

Future<void> _advance(WidgetTester tester, [int steps = 15]) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('Oyna\'ya çift dokunmak tek öğretici ve tek oyun açar',
      (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Oyna'));
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tap(find.text('Oyna'), warnIfMissed: false);
    await _advance(tester);
    expect(find.byType(TutorialScreen, skipOffstage: false), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tutorial-skip')));
    await _advance(tester);
    expect(find.byType(TutorialScreen, skipOffstage: false), findsNothing);
    expect(find.byType(GameScreen), findsOneWidget);
    expect(find.byType(MenuScreen, skipOffstage: false), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('öğreticide Atla\'ya çift dokunmak menüyü kapatmaz',
      (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('help-button')));
    await _advance(tester);
    expect(find.byType(TutorialScreen), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('tutorial-skip')));
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tap(find.byKey(const ValueKey('tutorial-skip')),
        warnIfMissed: false);
    await _advance(tester);
    expect(find.byType(TutorialScreen), findsNothing);
    expect(find.byType(MenuScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('son sayfada Başla\'ya çift dokunmak oyunu açar, menü kalır',
      (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Oyna'));
    await _advance(tester);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byKey(const ValueKey('tutorial-next')));
      await _advance(tester, 6);
    }
    expect(find.text('Başla'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('tutorial-next')));
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tap(find.byKey(const ValueKey('tutorial-next')),
        warnIfMissed: false);
    await _advance(tester);
    expect(find.byType(GameScreen), findsOneWidget);
    expect(find.byType(MenuScreen, skipOffstage: false), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
