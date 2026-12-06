import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:number_merge/game/engine.dart';
import 'package:number_merge/game/models.dart';
import 'package:number_merge/services/app_services.dart';
import 'package:number_merge/ui/screens/game_screen.dart';
import 'package:number_merge/ui/locale.dart';
import 'package:number_merge/ui/theme.dart';

Future<void> _pumpScreen(WidgetTester tester, GameEngine engine) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final services = await AppServices.forTest();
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
  await tester.pump(const Duration(milliseconds: 500));
}

/// Animasyonlar ve uçan yazılar bitene kadar zamanı ilerletir.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('boş kareye dokunmak bloğu hatasız yerleştirir', (tester) async {
    final engine = GameEngine(seed: 7);
    await _pumpScreen(tester, engine);

    final empty = engine.allPositions.firstWhere(engine.isEmpty);
    final before = engine.moves;
    await tester.tap(find.byKey(ValueKey('slot-${empty.row}-${empty.col}')));
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(engine.moves, before + 1);
    expect(engine.isEmpty(empty), isFalse);
  });

  testWidgets('zincirli birleşme animasyonu oynar ve puanı gösterir',
      (tester) async {
    // (0,1)=2, (1,0)=4: (0,0)'a 2 koyunca 2+2=4 sonra 4+4=8 zinciri olur.
    final values = List<int>.filled(25, 0);
    values[1] = 2;
    values[5] = 4;
    values[24] = 64;
    final engine = GameEngine.fromValues(
      values: values,
      current: 2,
      next: 2,
      seed: 1,
    );
    await _pumpScreen(tester, engine);

    await tester.tap(find.byKey(const ValueKey('slot-0-0')));
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Zincir x2'), findsOneWidget);
    await _settle(tester);

    expect(tester.takeException(), isNull);
    expect(engine.tileAt(const Pos(0, 0))?.value, 8);
    expect(engine.score, 4 + 16);
    expect(find.text('20'), findsWidgets);
  });

  testWidgets('cep kartına dokunmak sıradaki bloğu cebe koyar', (tester) async {
    final engine = GameEngine(seed: 3);
    await _pumpScreen(tester, engine);
    final current = engine.current;

    await tester.tap(find.byKey(const ValueKey('hold-card')));
    await _settle(tester);

    expect(engine.held, current);
    expect(engine.holdUsedThisTurn, isTrue);
  });

  testWidgets('oyun bitince Tekrar oyna yeni oyun başlatır', (tester) async {
    // Tek boş kare (0,0); oraya konan 2 hiçbir komşuyla eşleşmez.
    final values = [
      0, 8, 16, 32, 64, //
      16, 32, 64, 128, 256,
      32, 64, 128, 256, 512,
      64, 128, 256, 512, 1024,
      128, 256, 512, 1024, 2048,
    ];
    final engine =
        GameEngine.fromValues(values: values, current: 2, next: 2, seed: 2);
    await _pumpScreen(tester, engine);

    await tester.tap(find.byKey(const ValueKey('slot-0-0')));
    await _settle(tester);
    expect(find.text('Oyun bitti'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('replay-button')));
    await _settle(tester);
    expect(find.text('Oyun bitti'), findsNothing);
    expect(engine.isOver, isFalse);
    expect(engine.emptyCount, 22);
  });
}
