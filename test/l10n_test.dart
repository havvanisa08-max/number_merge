import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:number_merge/game/engine.dart';
import 'package:number_merge/main.dart';
import 'package:number_merge/services/ads_service.dart';
import 'package:number_merge/services/app_services.dart';
import 'package:number_merge/ui/locale.dart';
import 'package:number_merge/ui/screens/game_screen.dart';
import 'package:number_merge/ui/screens/tutorial_screen.dart';
import 'package:number_merge/ui/theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _screen(WidgetTester tester, Size logical) {
  tester.view.physicalSize = logical * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void _deviceLocales(WidgetTester tester, List<Locale> locales) {
  tester.platformDispatcher.localesTestValue = locales;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

Future<void> _advance(WidgetTester tester, [int steps = 15]) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<AppServices> _pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues({'tutorial_seen': true, ...prefs});
  final services = await AppServices.forTest();
  await tester.pumpWidget(NumberMergeApp(services: services));
  await _advance(tester);
  return services;
}

Future<void> _pumpGame(
  WidgetTester tester,
  GameEngine engine,
  Locale locale, {
  RewardService? rewards,
}) async {
  SharedPreferences.setMockInitialValues({'tutorial_seen': true});
  final services = await AppServices.forTest(rewards: rewards);
  await tester.pumpWidget(AppScope(
    services: services,
    child: MaterialApp(
      theme: buildAppTheme(),
      locale: locale,
      supportedLocales: appLocales,
      localizationsDelegates: appLocalizationsDelegates,
      home: GameScreen(engine: engine),
    ),
  ));
  await _advance(tester, 5);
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
  group('resolveAppLocale', () {
    test('Türkçe telefon → Türkçe', () {
      expect(resolveAppLocale(null, const [Locale('tr', 'TR')]),
          const Locale('tr'));
    });
    test('diğer diller ve boş liste → İngilizce', () {
      expect(resolveAppLocale(null, const [Locale('en', 'US')]),
          const Locale('en'));
      expect(resolveAppLocale(null, const [Locale('de', 'DE'), Locale('tr')]),
          const Locale('en'));
      expect(resolveAppLocale(null, null), const Locale('en'));
      expect(resolveAppLocale(null, const []), const Locale('en'));
    });
    test('elle seçilen dil telefonun dilini ezer', () {
      expect(resolveAppLocale('en', const [Locale('tr')]), const Locale('en'));
      expect(resolveAppLocale('tr', const [Locale('en')]), const Locale('tr'));
      expect(resolveAppLocale('xx', const [Locale('tr')]), const Locale('tr'));
    });
  });

  group('Telefon dili', () {
    testWidgets('Türkçe telefonda menü Türkçe açılır', (tester) async {
      _screen(tester, const Size(360, 780));
      _deviceLocales(tester, const [Locale('tr', 'TR')]);
      await _pumpApp(tester);
      expect(find.text('Oyna'), findsOneWidget);
      expect(find.text('Yeni oyun'), findsOneWidget);
      expect(find.text('EN İYİ SKOR'), findsOneWidget);
    });

    testWidgets('İngilizce telefonda menü İngilizce açılır', (tester) async {
      _screen(tester, const Size(360, 780));
      _deviceLocales(tester, const [Locale('en', 'US')]);
      await _pumpApp(tester);
      expect(find.text('Play'), findsOneWidget);
      expect(find.text('New game'), findsOneWidget);
      expect(find.text('BEST SCORE'), findsOneWidget);
    });

    testWidgets('desteklenmeyen dilde (Almanca) İngilizce açılır',
        (tester) async {
      _screen(tester, const Size(360, 780));
      _deviceLocales(tester, const [Locale('de', 'DE')]);
      await _pumpApp(tester);
      expect(find.text('Play'), findsOneWidget);
    });
  });

  group('Dil seçici', () {
    testWidgets('seçim anında uygulanır ve kaydedilir', (tester) async {
      _screen(tester, const Size(360, 780));
      _deviceLocales(tester, const [Locale('tr', 'TR')]);
      final services = await _pumpApp(tester);
      expect(find.text('Oyna'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('language-button')));
      await _advance(tester, 6);
      expect(find.byKey(const ValueKey('lang-auto')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('lang-en')));
      await _advance(tester, 8);

      expect(find.text('Play'), findsOneWidget);
      expect(services.storage.languageCode, 'en');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('language'), 'en');

      // Yeniden açılışta seçim korunur (telefon Türkçe olsa da).
      final again = await AppServices.forTest();
      expect(again.storage.languageCode, 'en');
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(NumberMergeApp(services: again));
      await _advance(tester);
      expect(find.text('Play'), findsOneWidget);

      // Otomatik'e dönünce kayıt silinir, telefonun diline dönülür.
      await tester.tap(find.byKey(const ValueKey('language-button')));
      await _advance(tester, 6);
      await tester.tap(find.byKey(const ValueKey('lang-auto')));
      await _advance(tester, 8);
      expect(again.storage.languageCode, isNull);
      expect(prefs.getString('language'), isNull);
      expect(find.text('Oyna'), findsOneWidget);
    });
  });

  group('Oyun ekranı çevirisi', () {
    for (final (locale, score, next, hold, undo, over) in const [
      (Locale('en'), 'SCORE', 'NEXT', 'HOLD', 'Undo', 'Game over'),
      (Locale('tr'), 'PUAN', 'SIRADAKİ', 'CEP', 'Geri al', 'Oyun bitti'),
    ]) {
      testWidgets('${locale.languageCode}: tahta, paneller ve oyun sonu',
          (tester) async {
        _screen(tester, const Size(360, 780));
        final engine = GameEngine.fromValues(
            values: _almostFull(), current: 2, next: 2, seed: 2);
        await _pumpGame(tester, engine, locale,
            rewards: FakeRewardService());
        expect(find.text(score), findsOneWidget);
        expect(find.text(next), findsOneWidget);
        expect(find.text(hold), findsOneWidget);
        expect(find.text(undo), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('slot-0-0')));
        await _advance(tester);
        expect(find.text(over), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Küçük ekran (320x568) taşma yok', () {
    for (final locale in appLocales) {
      testWidgets('${locale.languageCode}: menü, öğretici, oyun ve oyun sonu',
          (tester) async {
        _screen(tester, const Size(320, 568));
        _deviceLocales(tester, [locale]);
        await _pumpApp(tester, prefs: {'tutorial_seen': false});
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const ValueKey('language-button')));
        await _advance(tester, 6);
        expect(tester.takeException(), isNull);
        await tester.tapAt(const Offset(10, 10));
        await _advance(tester, 8);

        await tester.tap(find.byKey(const ValueKey('help-button')));
        await _advance(tester, 8);
        expect(find.byType(TutorialScreen), findsOneWidget);
        for (var i = 0; i < 3; i++) {
          expect(tester.takeException(), isNull);
          await tester.tap(find.byKey(const ValueKey('tutorial-next')));
          await _advance(tester, 8);
        }
        expect(find.byType(TutorialScreen), findsNothing);

        final engine = GameEngine.fromValues(
            values: _almostFull(), current: 2, next: 2, seed: 2);
        await _pumpGame(tester, engine, locale,
            rewards: FakeRewardService());
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const ValueKey('slot-0-0')));
        await _advance(tester);
        expect(find.byKey(const ValueKey('gameover-rescue')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
