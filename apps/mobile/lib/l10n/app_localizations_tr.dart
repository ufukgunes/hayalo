// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Kalemo';

  @override
  String get next => 'İleri';

  @override
  String get back => 'Geri';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get ok => 'Tamam';

  @override
  String get save => 'Kaydet';

  @override
  String get close => 'Kapat';

  @override
  String get onboardingLanguageTitle => 'Dilini seç';

  @override
  String get onboardingPaperTitle => 'Kâğıt ve kalemini al!';

  @override
  String get onboardingPaperBody =>
      'Kalemo gerçek kâğıt ve kalemle kullanılır. Çocuğunuz her adımı ekranda izler ve kâğıda çizer.';

  @override
  String get onboardingProfileTitle => 'Kim çizecek?';

  @override
  String get onboardingInterestsTitle => 'Ne çizmeyi seversin?';

  @override
  String get onboardingInterestsHint => 'İstediğin kadar seçebilirsin.';

  @override
  String get onboardingStart => 'Çizmeye başla';

  @override
  String get interestSea => 'Deniz';

  @override
  String get interestAnimals => 'Hayvanlar';

  @override
  String get interestCute => 'Sevimli şeyler';

  @override
  String get profileName => 'Ad';

  @override
  String get profileAvatar => 'Bir arkadaş seç';

  @override
  String get profileAge => 'Yaş';

  @override
  String get profileLeftHanded => 'Solak';

  @override
  String get profileLeftHandedHint =>
      'Çizimler aynalanır; böylece çizen el çizgilerin üstünü kapatmaz.';

  @override
  String get profilePickTitle => 'Bugün kim çiziyor?';

  @override
  String get profileAdd => 'Ekle';

  @override
  String get profileEdit => 'Profili düzenle';

  @override
  String get profileNew => 'Yeni profil';

  @override
  String get mapGallery => 'Çizimlerim';

  @override
  String get mapSwitchProfile => 'Profil değiştir';

  @override
  String get mapLessonLocked => 'Önce bundan önceki çizimi bitir.';

  @override
  String get mapComingSoon => 'Yeni çizimler çok yakında!';

  @override
  String get mapEmpty => 'Henüz öğrenilecek çizim yok.';

  @override
  String playerStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get playerPrevious => 'Önceki adım';

  @override
  String get playerNext => 'Sonraki adım';

  @override
  String get playerReplay => 'Tekrar göster';

  @override
  String get playerDone => 'Bitirdim!';

  @override
  String get playerSoundOn => 'Ses açık';

  @override
  String get playerSoundOff => 'Ses kapalı';

  @override
  String get playerSpeed => 'Hız';

  @override
  String get playerLessonMissing => 'Bu çizim şu anda yok.';

  @override
  String doneTitle(String name) {
    return 'Harikasın, $name!';
  }

  @override
  String get doneBody => 'Çizimini bitirdin. Fotoğrafını çek, canlansın!';

  @override
  String get doneTakePhoto => 'Fotoğraf çek';

  @override
  String get doneBackToMap => 'Haritaya dön';

  @override
  String get galleryTitle => 'Çizimlerim';

  @override
  String get galleryEmpty =>
      'Çizimlerin burada duracak. Birinin fotoğrafını çek!';

  @override
  String get galleryAdd => 'Fotoğraf ekle';

  @override
  String get galleryFreeDrawing => 'Kendi çizimim';

  @override
  String get gateTitle => 'Sadece yetişkinler';

  @override
  String get gateBody => 'Lütfen bir yetişkinden bunu çözmesini iste.';

  @override
  String gateQuestion(int a, int b) {
    return '$a × $b = ?';
  }

  @override
  String get gateAnswer => 'Cevap';

  @override
  String get gateWrong => 'Doğru değil. Bunu dene.';

  @override
  String get cameraExplainTitle => 'Kamera erişimi';

  @override
  String get cameraExplainBody =>
      'Kalemo kamerayı yalnızca çocuğunuzun çizimlerinin fotoğrafını çekmek için kullanır. Fotoğraflar bu cihazda kalır, hiçbir yere gönderilmez.';

  @override
  String get cameraExplainContinue => 'Devam';

  @override
  String get cameraUnavailable =>
      'Kamera açılamadı. Cihaz ayarlarından kamera iznini kontrol edin.';

  @override
  String get cameraHint => 'Kâğıdın tamamını çerçeveye sığdır.';

  @override
  String get cameraShutter => 'Fotoğraf çek';

  @override
  String get processingTitle => 'Çizimin canlanıyor…';

  @override
  String get aliveTitle => 'Çizimin canlandı!';

  @override
  String alivePraise(String name) {
    return 'Harika çizmişsin, $name!';
  }

  @override
  String get aliveAgain => 'Tekrar çiz';

  @override
  String get aliveContinue => 'Devam';

  @override
  String get cornersHint =>
      'Kâğıdı bulamadım. Dört noktayı kâğıdın köşelerine sürükle.';

  @override
  String get cornersSkip => 'Böyle kalsın';

  @override
  String get playerTrace => 'Kamerayla kâğıtta iz sür';

  @override
  String get traceHint =>
      'Telefonu bir bardağa yasla, kamera kâğıdına baksın. Çizgileri parmaklarınla kaydırıp kâğıda göre büyüt.';

  @override
  String get traceOpacity => 'Çizgi koyuluğu';

  @override
  String get traceLock => 'Ekranı kilitle';

  @override
  String get traceUnlock => 'Açmak için basılı tut';
}
