// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Kalemo';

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
      'Kalemo is used with real paper and a real pencil. Your child watches each step on the screen and draws it on paper.';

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
      'Kalemo uses the camera only to take photos of your child\'s drawings. Photos stay on this device and are never sent anywhere.';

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
}
