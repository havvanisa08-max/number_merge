// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Number Merge';

  @override
  String get menuTagline => 'Place · Merge · Chain';

  @override
  String get menuPlay => 'Play';

  @override
  String get menuContinue => 'Continue where you left off';

  @override
  String get menuNewGame => 'New game';

  @override
  String get menuSound => 'Sound';

  @override
  String get menuVibration => 'Vibration';

  @override
  String get menuLanguage => 'Language';

  @override
  String get menuBestScore => 'BEST SCORE';

  @override
  String get menuHighestTile => 'TOP TILE';

  @override
  String get menuHelp => 'How to play';

  @override
  String get languageSheetTitle => 'Language';

  @override
  String get languageAuto => 'Automatic';

  @override
  String get languageAutoHint => 'Follow the phone\'s language';

  @override
  String get languageTurkish => 'Türkçe';

  @override
  String get languageEnglish => 'English';

  @override
  String get statScore => 'SCORE';

  @override
  String get statBest => 'BEST';

  @override
  String get panelNext => 'NEXT';

  @override
  String get panelThen => 'THEN';

  @override
  String get panelHold => 'HOLD';

  @override
  String get homeButton => 'Main menu';

  @override
  String get restartButton => 'Restart';

  @override
  String get undo => 'Undo';

  @override
  String get undoOfferTitle => 'Out of undos';

  @override
  String get undoOfferMessage => 'Watch a short ad to earn 1 undo.';

  @override
  String get undoOfferAction => 'Watch ad, +1 undo';

  @override
  String get adCancel => 'Not now';

  @override
  String get adUnavailable => 'Ad couldn\'t load right now';

  @override
  String get dialogClose => 'Close';

  @override
  String get floaterRescue => '3 tiles cleared!';

  @override
  String floaterChain(int count) {
    return 'Chain x$count';
  }

  @override
  String get gameOverTitle => 'Game over';

  @override
  String get gameOverTitleRecord => 'Great game!';

  @override
  String get gameOverSubtitle => 'No empty squares left';

  @override
  String get newRecord => 'New record!';

  @override
  String get playAgain => 'Play again';

  @override
  String get watchAd => 'Watch ad';

  @override
  String undosLeft(int count) {
    return '$count left';
  }

  @override
  String get rescueLabel => 'Clear 3 tiles';

  @override
  String get rescueCaption => 'Watch ad & continue';

  @override
  String get mainMenu => 'Main menu';

  @override
  String get tutorialSkip => 'Skip';

  @override
  String get tutorialNext => 'Next';

  @override
  String get tutorialStart => 'Start';

  @override
  String get tutorialStep1Title => 'Tap an empty square';

  @override
  String get tutorialStep1Body =>
      'Place the next tile on any empty square of the board.';

  @override
  String get tutorialStep2Title => 'Merge matching numbers';

  @override
  String get tutorialStep2Body =>
      'When equal numbers touch side by side or above each other, they merge and double. If the new number finds a match too, you build a chain and your score multiplies!';

  @override
  String get tutorialStep3Title => 'Hold and Undo';

  @override
  String get tutorialStep3Body =>
      'Save a tile for later with Hold. Fix a wrong move with Undo. The game ends when the board is full.';

  @override
  String get tutorialUndoCard => 'UNDO';
}
