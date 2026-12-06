import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Number Merge'**
  String get appTitle;

  /// No description provided for @menuTagline.
  ///
  /// In en, this message translates to:
  /// **'Place · Merge · Chain'**
  String get menuTagline;

  /// No description provided for @menuPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get menuPlay;

  /// No description provided for @menuContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off'**
  String get menuContinue;

  /// No description provided for @menuNewGame.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get menuNewGame;

  /// No description provided for @menuSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get menuSound;

  /// No description provided for @menuVibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get menuVibration;

  /// No description provided for @menuLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get menuLanguage;

  /// No description provided for @menuBestScore.
  ///
  /// In en, this message translates to:
  /// **'BEST SCORE'**
  String get menuBestScore;

  /// No description provided for @menuHighestTile.
  ///
  /// In en, this message translates to:
  /// **'TOP TILE'**
  String get menuHighestTile;

  /// No description provided for @menuHelp.
  ///
  /// In en, this message translates to:
  /// **'How to play'**
  String get menuHelp;

  /// No description provided for @languageSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSheetTitle;

  /// No description provided for @languageAuto.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get languageAuto;

  /// No description provided for @languageAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Follow the phone\'s language'**
  String get languageAutoHint;

  /// No description provided for @languageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Türkçe'**
  String get languageTurkish;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @statScore.
  ///
  /// In en, this message translates to:
  /// **'SCORE'**
  String get statScore;

  /// No description provided for @statBest.
  ///
  /// In en, this message translates to:
  /// **'BEST'**
  String get statBest;

  /// No description provided for @panelNext.
  ///
  /// In en, this message translates to:
  /// **'NEXT'**
  String get panelNext;

  /// No description provided for @panelThen.
  ///
  /// In en, this message translates to:
  /// **'THEN'**
  String get panelThen;

  /// No description provided for @panelHold.
  ///
  /// In en, this message translates to:
  /// **'HOLD'**
  String get panelHold;

  /// No description provided for @homeButton.
  ///
  /// In en, this message translates to:
  /// **'Main menu'**
  String get homeButton;

  /// No description provided for @restartButton.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restartButton;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @undoOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Out of undos'**
  String get undoOfferTitle;

  /// No description provided for @undoOfferMessage.
  ///
  /// In en, this message translates to:
  /// **'Watch a short ad to earn 1 undo.'**
  String get undoOfferMessage;

  /// No description provided for @undoOfferAction.
  ///
  /// In en, this message translates to:
  /// **'Watch ad, +1 undo'**
  String get undoOfferAction;

  /// No description provided for @adCancel.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get adCancel;

  /// No description provided for @adUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Ad couldn\'t load right now'**
  String get adUnavailable;

  /// No description provided for @dialogClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get dialogClose;

  /// No description provided for @floaterRescue.
  ///
  /// In en, this message translates to:
  /// **'3 tiles cleared!'**
  String get floaterRescue;

  /// No description provided for @floaterChain.
  ///
  /// In en, this message translates to:
  /// **'Chain x{count}'**
  String floaterChain(int count);

  /// No description provided for @gameOverTitle.
  ///
  /// In en, this message translates to:
  /// **'Game over'**
  String get gameOverTitle;

  /// No description provided for @gameOverTitleRecord.
  ///
  /// In en, this message translates to:
  /// **'Great game!'**
  String get gameOverTitleRecord;

  /// No description provided for @gameOverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'No empty squares left'**
  String get gameOverSubtitle;

  /// No description provided for @newRecord.
  ///
  /// In en, this message translates to:
  /// **'New record!'**
  String get newRecord;

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @watchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch ad'**
  String get watchAd;

  /// No description provided for @undosLeft.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String undosLeft(int count);

  /// No description provided for @rescueLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear 3 tiles'**
  String get rescueLabel;

  /// No description provided for @rescueCaption.
  ///
  /// In en, this message translates to:
  /// **'Watch ad & continue'**
  String get rescueCaption;

  /// No description provided for @mainMenu.
  ///
  /// In en, this message translates to:
  /// **'Main menu'**
  String get mainMenu;

  /// No description provided for @tutorialSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get tutorialSkip;

  /// No description provided for @tutorialNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tutorialNext;

  /// No description provided for @tutorialStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get tutorialStart;

  /// No description provided for @tutorialStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Tap an empty square'**
  String get tutorialStep1Title;

  /// No description provided for @tutorialStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Place the next tile on any empty square of the board.'**
  String get tutorialStep1Body;

  /// No description provided for @tutorialStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Merge matching numbers'**
  String get tutorialStep2Title;

  /// No description provided for @tutorialStep2Body.
  ///
  /// In en, this message translates to:
  /// **'When equal numbers touch side by side or above each other, they merge and double. If the new number finds a match too, you build a chain and your score multiplies!'**
  String get tutorialStep2Body;

  /// No description provided for @tutorialStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Hold and Undo'**
  String get tutorialStep3Title;

  /// No description provided for @tutorialStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Save a tile for later with Hold. Fix a wrong move with Undo. The game ends when the board is full.'**
  String get tutorialStep3Body;

  /// No description provided for @tutorialUndoCard.
  ///
  /// In en, this message translates to:
  /// **'UNDO'**
  String get tutorialUndoCard;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
