// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Hayalo';

  @override
  String get next => 'Lanjut';

  @override
  String get back => 'Kembali';

  @override
  String get cancel => 'Batal';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Simpan';

  @override
  String get close => 'Tutup';

  @override
  String get onboardingLanguageTitle => 'Pilih bahasa';

  @override
  String get onboardingPaperTitle => 'Siapkan kertas dan pensil!';

  @override
  String get onboardingPaperBody =>
      'Hayalo dipakai dengan kertas dan pensil sungguhan. Anak melihat setiap langkah di layar lalu menggambarnya di kertas.';

  @override
  String get onboardingProfileTitle => 'Siapa yang menggambar?';

  @override
  String get onboardingInterestsTitle => 'Kamu suka menggambar apa?';

  @override
  String get onboardingInterestsHint => 'Pilih sebanyak yang kamu mau.';

  @override
  String get onboardingStart => 'Mulai menggambar';

  @override
  String get interestSea => 'Laut';

  @override
  String get interestAnimals => 'Hewan';

  @override
  String get interestCute => 'Benda lucu';

  @override
  String get interestDinosaurs => 'Dinosaurus';

  @override
  String get interestSpace => 'Luar angkasa';

  @override
  String get interestFairy => 'Dongeng';

  @override
  String get profileName => 'Nama';

  @override
  String get profileAvatar => 'Pilih teman';

  @override
  String get profileAge => 'Usia';

  @override
  String get profileLeftHanded => 'Kidal';

  @override
  String get profileLeftHandedHint =>
      'Gambar dicerminkan supaya tangan yang menggambar tidak menutupi garis.';

  @override
  String get profilePickTitle => 'Siapa yang menggambar hari ini?';

  @override
  String get profileAdd => 'Tambah';

  @override
  String get profileEdit => 'Ubah profil';

  @override
  String get profileNew => 'Profil baru';

  @override
  String get profileDelete => 'Hapus profil';

  @override
  String get profileDeleteTitle => 'Hapus profil ini?';

  @override
  String profileDeleteBody(String name) {
    return 'Gambar, kemajuan, dan Duniaku milik $name akan dihapus dari perangkat ini. Ini tidak bisa dibatalkan.';
  }

  @override
  String get profileDeleteConfirm => 'Hapus';

  @override
  String get mapGallery => 'Gambarku';

  @override
  String get mapSwitchProfile => 'Ganti profil';

  @override
  String get mapLessonLocked => 'Selesaikan dulu gambar sebelumnya.';

  @override
  String get mapComingSoon => 'Gambar baru segera hadir!';

  @override
  String get mapEmpty => 'Belum ada gambar untuk dipelajari.';

  @override
  String playerStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get playerPrevious => 'Langkah sebelumnya';

  @override
  String get playerNext => 'Langkah berikutnya';

  @override
  String get playerReplay => 'Tunjukkan lagi';

  @override
  String get playerDone => 'Aku selesai!';

  @override
  String get playerSoundOn => 'Suara nyala';

  @override
  String get playerSoundOff => 'Suara mati';

  @override
  String get playerSpeed => 'Kecepatan';

  @override
  String get playerLessonMissing => 'Gambar ini tidak tersedia.';

  @override
  String doneTitle(String name) {
    return 'Hebat, $name!';
  }

  @override
  String get doneBody =>
      'Gambarmu sudah selesai. Ambil fotonya dan lihat gambarmu hidup!';

  @override
  String get doneTakePhoto => 'Ambil foto';

  @override
  String get doneBackToMap => 'Kembali ke peta';

  @override
  String get galleryTitle => 'Gambarku';

  @override
  String get galleryEmpty =>
      'Gambar-gambarmu akan tinggal di sini. Foto salah satunya!';

  @override
  String get galleryAdd => 'Tambah foto';

  @override
  String get galleryFreeDrawing => 'Gambarku sendiri';

  @override
  String get gateTitle => 'Khusus orang dewasa';

  @override
  String get gateBody => 'Minta orang dewasa untuk menjawab ini.';

  @override
  String gateQuestion(int a, int b) {
    return '$a × $b = ?';
  }

  @override
  String get gateAnswer => 'Jawaban';

  @override
  String get gateWrong => 'Belum benar. Coba yang ini.';

  @override
  String get cameraExplainTitle => 'Akses kamera';

  @override
  String get cameraExplainBody =>
      'Hayalo memakai kamera hanya untuk memotret gambar anak Anda. Foto tetap di perangkat ini; Hayalo tidak pernah mengirimkannya ke mana pun.';

  @override
  String get cameraExplainContinue => 'Lanjut';

  @override
  String get cameraUnavailable =>
      'Kamera tidak bisa dibuka. Periksa izin kamera di pengaturan perangkat.';

  @override
  String get cameraHint => 'Masukkan seluruh kertas ke dalam bingkai.';

  @override
  String get cameraShutter => 'Ambil foto';

  @override
  String get processingTitle => 'Gambarmu sedang dihidupkan…';

  @override
  String get aliveTitle => 'Gambarmu hidup!';

  @override
  String alivePraise(String name) {
    return 'Gambar yang bagus sekali, $name!';
  }

  @override
  String get aliveAgain => 'Gambar lagi';

  @override
  String get aliveContinue => 'Lanjut';

  @override
  String get cornersHint =>
      'Kertasnya tidak ketemu. Geser keempat titik ke sudut-sudut kertas.';

  @override
  String get cornersSkip => 'Biarkan begini';

  @override
  String get playerTrace => 'Jiplak di kertas dengan kamera';

  @override
  String get traceHint =>
      'Sandarkan ponsel ke gelas supaya kamera melihat ke kertas. Geser dan cubit garisnya agar pas.';

  @override
  String get traceOpacity => 'Ketebalan garis';

  @override
  String get traceLock => 'Kunci layar';

  @override
  String get traceUnlock => 'Tahan untuk membuka';

  @override
  String get mapWorld => 'Duniaku';

  @override
  String get worldEmpty =>
      'Bawa gambar-gambarmu ke sini! Ketuk \"Tambah ke duniaku\" saat gambarmu hidup.';

  @override
  String get sceneOcean => 'Lautan';

  @override
  String get sceneForest => 'Hutan';

  @override
  String get sceneSky => 'Langit';

  @override
  String get sceneRoom => 'Kamar';

  @override
  String get sceneValley => 'Lembah Dino';

  @override
  String get sceneSpace => 'Luar Angkasa';

  @override
  String get sceneFairyland => 'Negeri Dongeng';

  @override
  String get aliveAddWorld => 'Tambah ke duniaku';

  @override
  String get aliveSeeWorld => 'Lihat di duniaku';

  @override
  String get parentTitle => 'Orang tua';

  @override
  String get parentMinutesThisWeek => 'menit menggambar minggu ini';

  @override
  String get parentLessonsDone => 'gambar dipelajari';

  @override
  String get parentSkills => 'Keterampilan';

  @override
  String get parentNothingYet => 'Belum ada.';

  @override
  String get parentThenNow => 'Dulu / sekarang';

  @override
  String get parentThenNowHint =>
      'Jika sebuah gambar dibuat lagi minimal 30 hari kemudian, gambar pertama dan terbaru muncul di sini berdampingan.';

  @override
  String get parentThen => 'Dulu';

  @override
  String get parentNow => 'Sekarang';

  @override
  String get parentRecent => 'Gambar terbaru';

  @override
  String get parentUnlockAll => 'Buka semua gambar';

  @override
  String get parentSubscribed => 'Semua gambar sudah terbuka. Terima kasih!';

  @override
  String get skillOval => 'Oval';

  @override
  String get skillTriangle => 'Segitiga';

  @override
  String get skillCircle => 'Lingkaran';

  @override
  String get skillLine => 'Garis';

  @override
  String get skillCurve => 'Lengkungan';

  @override
  String get skillPattern => 'Pola';

  @override
  String get skillSymmetry => 'Simetri';

  @override
  String get settingsTitle => 'Pengaturan';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get settingsSound => 'Narasi dan suara';

  @override
  String get settingsNotifications => 'Pengingat menggambar harian';

  @override
  String get settingsNotificationsHint => 'Hadir di versi berikutnya.';

  @override
  String get settingsProfiles => 'Anak-anak';

  @override
  String get settingsRestore => 'Pulihkan pembelian';

  @override
  String get settingsRestoreAsked =>
      'Pembelian sebelumnya sudah diminta dari toko.';

  @override
  String get settingsRedeem => 'Tukarkan kode penawaran';

  @override
  String get settingsAccessCode => 'Kode akses';

  @override
  String get settingsAccessCodeWrong => 'Kode ini tidak valid.';

  @override
  String get settingsPrivacy => 'Privasi';

  @override
  String get settingsPrivacyBody =>
      'Hayalo tidak mengumpulkan data. Tidak ada akun, analitik, atau iklan. Gambar tetap di perangkat ini; gambar hanya keluar jika orang tua membagikannya lewat menu bagikan ponsel. Satu-satunya lalu lintas jaringan adalah pembelian lewat App Store atau Google Play.';

  @override
  String get paywallTitle => 'Seluruh Hayalo untuk keluarga Anda';

  @override
  String get paywallFirstTitle => 'Anak Anda menyelesaikan gambar pertamanya!';

  @override
  String get paywallThanks => 'Terima kasih! Semua gambar sekarang terbuka.';

  @override
  String get paywallPointLessons =>
      'Semua jalur menggambar, dan gambar baru saat tersedia';

  @override
  String get paywallPointProfiles => 'Hingga 5 anak di perangkat ini';

  @override
  String get paywallPointNoAds => 'Tanpa iklan, selamanya';

  @override
  String get paywallPointOffline =>
      'Bisa tanpa internet; gambar tetap di perangkat';

  @override
  String get paywallStoreUnavailable =>
      'Toko tidak dapat dihubungi sekarang. Gambar gratis tetap terbuka.';

  @override
  String get paywallYearly => 'Tahunan';

  @override
  String get paywallMonthly => 'Bulanan';

  @override
  String get paywallLifetime => 'Selamanya (sekali bayar)';

  @override
  String get paywallTrial => 'Gratis 7 hari, lalu tahunan';

  @override
  String get paywallLegal =>
      'Langganan diperpanjang otomatis dan dapat dibatalkan kapan saja di pengaturan akun toko.';

  @override
  String gateWords(String words) {
    return 'Ketik angka ini dengan digit: $words';
  }

  @override
  String get gateHundreds => '';

  @override
  String get gateTens => '';

  @override
  String get gateTeens => '';

  @override
  String get gateOnes => '';

  @override
  String get gateTensJoin => '';

  @override
  String get reviewTitle => 'Suka dengan Hayalo?';

  @override
  String get reviewBody =>
      'Anak Anda sudah menghidupkan tiga gambar. Ulasan singkat membantu keluarga lain menemukan Hayalo.';

  @override
  String get reviewYes => 'Beri nilai Hayalo';

  @override
  String get reviewLater => 'Nanti saja';

  @override
  String get share => 'Bagikan';

  @override
  String get clipMaking => 'Membuat video…';

  @override
  String get clipTagline => 'Gambar, lalu lihat ia hidup.';

  @override
  String get shareText => 'Digambar di kertas, dihidupkan dengan Hayalo.';

  @override
  String get clipFailed => 'Video tidak bisa dibuat.';

  @override
  String get skillSquare => 'Persegi';

  @override
  String get skillArc => 'Busur';

  @override
  String get skillWavyLine => 'Garis bergelombang';

  @override
  String get skillZigzag => 'Zigzag';

  @override
  String get skillSpiral => 'Spiral';

  @override
  String get skillStar => 'Bintang';

  @override
  String get questTitle => 'Tugas hari ini';

  @override
  String questLesson(String title) {
    return 'Gambar hari ini: $title';
  }

  @override
  String get questOwn => 'Gambar apa saja yang kamu suka, lalu potret!';

  @override
  String get questHint => 'Tugas selesai saat gambarmu hidup.';

  @override
  String get questStart => 'Mulai';

  @override
  String get questDone => 'Selesai!';

  @override
  String questStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari berturut-turut',
    );
    return '$_temp0';
  }

  @override
  String get aliveQuestDone => 'Kamu menyelesaikan tugas hari ini!';

  @override
  String aliveNewBadge(String name) {
    return 'Lencana baru: $name';
  }

  @override
  String get badgesTitle => 'Lencanaku';

  @override
  String get mapBadges => 'Lencanaku';

  @override
  String get badgeLocked => 'Belum';

  @override
  String get badgeFirstDrawing => 'Gambar pertama';

  @override
  String get badgeFirstDrawingHow => 'Gambar pertamamu hidup.';

  @override
  String get badgeDrawings5 => 'Lima gambar';

  @override
  String get badgeDrawings5How => 'Lima gambarmu sudah hidup.';

  @override
  String get badgeDrawings20 => 'Dua puluh gambar';

  @override
  String get badgeDrawings20How => 'Dua puluh gambarmu sudah hidup.';

  @override
  String get badgeOwn3 => 'Imajinasi besar';

  @override
  String get badgeOwn3How => 'Tiga gambar buatanmu sendiri sudah hidup.';

  @override
  String get badgeQuests3 => 'Bintang tugas';

  @override
  String get badgeQuests3How => 'Kamu menyelesaikan tugas harian tiga kali.';

  @override
  String get badgeQuests10 => 'Juara tugas';

  @override
  String get badgeQuests10How =>
      'Kamu menyelesaikan tugas harian sepuluh kali.';

  @override
  String get badgeWorld10 => 'Pembangun dunia';

  @override
  String get badgeWorld10How => 'Sepuluh gambar tinggal di duniamu.';

  @override
  String badgePath(String path) {
    return 'Ahli $path';
  }

  @override
  String badgePathHow(String path) {
    return 'Kamu menyelesaikan semua pelajaran $path.';
  }

  @override
  String artBookButton(String year) {
    return 'Buku seni $year (PDF)';
  }

  @override
  String get artBookHint =>
      'Semua gambar tahun ini dalam satu buku untuk dicetak dan disimpan.';

  @override
  String artBookYear(String year) {
    return 'Gambar tahun $year';
  }

  @override
  String get artBookOwn => 'Gambarku sendiri';

  @override
  String artBookSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gambar',
    );
    return '$_temp0';
  }

  @override
  String get artBookClosing => 'Terus menggambar!';

  @override
  String get artBookMaking => 'Membuat buku…';

  @override
  String get artBookFailed => 'Buku tidak bisa dibuat.';

  @override
  String get artBookShareText => 'Setahun penuh gambar, dibuat dengan Hayalo.';

  @override
  String get linkPrivacyPolicy => 'Kebijakan privasi';

  @override
  String get linkTerms => 'Ketentuan penggunaan';

  @override
  String get paywallFailed => 'Pembelian tidak dapat diselesaikan.';

  @override
  String get paywallPending =>
      'Pembelian menunggu persetujuan. Gambar akan terbuka setelah disetujui.';

  @override
  String get photoSaveFailed =>
      'Gambar tidak dapat disimpan. Penyimpanan perangkat mungkin penuh.';

  @override
  String get artworkDelete => 'Hapus gambar';

  @override
  String get artworkDeleteTitle => 'Hapus gambar ini?';

  @override
  String get artworkDeleteBody =>
      'Gambar akan dihapus dari perangkat ini dan dari Duniaku. Ini tidak bisa dibatalkan.';
}
