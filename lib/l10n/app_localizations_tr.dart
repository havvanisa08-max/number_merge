// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Number Merge';

  @override
  String get menuTagline => 'Yerleştir · Birleştir · Zincirle';

  @override
  String get menuPlay => 'Oyna';

  @override
  String get menuContinue => 'Kaldığın yerden devam et';

  @override
  String get menuNewGame => 'Yeni oyun';

  @override
  String get menuSound => 'Ses';

  @override
  String get menuVibration => 'Titreşim';

  @override
  String get menuLanguage => 'Dil';

  @override
  String get menuBestScore => 'EN İYİ SKOR';

  @override
  String get menuHighestTile => 'EN BÜYÜK';

  @override
  String get menuHelp => 'Nasıl oynanır';

  @override
  String get languageSheetTitle => 'Dil';

  @override
  String get languageAuto => 'Otomatik';

  @override
  String get languageAutoHint => 'Telefonun dilini kullan';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get statScore => 'PUAN';

  @override
  String get statBest => 'EN İYİ';

  @override
  String get panelNext => 'SIRADAKİ';

  @override
  String get panelThen => 'SONRA';

  @override
  String get panelHold => 'CEP';

  @override
  String get homeButton => 'Ana menü';

  @override
  String get restartButton => 'Yeniden başla';

  @override
  String get undo => 'Geri al';

  @override
  String get undoOfferTitle => 'Geri al hakkın kalmadı';

  @override
  String get undoOfferMessage =>
      'Kısa bir reklam izleyerek 1 geri al hakkı kazanabilirsin.';

  @override
  String get undoOfferAction => 'Reklam izle, +1 geri al';

  @override
  String get adCancel => 'Vazgeç';

  @override
  String get adUnavailable => 'Reklam şu an yüklenemedi';

  @override
  String get dialogClose => 'Kapat';

  @override
  String get floaterRescue => '3 kare açıldı!';

  @override
  String floaterChain(int count) {
    return 'Zincir x$count';
  }

  @override
  String get gameOverTitle => 'Oyun bitti';

  @override
  String get gameOverTitleRecord => 'Harika oyun!';

  @override
  String get gameOverSubtitle => 'Tahtada boş kare kalmadı';

  @override
  String get newRecord => 'Yeni rekor!';

  @override
  String get playAgain => 'Tekrar oyna';

  @override
  String get watchAd => 'Reklam izle';

  @override
  String undosLeft(int count) {
    return '$count hak kaldı';
  }

  @override
  String get rescueLabel => '3 kare aç';

  @override
  String get rescueCaption => 'Reklam izle, devam et';

  @override
  String get mainMenu => 'Ana menü';

  @override
  String get tutorialSkip => 'Atla';

  @override
  String get tutorialNext => 'İleri';

  @override
  String get tutorialStart => 'Başla';

  @override
  String get tutorialStep1Title => 'Boş kareye dokun';

  @override
  String get tutorialStep1Body =>
      'Sıradaki bloğu tahtada istediğin boş kareye yerleştir.';

  @override
  String get tutorialStep2Title => 'Eşleri birleştir';

  @override
  String get tutorialStep2Body =>
      'Aynı sayılar yan yana ya da alt alta gelince birleşip ikiye katlanır. Yeni sayı da eşini bulursa zincir kurarsın, puan katlanır!';

  @override
  String get tutorialStep3Title => 'Cep ve Geri al';

  @override
  String get tutorialStep3Body =>
      'Cep ile bir bloğu sonraya sakla. Yanlış hamleyi Geri al ile düzelt. Tahta dolunca oyun biter.';

  @override
  String get tutorialUndoCard => 'GERİ AL';
}
