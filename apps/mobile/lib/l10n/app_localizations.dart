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
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Kalemo'**
  String get appTitle;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @onboardingLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get onboardingLanguageTitle;

  /// No description provided for @onboardingPaperTitle.
  ///
  /// In en, this message translates to:
  /// **'Grab paper and a pencil!'**
  String get onboardingPaperTitle;

  /// No description provided for @onboardingPaperBody.
  ///
  /// In en, this message translates to:
  /// **'Kalemo is used with real paper and a real pencil. Your child watches each step on the screen and draws it on paper.'**
  String get onboardingPaperBody;

  /// No description provided for @onboardingProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is drawing?'**
  String get onboardingProfileTitle;

  /// No description provided for @onboardingInterestsTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you like to draw?'**
  String get onboardingInterestsTitle;

  /// No description provided for @onboardingInterestsHint.
  ///
  /// In en, this message translates to:
  /// **'Pick as many as you like.'**
  String get onboardingInterestsHint;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Start drawing'**
  String get onboardingStart;

  /// No description provided for @interestSea.
  ///
  /// In en, this message translates to:
  /// **'Sea'**
  String get interestSea;

  /// No description provided for @interestAnimals.
  ///
  /// In en, this message translates to:
  /// **'Animals'**
  String get interestAnimals;

  /// No description provided for @interestCute.
  ///
  /// In en, this message translates to:
  /// **'Cute things'**
  String get interestCute;

  /// No description provided for @profileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get profileName;

  /// No description provided for @profileAvatar.
  ///
  /// In en, this message translates to:
  /// **'Pick a friend'**
  String get profileAvatar;

  /// No description provided for @profileAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get profileAge;

  /// No description provided for @profileLeftHanded.
  ///
  /// In en, this message translates to:
  /// **'Left-handed'**
  String get profileLeftHanded;

  /// No description provided for @profileLeftHandedHint.
  ///
  /// In en, this message translates to:
  /// **'Drawings are mirrored so the drawing hand does not cover the lines.'**
  String get profileLeftHandedHint;

  /// No description provided for @profilePickTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is drawing today?'**
  String get profilePickTitle;

  /// No description provided for @profileAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get profileAdd;

  /// No description provided for @profileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEdit;

  /// No description provided for @profileNew.
  ///
  /// In en, this message translates to:
  /// **'New profile'**
  String get profileNew;

  /// No description provided for @mapGallery.
  ///
  /// In en, this message translates to:
  /// **'My drawings'**
  String get mapGallery;

  /// No description provided for @mapSwitchProfile.
  ///
  /// In en, this message translates to:
  /// **'Switch profile'**
  String get mapSwitchProfile;

  /// No description provided for @mapLessonLocked.
  ///
  /// In en, this message translates to:
  /// **'Finish the drawing before this one first.'**
  String get mapLessonLocked;

  /// No description provided for @mapComingSoon.
  ///
  /// In en, this message translates to:
  /// **'New drawings are coming soon!'**
  String get mapComingSoon;

  /// No description provided for @mapEmpty.
  ///
  /// In en, this message translates to:
  /// **'No drawings to learn yet.'**
  String get mapEmpty;

  /// No description provided for @playerStep.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String playerStep(int current, int total);

  /// No description provided for @playerPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous step'**
  String get playerPrevious;

  /// No description provided for @playerNext.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get playerNext;

  /// No description provided for @playerReplay.
  ///
  /// In en, this message translates to:
  /// **'Show again'**
  String get playerReplay;

  /// No description provided for @playerDone.
  ///
  /// In en, this message translates to:
  /// **'I\'m done!'**
  String get playerDone;

  /// No description provided for @playerSoundOn.
  ///
  /// In en, this message translates to:
  /// **'Sound on'**
  String get playerSoundOn;

  /// No description provided for @playerSoundOff.
  ///
  /// In en, this message translates to:
  /// **'Sound off'**
  String get playerSoundOff;

  /// No description provided for @playerSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get playerSpeed;

  /// No description provided for @playerLessonMissing.
  ///
  /// In en, this message translates to:
  /// **'This drawing is not available.'**
  String get playerLessonMissing;

  /// No description provided for @doneTitle.
  ///
  /// In en, this message translates to:
  /// **'Great job, {name}!'**
  String doneTitle(String name);

  /// No description provided for @doneBody.
  ///
  /// In en, this message translates to:
  /// **'You finished your drawing. Take a photo and watch it come alive!'**
  String get doneBody;

  /// No description provided for @doneTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get doneTakePhoto;

  /// No description provided for @doneBackToMap.
  ///
  /// In en, this message translates to:
  /// **'Back to the map'**
  String get doneBackToMap;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'My drawings'**
  String get galleryTitle;

  /// No description provided for @galleryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your drawings will live here. Take a photo of one!'**
  String get galleryEmpty;

  /// No description provided for @galleryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get galleryAdd;

  /// No description provided for @galleryFreeDrawing.
  ///
  /// In en, this message translates to:
  /// **'My own drawing'**
  String get galleryFreeDrawing;

  /// No description provided for @gateTitle.
  ///
  /// In en, this message translates to:
  /// **'Grown-ups only'**
  String get gateTitle;

  /// No description provided for @gateBody.
  ///
  /// In en, this message translates to:
  /// **'Please ask a grown-up to solve this.'**
  String get gateBody;

  /// No description provided for @gateQuestion.
  ///
  /// In en, this message translates to:
  /// **'{a} × {b} = ?'**
  String gateQuestion(int a, int b);

  /// No description provided for @gateAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get gateAnswer;

  /// No description provided for @gateWrong.
  ///
  /// In en, this message translates to:
  /// **'That is not right. Try this one.'**
  String get gateWrong;

  /// No description provided for @cameraExplainTitle.
  ///
  /// In en, this message translates to:
  /// **'Camera access'**
  String get cameraExplainTitle;

  /// No description provided for @cameraExplainBody.
  ///
  /// In en, this message translates to:
  /// **'Kalemo uses the camera only to take photos of your child\'s drawings. Photos stay on this device and are never sent anywhere.'**
  String get cameraExplainBody;

  /// No description provided for @cameraExplainContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get cameraExplainContinue;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera could not be opened. Check the camera permission in the device settings.'**
  String get cameraUnavailable;

  /// No description provided for @cameraHint.
  ///
  /// In en, this message translates to:
  /// **'Fit the whole paper inside the frame.'**
  String get cameraHint;

  /// No description provided for @cameraShutter.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get cameraShutter;

  /// No description provided for @processingTitle.
  ///
  /// In en, this message translates to:
  /// **'Bringing your drawing to life…'**
  String get processingTitle;

  /// No description provided for @aliveTitle.
  ///
  /// In en, this message translates to:
  /// **'Your drawing came alive!'**
  String get aliveTitle;

  /// No description provided for @alivePraise.
  ///
  /// In en, this message translates to:
  /// **'What a great drawing, {name}!'**
  String alivePraise(String name);

  /// No description provided for @aliveAgain.
  ///
  /// In en, this message translates to:
  /// **'Draw again'**
  String get aliveAgain;

  /// No description provided for @aliveContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get aliveContinue;

  /// No description provided for @cornersHint.
  ///
  /// In en, this message translates to:
  /// **'I could not find the paper. Drag the four dots to its corners.'**
  String get cornersHint;

  /// No description provided for @cornersSkip.
  ///
  /// In en, this message translates to:
  /// **'Keep it like this'**
  String get cornersSkip;

  /// No description provided for @playerTrace.
  ///
  /// In en, this message translates to:
  /// **'Trace on paper with the camera'**
  String get playerTrace;

  /// No description provided for @traceHint.
  ///
  /// In en, this message translates to:
  /// **'Lean the phone on a glass so the camera looks down at your paper. Drag and pinch the lines to fit it.'**
  String get traceHint;

  /// No description provided for @traceOpacity.
  ///
  /// In en, this message translates to:
  /// **'Line strength'**
  String get traceOpacity;

  /// No description provided for @traceLock.
  ///
  /// In en, this message translates to:
  /// **'Lock the screen'**
  String get traceLock;

  /// No description provided for @traceUnlock.
  ///
  /// In en, this message translates to:
  /// **'Hold to unlock'**
  String get traceUnlock;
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
    'that was used.',
  );
}
