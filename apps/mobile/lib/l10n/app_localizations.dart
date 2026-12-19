import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pl.dart';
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
    Locale('ar'),
    Locale('en'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pl'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hayalo'**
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
  /// **'Hayalo is used with real paper and a real pencil. Your child watches each step on the screen and draws it on paper.'**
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

  /// No description provided for @interestDinosaurs.
  ///
  /// In en, this message translates to:
  /// **'Dinosaurs'**
  String get interestDinosaurs;

  /// No description provided for @interestSpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get interestSpace;

  /// No description provided for @interestFairy.
  ///
  /// In en, this message translates to:
  /// **'Fairy tales'**
  String get interestFairy;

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

  /// No description provided for @profileDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get profileDelete;

  /// No description provided for @profileDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this profile?'**
  String get profileDeleteTitle;

  /// No description provided for @profileDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s drawings, progress and My World will be deleted from this device. This cannot be undone.'**
  String profileDeleteBody(String name);

  /// No description provided for @profileDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get profileDeleteConfirm;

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
  /// **'Hayalo uses the camera only to take photos of your child\'s drawings. Photos stay on this device; Hayalo never sends them anywhere.'**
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

  /// No description provided for @mapWorld.
  ///
  /// In en, this message translates to:
  /// **'My World'**
  String get mapWorld;

  /// No description provided for @worldEmpty.
  ///
  /// In en, this message translates to:
  /// **'Bring your drawings here! Tap \"Add to my world\" when one comes alive.'**
  String get worldEmpty;

  /// No description provided for @sceneOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get sceneOcean;

  /// No description provided for @sceneForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get sceneForest;

  /// No description provided for @sceneSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get sceneSky;

  /// No description provided for @sceneRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get sceneRoom;

  /// No description provided for @sceneValley.
  ///
  /// In en, this message translates to:
  /// **'Dino Valley'**
  String get sceneValley;

  /// No description provided for @sceneSpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get sceneSpace;

  /// No description provided for @sceneFairyland.
  ///
  /// In en, this message translates to:
  /// **'Fairyland'**
  String get sceneFairyland;

  /// No description provided for @aliveAddWorld.
  ///
  /// In en, this message translates to:
  /// **'Add to my world'**
  String get aliveAddWorld;

  /// No description provided for @aliveSeeWorld.
  ///
  /// In en, this message translates to:
  /// **'See it in my world'**
  String get aliveSeeWorld;

  /// No description provided for @parentTitle.
  ///
  /// In en, this message translates to:
  /// **'Parents'**
  String get parentTitle;

  /// No description provided for @parentMinutesThisWeek.
  ///
  /// In en, this message translates to:
  /// **'minutes drawing this week'**
  String get parentMinutesThisWeek;

  /// No description provided for @parentLessonsDone.
  ///
  /// In en, this message translates to:
  /// **'drawings learned'**
  String get parentLessonsDone;

  /// No description provided for @parentSkills.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get parentSkills;

  /// No description provided for @parentNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet.'**
  String get parentNothingYet;

  /// No description provided for @parentThenNow.
  ///
  /// In en, this message translates to:
  /// **'Then / now'**
  String get parentThenNow;

  /// No description provided for @parentThenNowHint.
  ///
  /// In en, this message translates to:
  /// **'When a drawing is made again at least 30 days later, the first and the latest appear here side by side.'**
  String get parentThenNowHint;

  /// No description provided for @parentThen.
  ///
  /// In en, this message translates to:
  /// **'Then'**
  String get parentThen;

  /// No description provided for @parentNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get parentNow;

  /// No description provided for @parentRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent drawings'**
  String get parentRecent;

  /// No description provided for @parentUnlockAll.
  ///
  /// In en, this message translates to:
  /// **'Unlock all drawings'**
  String get parentUnlockAll;

  /// No description provided for @parentSubscribed.
  ///
  /// In en, this message translates to:
  /// **'All drawings are unlocked. Thank you!'**
  String get parentSubscribed;

  /// No description provided for @skillOval.
  ///
  /// In en, this message translates to:
  /// **'Ovals'**
  String get skillOval;

  /// No description provided for @skillTriangle.
  ///
  /// In en, this message translates to:
  /// **'Triangles'**
  String get skillTriangle;

  /// No description provided for @skillCircle.
  ///
  /// In en, this message translates to:
  /// **'Circles'**
  String get skillCircle;

  /// No description provided for @skillLine.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get skillLine;

  /// No description provided for @skillCurve.
  ///
  /// In en, this message translates to:
  /// **'Curves'**
  String get skillCurve;

  /// No description provided for @skillPattern.
  ///
  /// In en, this message translates to:
  /// **'Patterns'**
  String get skillPattern;

  /// No description provided for @skillSymmetry.
  ///
  /// In en, this message translates to:
  /// **'Symmetry'**
  String get skillSymmetry;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsSound.
  ///
  /// In en, this message translates to:
  /// **'Narration and sounds'**
  String get settingsSound;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Daily drawing reminder'**
  String get settingsNotifications;

  /// No description provided for @settingsNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Coming in a later version.'**
  String get settingsNotificationsHint;

  /// No description provided for @settingsProfiles.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get settingsProfiles;

  /// No description provided for @settingsRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get settingsRestore;

  /// No description provided for @settingsRestoreAsked.
  ///
  /// In en, this message translates to:
  /// **'Asked the store for earlier purchases.'**
  String get settingsRestoreAsked;

  /// No description provided for @settingsRedeem.
  ///
  /// In en, this message translates to:
  /// **'Redeem an offer code'**
  String get settingsRedeem;

  /// No description provided for @settingsAccessCode.
  ///
  /// In en, this message translates to:
  /// **'Access code'**
  String get settingsAccessCode;

  /// No description provided for @settingsAccessCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'That code is not valid.'**
  String get settingsAccessCodeWrong;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Hayalo collects no data. There is no account, no analytics and no advertising. Drawings stay on this device; one leaves it only when a parent shares it through the phone\'s share menu. The only network traffic is purchases through the App Store or Google Play.'**
  String get settingsPrivacyBody;

  /// No description provided for @paywallTitle.
  ///
  /// In en, this message translates to:
  /// **'All of Hayalo for your family'**
  String get paywallTitle;

  /// No description provided for @paywallFirstTitle.
  ///
  /// In en, this message translates to:
  /// **'Your child finished their first drawing!'**
  String get paywallFirstTitle;

  /// No description provided for @paywallThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Every drawing is open now.'**
  String get paywallThanks;

  /// No description provided for @paywallPointLessons.
  ///
  /// In en, this message translates to:
  /// **'Every drawing path, and new drawings as they come'**
  String get paywallPointLessons;

  /// No description provided for @paywallPointProfiles.
  ///
  /// In en, this message translates to:
  /// **'Up to 5 children on this device'**
  String get paywallPointProfiles;

  /// No description provided for @paywallPointNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads, ever'**
  String get paywallPointNoAds;

  /// No description provided for @paywallPointOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline; drawings stay on the device'**
  String get paywallPointOffline;

  /// No description provided for @paywallStoreUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The store cannot be reached right now. The free drawings stay open.'**
  String get paywallStoreUnavailable;

  /// No description provided for @paywallYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get paywallYearly;

  /// No description provided for @paywallMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get paywallMonthly;

  /// No description provided for @paywallLifetime.
  ///
  /// In en, this message translates to:
  /// **'Forever (one payment)'**
  String get paywallLifetime;

  /// No description provided for @paywallTrial.
  ///
  /// In en, this message translates to:
  /// **'7 days free, then yearly'**
  String get paywallTrial;

  /// No description provided for @paywallLegal.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions renew automatically and can be cancelled any time in the store account settings.'**
  String get paywallLegal;

  /// No description provided for @gateWords.
  ///
  /// In en, this message translates to:
  /// **'Type this number in digits: {words}'**
  String gateWords(String words);

  /// No description provided for @gateHundreds.
  ///
  /// In en, this message translates to:
  /// **'one hundred, two hundred, three hundred, four hundred, five hundred, six hundred, seven hundred, eight hundred, nine hundred'**
  String get gateHundreds;

  /// No description provided for @gateTens.
  ///
  /// In en, this message translates to:
  /// **'ten, twenty, thirty, forty, fifty, sixty, seventy, eighty, ninety'**
  String get gateTens;

  /// No description provided for @gateTeens.
  ///
  /// In en, this message translates to:
  /// **'eleven, twelve, thirteen, fourteen, fifteen, sixteen, seventeen, eighteen, nineteen'**
  String get gateTeens;

  /// No description provided for @gateOnes.
  ///
  /// In en, this message translates to:
  /// **'one, two, three, four, five, six, seven, eight, nine'**
  String get gateOnes;

  /// Between tens and ones: "forty-seven" (en), "kırk yedi" (tr).
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get gateTensJoin;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Enjoying Hayalo?'**
  String get reviewTitle;

  /// No description provided for @reviewBody.
  ///
  /// In en, this message translates to:
  /// **'Your child has brought three drawings to life. A short rating helps other families find Hayalo.'**
  String get reviewBody;

  /// No description provided for @reviewYes.
  ///
  /// In en, this message translates to:
  /// **'Rate Hayalo'**
  String get reviewYes;

  /// No description provided for @reviewLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get reviewLater;

  /// Button on the come-alive screen (behind the parental gate).
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @clipMaking.
  ///
  /// In en, this message translates to:
  /// **'Making the video…'**
  String get clipMaking;

  /// Under the logo in the corner of a shared video.
  ///
  /// In en, this message translates to:
  /// **'Draw it. Watch it come alive.'**
  String get clipTagline;

  /// Text sent along with a shared video, from the parent's side.
  ///
  /// In en, this message translates to:
  /// **'Drawn on paper, brought to life with Hayalo.'**
  String get shareText;

  /// No description provided for @clipFailed.
  ///
  /// In en, this message translates to:
  /// **'The video could not be made.'**
  String get clipFailed;

  /// No description provided for @skillSquare.
  ///
  /// In en, this message translates to:
  /// **'Squares'**
  String get skillSquare;

  /// No description provided for @skillArc.
  ///
  /// In en, this message translates to:
  /// **'Arcs'**
  String get skillArc;

  /// No description provided for @skillWavyLine.
  ///
  /// In en, this message translates to:
  /// **'Wavy lines'**
  String get skillWavyLine;

  /// No description provided for @skillZigzag.
  ///
  /// In en, this message translates to:
  /// **'Zigzags'**
  String get skillZigzag;

  /// No description provided for @skillSpiral.
  ///
  /// In en, this message translates to:
  /// **'Spirals'**
  String get skillSpiral;

  /// No description provided for @skillStar.
  ///
  /// In en, this message translates to:
  /// **'Stars'**
  String get skillStar;

  /// No description provided for @questTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s task'**
  String get questTitle;

  /// No description provided for @questLesson.
  ///
  /// In en, this message translates to:
  /// **'Today\'s drawing: {title}'**
  String questLesson(String title);

  /// No description provided for @questOwn.
  ///
  /// In en, this message translates to:
  /// **'Draw anything you like, then take a photo of it!'**
  String get questOwn;

  /// No description provided for @questHint.
  ///
  /// In en, this message translates to:
  /// **'It is done when your drawing comes alive.'**
  String get questHint;

  /// No description provided for @questStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get questStart;

  /// No description provided for @questDone.
  ///
  /// In en, this message translates to:
  /// **'Done!'**
  String get questDone;

  /// No description provided for @questStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day in a row} other{{count} days in a row}}'**
  String questStreak(int count);

  /// No description provided for @aliveQuestDone.
  ///
  /// In en, this message translates to:
  /// **'You did today\'s task!'**
  String get aliveQuestDone;

  /// No description provided for @aliveNewBadge.
  ///
  /// In en, this message translates to:
  /// **'New badge: {name}'**
  String aliveNewBadge(String name);

  /// No description provided for @badgesTitle.
  ///
  /// In en, this message translates to:
  /// **'My badges'**
  String get badgesTitle;

  /// No description provided for @mapBadges.
  ///
  /// In en, this message translates to:
  /// **'My badges'**
  String get mapBadges;

  /// No description provided for @badgeLocked.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get badgeLocked;

  /// No description provided for @badgeFirstDrawing.
  ///
  /// In en, this message translates to:
  /// **'First drawing'**
  String get badgeFirstDrawing;

  /// No description provided for @badgeFirstDrawingHow.
  ///
  /// In en, this message translates to:
  /// **'Your first drawing came alive.'**
  String get badgeFirstDrawingHow;

  /// No description provided for @badgeDrawings5.
  ///
  /// In en, this message translates to:
  /// **'Five drawings'**
  String get badgeDrawings5;

  /// No description provided for @badgeDrawings5How.
  ///
  /// In en, this message translates to:
  /// **'Five of your drawings came alive.'**
  String get badgeDrawings5How;

  /// No description provided for @badgeDrawings20.
  ///
  /// In en, this message translates to:
  /// **'Twenty drawings'**
  String get badgeDrawings20;

  /// No description provided for @badgeDrawings20How.
  ///
  /// In en, this message translates to:
  /// **'Twenty of your drawings came alive.'**
  String get badgeDrawings20How;

  /// No description provided for @badgeOwn3.
  ///
  /// In en, this message translates to:
  /// **'Big imagination'**
  String get badgeOwn3;

  /// No description provided for @badgeOwn3How.
  ///
  /// In en, this message translates to:
  /// **'Three drawings of your very own came alive.'**
  String get badgeOwn3How;

  /// No description provided for @badgeQuests3.
  ///
  /// In en, this message translates to:
  /// **'Task star'**
  String get badgeQuests3;

  /// No description provided for @badgeQuests3How.
  ///
  /// In en, this message translates to:
  /// **'You did the daily task three times.'**
  String get badgeQuests3How;

  /// No description provided for @badgeQuests10.
  ///
  /// In en, this message translates to:
  /// **'Task champion'**
  String get badgeQuests10;

  /// No description provided for @badgeQuests10How.
  ///
  /// In en, this message translates to:
  /// **'You did the daily task ten times.'**
  String get badgeQuests10How;

  /// No description provided for @badgeWorld10.
  ///
  /// In en, this message translates to:
  /// **'World builder'**
  String get badgeWorld10;

  /// No description provided for @badgeWorld10How.
  ///
  /// In en, this message translates to:
  /// **'Ten drawings live in your world.'**
  String get badgeWorld10How;

  /// No description provided for @badgePath.
  ///
  /// In en, this message translates to:
  /// **'{path} master'**
  String badgePath(String path);

  /// No description provided for @badgePathHow.
  ///
  /// In en, this message translates to:
  /// **'You finished every {path} lesson.'**
  String badgePathHow(String path);

  /// No description provided for @artBookButton.
  ///
  /// In en, this message translates to:
  /// **'{year} art book (PDF)'**
  String artBookButton(String year);

  /// No description provided for @artBookHint.
  ///
  /// In en, this message translates to:
  /// **'Every drawing of the year in a book to print and keep.'**
  String get artBookHint;

  /// No description provided for @artBookYear.
  ///
  /// In en, this message translates to:
  /// **'Drawings of {year}'**
  String artBookYear(String year);

  /// No description provided for @artBookOwn.
  ///
  /// In en, this message translates to:
  /// **'My own drawing'**
  String get artBookOwn;

  /// No description provided for @artBookSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 drawing} other{{count} drawings}}'**
  String artBookSummary(int count);

  /// No description provided for @artBookClosing.
  ///
  /// In en, this message translates to:
  /// **'Keep on drawing!'**
  String get artBookClosing;

  /// No description provided for @artBookMaking.
  ///
  /// In en, this message translates to:
  /// **'Making the book…'**
  String get artBookMaking;

  /// No description provided for @artBookFailed.
  ///
  /// In en, this message translates to:
  /// **'The book could not be made.'**
  String get artBookFailed;

  /// No description provided for @artBookShareText.
  ///
  /// In en, this message translates to:
  /// **'A year of drawings, made with Hayalo.'**
  String get artBookShareText;

  /// No description provided for @linkPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get linkPrivacyPolicy;

  /// No description provided for @linkTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get linkTerms;

  /// No description provided for @paywallFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase could not be completed.'**
  String get paywallFailed;

  /// No description provided for @paywallPending.
  ///
  /// In en, this message translates to:
  /// **'The purchase is waiting for approval. The drawings open as soon as it goes through.'**
  String get paywallPending;

  /// No description provided for @photoSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The drawing could not be saved. The device may be full.'**
  String get photoSaveFailed;

  /// No description provided for @artworkDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete drawing'**
  String get artworkDelete;

  /// No description provided for @artworkDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this drawing?'**
  String get artworkDeleteTitle;

  /// No description provided for @artworkDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'It will be deleted from this device, and from My World. This cannot be undone.'**
  String get artworkDeleteBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'en',
    'id',
    'it',
    'ja',
    'ko',
    'pl',
    'tr',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pl':
      return AppLocalizationsPl();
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
