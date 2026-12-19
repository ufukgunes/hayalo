// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Hayalo';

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
      'Hayalo gerçek kâğıt ve kalemle kullanılır. Çocuğunuz her adımı ekranda izler ve kâğıda çizer.';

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
  String get interestCute => 'Sevimli nesneler';

  @override
  String get interestDinosaurs => 'Dinozorlar';

  @override
  String get interestSpace => 'Uzay';

  @override
  String get interestFairy => 'Masallar';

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
  String get profileDelete => 'Profili sil';

  @override
  String get profileDeleteTitle => 'Bu profil silinsin mi?';

  @override
  String profileDeleteBody(String name) {
    return '$name adlı profilin çizimleri, ilerlemesi ve Benim Dünyam bu cihazdan silinir. Bu işlem geri alınamaz.';
  }

  @override
  String get profileDeleteConfirm => 'Sil';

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
      'Hayalo kamerayı yalnızca çocuğunuzun çizimlerinin fotoğrafını çekmek için kullanır. Fotoğraflar bu cihazda kalır; Hayalo onları hiçbir yere göndermez.';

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

  @override
  String get mapWorld => 'Benim Dünyam';

  @override
  String get worldEmpty =>
      'Çizimlerini buraya getir! Canlanınca \"Dünyama ekle\"ye dokun.';

  @override
  String get sceneOcean => 'Okyanus';

  @override
  String get sceneForest => 'Orman';

  @override
  String get sceneSky => 'Gökyüzü';

  @override
  String get sceneRoom => 'Oda';

  @override
  String get sceneValley => 'Dinozor Vadisi';

  @override
  String get sceneSpace => 'Uzay';

  @override
  String get sceneFairyland => 'Masal Diyarı';

  @override
  String get aliveAddWorld => 'Dünyama ekle';

  @override
  String get aliveSeeWorld => 'Dünyamda gör';

  @override
  String get parentTitle => 'Ebeveyn alanı';

  @override
  String get parentMinutesThisWeek => 'dakika çizim (bu hafta)';

  @override
  String get parentLessonsDone => 'öğrenilen çizim';

  @override
  String get parentSkills => 'Beceriler';

  @override
  String get parentNothingYet => 'Henüz yok.';

  @override
  String get parentThenNow => 'O zaman / şimdi';

  @override
  String get parentThenNowHint =>
      'Bir çizim en az 30 gün sonra tekrar yapıldığında ilki ve sonuncusu burada yan yana görünür.';

  @override
  String get parentThen => 'O zaman';

  @override
  String get parentNow => 'Şimdi';

  @override
  String get parentRecent => 'Son çizimler';

  @override
  String get parentUnlockAll => 'Tüm çizimleri aç';

  @override
  String get parentSubscribed => 'Tüm çizimler açık. Teşekkürler!';

  @override
  String get skillOval => 'Oval';

  @override
  String get skillTriangle => 'Üçgen';

  @override
  String get skillCircle => 'Daire';

  @override
  String get skillLine => 'Çizgi';

  @override
  String get skillCurve => 'Eğri';

  @override
  String get skillPattern => 'Desen';

  @override
  String get skillSymmetry => 'Simetri';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsLanguage => 'Dil';

  @override
  String get settingsSound => 'Seslendirme ve sesler';

  @override
  String get settingsNotifications => 'Günlük çizim hatırlatması';

  @override
  String get settingsNotificationsHint => 'Sonraki bir sürümde gelecek.';

  @override
  String get settingsProfiles => 'Çocuklar';

  @override
  String get settingsRestore => 'Satın almaları geri yükle';

  @override
  String get settingsRestoreAsked => 'Önceki satın almalar mağazadan istendi.';

  @override
  String get settingsRedeem => 'Teklif kodu kullan';

  @override
  String get settingsAccessCode => 'Erişim kodu';

  @override
  String get settingsAccessCodeWrong => 'Bu kod geçerli değil.';

  @override
  String get settingsPrivacy => 'Gizlilik';

  @override
  String get settingsPrivacyBody =>
      'Hayalo hiçbir veri toplamaz. Hesap, analiz ve reklam yoktur. Çizimler bu cihazda kalır; yalnızca bir ebeveyn telefonun paylaşım menüsüyle paylaşırsa cihazdan çıkar. Tek ağ trafiği App Store veya Google Play üzerinden yapılan satın almalardır.';

  @override
  String get paywallTitle => 'Hayalo\'nun tamamı ailenize';

  @override
  String get paywallFirstTitle => 'Çocuğunuz ilk çizimini bitirdi!';

  @override
  String get paywallThanks => 'Teşekkürler! Bütün çizimler artık açık.';

  @override
  String get paywallPointLessons =>
      'Bütün çizim yolları ve gelen yeni çizimler';

  @override
  String get paywallPointProfiles => 'Bu cihazda 5 çocuğa kadar';

  @override
  String get paywallPointNoAds => 'Hiçbir zaman reklam yok';

  @override
  String get paywallPointOffline =>
      'İnternetsiz çalışır; çizimler cihazda kalır';

  @override
  String get paywallStoreUnavailable =>
      'Mağazaya şu an ulaşılamıyor. Ücretsiz çizimler açık kalmaya devam ediyor.';

  @override
  String get paywallYearly => 'Yıllık';

  @override
  String get paywallMonthly => 'Aylık';

  @override
  String get paywallLifetime => 'Ömür boyu (tek ödeme)';

  @override
  String get paywallTrial => '7 gün ücretsiz, sonra yıllık';

  @override
  String get paywallLegal =>
      'Abonelikler otomatik yenilenir; mağaza hesabı ayarlarından istediğiniz zaman iptal edilebilir.';

  @override
  String gateWords(String words) {
    return 'Bu sayıyı rakamla yaz: $words';
  }

  @override
  String get gateHundreds =>
      'yüz, iki yüz, üç yüz, dört yüz, beş yüz, altı yüz, yedi yüz, sekiz yüz, dokuz yüz';

  @override
  String get gateTens =>
      'on, yirmi, otuz, kırk, elli, altmış, yetmiş, seksen, doksan';

  @override
  String get gateTeens =>
      'on bir, on iki, on üç, on dört, on beş, on altı, on yedi, on sekiz, on dokuz';

  @override
  String get gateOnes => 'bir, iki, üç, dört, beş, altı, yedi, sekiz, dokuz';

  @override
  String get gateTensJoin => ' ';

  @override
  String get reviewTitle => 'Hayalo\'yu beğendiniz mi?';

  @override
  String get reviewBody =>
      'Çocuğunuz üç çizimini canlandırdı. Kısa bir değerlendirme, başka ailelerin Hayalo\'yu bulmasına yardım eder.';

  @override
  String get reviewYes => 'Değerlendir';

  @override
  String get reviewLater => 'Şimdi değil';

  @override
  String get share => 'Paylaş';

  @override
  String get clipMaking => 'Video hazırlanıyor…';

  @override
  String get clipTagline => 'Çiz, canlansın.';

  @override
  String get shareText => 'Kâğıda çizildi, Hayalo ile canlandı.';

  @override
  String get clipFailed => 'Video hazırlanamadı.';

  @override
  String get skillSquare => 'Kareler';

  @override
  String get skillArc => 'Yaylar';

  @override
  String get skillWavyLine => 'Dalgalı çizgiler';

  @override
  String get skillZigzag => 'Zikzaklar';

  @override
  String get skillSpiral => 'Sarmallar';

  @override
  String get skillStar => 'Yıldızlar';

  @override
  String get questTitle => 'Günün görevi';

  @override
  String questLesson(String title) {
    return 'Bugünün çizimi: $title';
  }

  @override
  String get questOwn => 'Hayalindeki bir şeyi çiz, sonra fotoğrafını çek!';

  @override
  String get questHint => 'Çizimin canlanınca görev tamamlanır.';

  @override
  String get questStart => 'Başla';

  @override
  String get questDone => 'Tamam!';

  @override
  String questStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün üst üste',
      one: '1 gün üst üste',
    );
    return '$_temp0';
  }

  @override
  String get aliveQuestDone => 'Günün görevini tamamladın!';

  @override
  String aliveNewBadge(String name) {
    return 'Yeni rozet: $name';
  }

  @override
  String get badgesTitle => 'Rozetlerim';

  @override
  String get mapBadges => 'Rozetlerim';

  @override
  String get badgeLocked => 'Henüz değil';

  @override
  String get badgeFirstDrawing => 'İlk çizim';

  @override
  String get badgeFirstDrawingHow => 'İlk çizimin canlandı.';

  @override
  String get badgeDrawings5 => 'Beş çizim';

  @override
  String get badgeDrawings5How => 'Beş çizimin canlandı.';

  @override
  String get badgeDrawings20 => 'Yirmi çizim';

  @override
  String get badgeDrawings20How => 'Yirmi çizimin canlandı.';

  @override
  String get badgeOwn3 => 'Kocaman hayal gücü';

  @override
  String get badgeOwn3How => 'Kendi hayalinden üç çizimin canlandı.';

  @override
  String get badgeQuests3 => 'Görev yıldızı';

  @override
  String get badgeQuests3How => 'Günün görevini üç kez tamamladın.';

  @override
  String get badgeQuests10 => 'Görev şampiyonu';

  @override
  String get badgeQuests10How => 'Günün görevini on kez tamamladın.';

  @override
  String get badgeWorld10 => 'Dünya kurucu';

  @override
  String get badgeWorld10How => 'Dünyanda on çizim yaşıyor.';

  @override
  String badgePath(String path) {
    return '$path ustası';
  }

  @override
  String badgePathHow(String path) {
    return '$path yolunun bütün derslerini bitirdin.';
  }

  @override
  String artBookButton(String year) {
    return '$year sanat kitabı (PDF)';
  }

  @override
  String get artBookHint =>
      'Yılın bütün çizimleri, yazdırılıp saklanacak bir kitapta.';

  @override
  String artBookYear(String year) {
    return '$year çizimleri';
  }

  @override
  String get artBookOwn => 'Kendi çizimim';

  @override
  String artBookSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count çizim',
      one: '1 çizim',
    );
    return '$_temp0';
  }

  @override
  String get artBookClosing => 'Çizmeye devam!';

  @override
  String get artBookMaking => 'Kitap hazırlanıyor…';

  @override
  String get artBookFailed => 'Kitap hazırlanamadı.';

  @override
  String get artBookShareText => 'Hayalo ile çizilmiş bir yıl.';

  @override
  String get linkPrivacyPolicy => 'Gizlilik politikası';

  @override
  String get linkTerms => 'Kullanım koşulları';

  @override
  String get paywallFailed => 'Satın alma tamamlanamadı.';

  @override
  String get paywallPending =>
      'Satın alma onay bekliyor. Onaylanınca çizimler açılır.';

  @override
  String get photoSaveFailed =>
      'Çizim kaydedilemedi. Cihazın depolama alanı dolmuş olabilir.';

  @override
  String get artworkDelete => 'Çizimi sil';

  @override
  String get artworkDeleteTitle => 'Bu çizim silinsin mi?';

  @override
  String get artworkDeleteBody =>
      'Çizim bu cihazdan ve Benim Dünyam\'dan silinir. Bu işlem geri alınamaz.';
}
