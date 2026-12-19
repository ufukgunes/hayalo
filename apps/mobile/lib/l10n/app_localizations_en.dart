// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hayalo';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get cancel => 'Cancel';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Save';

  @override
  String get close => 'Close';

  @override
  String get onboardingLanguageTitle => 'Choose your language';

  @override
  String get onboardingPaperTitle => 'Grab paper and a pencil!';

  @override
  String get onboardingPaperBody =>
      'Hayalo is used with real paper and a real pencil. Your child watches each step on the screen and draws it on paper.';

  @override
  String get onboardingProfileTitle => 'Who is drawing?';

  @override
  String get onboardingInterestsTitle => 'What do you like to draw?';

  @override
  String get onboardingInterestsHint => 'Pick as many as you like.';

  @override
  String get onboardingStart => 'Start drawing';

  @override
  String get interestSea => 'Sea';

  @override
  String get interestAnimals => 'Animals';

  @override
  String get interestCute => 'Cute things';

  @override
  String get interestDinosaurs => 'Dinosaurs';

  @override
  String get interestSpace => 'Space';

  @override
  String get interestFairy => 'Fairy tales';

  @override
  String get profileName => 'Name';

  @override
  String get profileAvatar => 'Pick a friend';

  @override
  String get profileAge => 'Age';

  @override
  String get profileLeftHanded => 'Left-handed';

  @override
  String get profileLeftHandedHint =>
      'Drawings are mirrored so the drawing hand does not cover the lines.';

  @override
  String get profilePickTitle => 'Who is drawing today?';

  @override
  String get profileAdd => 'Add';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileNew => 'New profile';

  @override
  String get profileDelete => 'Delete profile';

  @override
  String get profileDeleteTitle => 'Delete this profile?';

  @override
  String profileDeleteBody(String name) {
    return '$name\'s drawings, progress and My World will be deleted from this device. This cannot be undone.';
  }

  @override
  String get profileDeleteConfirm => 'Delete';

  @override
  String get mapGallery => 'My drawings';

  @override
  String get mapSwitchProfile => 'Switch profile';

  @override
  String get mapLessonLocked => 'Finish the drawing before this one first.';

  @override
  String get mapComingSoon => 'New drawings are coming soon!';

  @override
  String get mapEmpty => 'No drawings to learn yet.';

  @override
  String playerStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get playerPrevious => 'Previous step';

  @override
  String get playerNext => 'Next step';

  @override
  String get playerReplay => 'Show again';

  @override
  String get playerDone => 'I\'m done!';

  @override
  String get playerSoundOn => 'Sound on';

  @override
  String get playerSoundOff => 'Sound off';

  @override
  String get playerSpeed => 'Speed';

  @override
  String get playerLessonMissing => 'This drawing is not available.';

  @override
  String doneTitle(String name) {
    return 'Great job, $name!';
  }

  @override
  String get doneBody =>
      'You finished your drawing. Take a photo and watch it come alive!';

  @override
  String get doneTakePhoto => 'Take a photo';

  @override
  String get doneBackToMap => 'Back to the map';

  @override
  String get galleryTitle => 'My drawings';

  @override
  String get galleryEmpty =>
      'Your drawings will live here. Take a photo of one!';

  @override
  String get galleryAdd => 'Add a photo';

  @override
  String get galleryFreeDrawing => 'My own drawing';

  @override
  String get gateTitle => 'Grown-ups only';

  @override
  String get gateBody => 'Please ask a grown-up to solve this.';

  @override
  String gateQuestion(int a, int b) {
    return '$a × $b = ?';
  }

  @override
  String get gateAnswer => 'Answer';

  @override
  String get gateWrong => 'That is not right. Try this one.';

  @override
  String get cameraExplainTitle => 'Camera access';

  @override
  String get cameraExplainBody =>
      'Hayalo uses the camera only to take photos of your child\'s drawings. Photos stay on this device; Hayalo never sends them anywhere.';

  @override
  String get cameraExplainContinue => 'Continue';

  @override
  String get cameraUnavailable =>
      'The camera could not be opened. Check the camera permission in the device settings.';

  @override
  String get cameraHint => 'Fit the whole paper inside the frame.';

  @override
  String get cameraShutter => 'Take photo';

  @override
  String get processingTitle => 'Bringing your drawing to life…';

  @override
  String get aliveTitle => 'Your drawing came alive!';

  @override
  String alivePraise(String name) {
    return 'What a great drawing, $name!';
  }

  @override
  String get aliveAgain => 'Draw again';

  @override
  String get aliveContinue => 'Continue';

  @override
  String get cornersHint =>
      'I could not find the paper. Drag the four dots to its corners.';

  @override
  String get cornersSkip => 'Keep it like this';

  @override
  String get playerTrace => 'Trace on paper with the camera';

  @override
  String get traceHint =>
      'Lean the phone on a glass so the camera looks down at your paper. Drag and pinch the lines to fit it.';

  @override
  String get traceOpacity => 'Line strength';

  @override
  String get traceLock => 'Lock the screen';

  @override
  String get traceUnlock => 'Hold to unlock';

  @override
  String get mapWorld => 'My World';

  @override
  String get worldEmpty =>
      'Bring your drawings here! Tap \"Add to my world\" when one comes alive.';

  @override
  String get sceneOcean => 'Ocean';

  @override
  String get sceneForest => 'Forest';

  @override
  String get sceneSky => 'Sky';

  @override
  String get sceneRoom => 'Room';

  @override
  String get sceneValley => 'Dino Valley';

  @override
  String get sceneSpace => 'Space';

  @override
  String get sceneFairyland => 'Fairyland';

  @override
  String get aliveAddWorld => 'Add to my world';

  @override
  String get aliveSeeWorld => 'See it in my world';

  @override
  String get parentTitle => 'Parents';

  @override
  String get parentMinutesThisWeek => 'minutes drawing this week';

  @override
  String get parentLessonsDone => 'drawings learned';

  @override
  String get parentSkills => 'Skills';

  @override
  String get parentNothingYet => 'Nothing yet.';

  @override
  String get parentThenNow => 'Then / now';

  @override
  String get parentThenNowHint =>
      'When a drawing is made again at least 30 days later, the first and the latest appear here side by side.';

  @override
  String get parentThen => 'Then';

  @override
  String get parentNow => 'Now';

  @override
  String get parentRecent => 'Recent drawings';

  @override
  String get parentUnlockAll => 'Unlock all drawings';

  @override
  String get parentSubscribed => 'All drawings are unlocked. Thank you!';

  @override
  String get skillOval => 'Ovals';

  @override
  String get skillTriangle => 'Triangles';

  @override
  String get skillCircle => 'Circles';

  @override
  String get skillLine => 'Lines';

  @override
  String get skillCurve => 'Curves';

  @override
  String get skillPattern => 'Patterns';

  @override
  String get skillSymmetry => 'Symmetry';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsSound => 'Narration and sounds';

  @override
  String get settingsNotifications => 'Daily drawing reminder';

  @override
  String get settingsNotificationsHint => 'Coming in a later version.';

  @override
  String get settingsProfiles => 'Children';

  @override
  String get settingsRestore => 'Restore purchases';

  @override
  String get settingsRestoreAsked => 'Asked the store for earlier purchases.';

  @override
  String get settingsRedeem => 'Redeem an offer code';

  @override
  String get settingsAccessCode => 'Access code';

  @override
  String get settingsAccessCodeWrong => 'That code is not valid.';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyBody =>
      'Hayalo collects no data. There is no account, no analytics and no advertising. Drawings stay on this device; one leaves it only when a parent shares it through the phone\'s share menu. The only network traffic is purchases through the App Store or Google Play.';

  @override
  String get paywallTitle => 'All of Hayalo for your family';

  @override
  String get paywallFirstTitle => 'Your child finished their first drawing!';

  @override
  String get paywallThanks => 'Thank you! Every drawing is open now.';

  @override
  String get paywallPointLessons =>
      'Every drawing path, and new drawings as they come';

  @override
  String get paywallPointProfiles => 'Up to 5 children on this device';

  @override
  String get paywallPointNoAds => 'No ads, ever';

  @override
  String get paywallPointOffline =>
      'Works offline; drawings stay on the device';

  @override
  String get paywallStoreUnavailable =>
      'The store cannot be reached right now. The free drawings stay open.';

  @override
  String get paywallYearly => 'Yearly';

  @override
  String get paywallMonthly => 'Monthly';

  @override
  String get paywallLifetime => 'Forever (one payment)';

  @override
  String get paywallTrial => '7 days free, then yearly';

  @override
  String get paywallLegal =>
      'Subscriptions renew automatically and can be cancelled any time in the store account settings.';

  @override
  String gateWords(String words) {
    return 'Type this number in digits: $words';
  }

  @override
  String get gateHundreds =>
      'one hundred, two hundred, three hundred, four hundred, five hundred, six hundred, seven hundred, eight hundred, nine hundred';

  @override
  String get gateTens =>
      'ten, twenty, thirty, forty, fifty, sixty, seventy, eighty, ninety';

  @override
  String get gateTeens =>
      'eleven, twelve, thirteen, fourteen, fifteen, sixteen, seventeen, eighteen, nineteen';

  @override
  String get gateOnes => 'one, two, three, four, five, six, seven, eight, nine';

  @override
  String get gateTensJoin => '-';

  @override
  String get reviewTitle => 'Enjoying Hayalo?';

  @override
  String get reviewBody =>
      'Your child has brought three drawings to life. A short rating helps other families find Hayalo.';

  @override
  String get reviewYes => 'Rate Hayalo';

  @override
  String get reviewLater => 'Not now';

  @override
  String get share => 'Share';

  @override
  String get clipMaking => 'Making the video…';

  @override
  String get clipTagline => 'Draw it. Watch it come alive.';

  @override
  String get shareText => 'Drawn on paper, brought to life with Hayalo.';

  @override
  String get clipFailed => 'The video could not be made.';

  @override
  String get skillSquare => 'Squares';

  @override
  String get skillArc => 'Arcs';

  @override
  String get skillWavyLine => 'Wavy lines';

  @override
  String get skillZigzag => 'Zigzags';

  @override
  String get skillSpiral => 'Spirals';

  @override
  String get skillStar => 'Stars';

  @override
  String get questTitle => 'Today\'s task';

  @override
  String questLesson(String title) {
    return 'Today\'s drawing: $title';
  }

  @override
  String get questOwn => 'Draw anything you like, then take a photo of it!';

  @override
  String get questHint => 'It is done when your drawing comes alive.';

  @override
  String get questStart => 'Start';

  @override
  String get questDone => 'Done!';

  @override
  String questStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String get aliveQuestDone => 'You did today\'s task!';

  @override
  String aliveNewBadge(String name) {
    return 'New badge: $name';
  }

  @override
  String get badgesTitle => 'My badges';

  @override
  String get mapBadges => 'My badges';

  @override
  String get badgeLocked => 'Not yet';

  @override
  String get badgeFirstDrawing => 'First drawing';

  @override
  String get badgeFirstDrawingHow => 'Your first drawing came alive.';

  @override
  String get badgeDrawings5 => 'Five drawings';

  @override
  String get badgeDrawings5How => 'Five of your drawings came alive.';

  @override
  String get badgeDrawings20 => 'Twenty drawings';

  @override
  String get badgeDrawings20How => 'Twenty of your drawings came alive.';

  @override
  String get badgeOwn3 => 'Big imagination';

  @override
  String get badgeOwn3How => 'Three drawings of your very own came alive.';

  @override
  String get badgeQuests3 => 'Task star';

  @override
  String get badgeQuests3How => 'You did the daily task three times.';

  @override
  String get badgeQuests10 => 'Task champion';

  @override
  String get badgeQuests10How => 'You did the daily task ten times.';

  @override
  String get badgeWorld10 => 'World builder';

  @override
  String get badgeWorld10How => 'Ten drawings live in your world.';

  @override
  String badgePath(String path) {
    return '$path master';
  }

  @override
  String badgePathHow(String path) {
    return 'You finished every $path lesson.';
  }

  @override
  String artBookButton(String year) {
    return '$year art book (PDF)';
  }

  @override
  String get artBookHint =>
      'Every drawing of the year in a book to print and keep.';

  @override
  String artBookYear(String year) {
    return 'Drawings of $year';
  }

  @override
  String get artBookOwn => 'My own drawing';

  @override
  String artBookSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count drawings',
      one: '1 drawing',
    );
    return '$_temp0';
  }

  @override
  String get artBookClosing => 'Keep on drawing!';

  @override
  String get artBookMaking => 'Making the book…';

  @override
  String get artBookFailed => 'The book could not be made.';

  @override
  String get artBookShareText => 'A year of drawings, made with Hayalo.';

  @override
  String get linkPrivacyPolicy => 'Privacy policy';

  @override
  String get linkTerms => 'Terms of use';

  @override
  String get paywallFailed => 'The purchase could not be completed.';

  @override
  String get paywallPending =>
      'The purchase is waiting for approval. The drawings open as soon as it goes through.';

  @override
  String get photoSaveFailed =>
      'The drawing could not be saved. The device may be full.';

  @override
  String get artworkDelete => 'Delete drawing';

  @override
  String get artworkDeleteTitle => 'Delete this drawing?';

  @override
  String get artworkDeleteBody =>
      'It will be deleted from this device, and from My World. This cannot be undone.';
}
