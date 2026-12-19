// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Hayalo';

  @override
  String get next => 'Dalej';

  @override
  String get back => 'Wstecz';

  @override
  String get cancel => 'Anuluj';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Zapisz';

  @override
  String get close => 'Zamknij';

  @override
  String get onboardingLanguageTitle => 'Wybierz język';

  @override
  String get onboardingPaperTitle => 'Weź kartkę i ołówek!';

  @override
  String get onboardingPaperBody =>
      'Z Hayalo rysuje się prawdziwym ołówkiem na prawdziwym papierze. Dziecko ogląda każdy krok na ekranie i rysuje go na kartce.';

  @override
  String get onboardingProfileTitle => 'Kto rysuje?';

  @override
  String get onboardingInterestsTitle => 'Co lubisz rysować?';

  @override
  String get onboardingInterestsHint => 'Wybierz, ile chcesz.';

  @override
  String get onboardingStart => 'Zaczynamy rysować';

  @override
  String get interestSea => 'Morze';

  @override
  String get interestAnimals => 'Zwierzęta';

  @override
  String get interestCute => 'Urocze rzeczy';

  @override
  String get interestDinosaurs => 'Dinozaury';

  @override
  String get interestSpace => 'Kosmos';

  @override
  String get interestFairy => 'Baśnie';

  @override
  String get profileName => 'Imię';

  @override
  String get profileAvatar => 'Wybierz przyjaciela';

  @override
  String get profileAge => 'Wiek';

  @override
  String get profileLeftHanded => 'Leworęczne';

  @override
  String get profileLeftHandedHint =>
      'Rysunki są odbite lustrzanie, żeby ręka nie zasłaniała linii.';

  @override
  String get profilePickTitle => 'Kto dziś rysuje?';

  @override
  String get profileAdd => 'Dodaj';

  @override
  String get profileEdit => 'Edytuj profil';

  @override
  String get profileNew => 'Nowy profil';

  @override
  String get profileDelete => 'Usuń profil';

  @override
  String get profileDeleteTitle => 'Usunąć ten profil?';

  @override
  String profileDeleteBody(String name) {
    return 'Rysunki, postępy i Mój świat profilu $name zostaną usunięte z tego urządzenia. Tego nie da się cofnąć.';
  }

  @override
  String get profileDeleteConfirm => 'Usuń';

  @override
  String get mapGallery => 'Moje rysunki';

  @override
  String get mapSwitchProfile => 'Zmień profil';

  @override
  String get mapLessonLocked => 'Najpierw skończ poprzedni rysunek.';

  @override
  String get mapComingSoon => 'Wkrótce nowe rysunki!';

  @override
  String get mapEmpty => 'Nie ma jeszcze rysunków do nauki.';

  @override
  String playerStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get playerPrevious => 'Poprzedni krok';

  @override
  String get playerNext => 'Następny krok';

  @override
  String get playerReplay => 'Pokaż jeszcze raz';

  @override
  String get playerDone => 'Gotowe!';

  @override
  String get playerSoundOn => 'Dźwięk włączony';

  @override
  String get playerSoundOff => 'Dźwięk wyłączony';

  @override
  String get playerSpeed => 'Prędkość';

  @override
  String get playerLessonMissing => 'Ten rysunek jest niedostępny.';

  @override
  String doneTitle(String name) {
    return 'Świetnie, $name!';
  }

  @override
  String get doneBody =>
      'Twój rysunek jest gotowy. Zrób zdjęcie i zobacz, jak ożywa!';

  @override
  String get doneTakePhoto => 'Zrób zdjęcie';

  @override
  String get doneBackToMap => 'Wróć do mapy';

  @override
  String get galleryTitle => 'Moje rysunki';

  @override
  String get galleryEmpty =>
      'Tu zamieszkają twoje rysunki. Zrób zdjęcie jednego z nich!';

  @override
  String get galleryAdd => 'Dodaj zdjęcie';

  @override
  String get galleryFreeDrawing => 'Mój własny rysunek';

  @override
  String get gateTitle => 'Tylko dla dorosłych';

  @override
  String get gateBody => 'Poproś dorosłego o rozwiązanie.';

  @override
  String gateQuestion(int a, int b) {
    return '$a × $b = ?';
  }

  @override
  String get gateAnswer => 'Odpowiedź';

  @override
  String get gateWrong => 'To nie tak. Spróbuj tego.';

  @override
  String get cameraExplainTitle => 'Dostęp do aparatu';

  @override
  String get cameraExplainBody =>
      'Hayalo używa aparatu tylko do fotografowania rysunków dziecka. Zdjęcia zostają na tym urządzeniu; Hayalo nigdzie ich nie wysyła.';

  @override
  String get cameraExplainContinue => 'Dalej';

  @override
  String get cameraUnavailable =>
      'Nie udało się otworzyć aparatu. Sprawdź uprawnienie do aparatu w ustawieniach urządzenia.';

  @override
  String get cameraHint => 'Zmieść całą kartkę w ramce.';

  @override
  String get cameraShutter => 'Zrób zdjęcie';

  @override
  String get processingTitle => 'Twój rysunek ożywa…';

  @override
  String get aliveTitle => 'Twój rysunek ożył!';

  @override
  String alivePraise(String name) {
    return 'Wspaniały rysunek, $name!';
  }

  @override
  String get aliveAgain => 'Narysuj jeszcze raz';

  @override
  String get aliveContinue => 'Dalej';

  @override
  String get cornersHint =>
      'Nie znalazłem kartki. Przeciągnij cztery kropki do jej rogów.';

  @override
  String get cornersSkip => 'Zostaw tak';

  @override
  String get playerTrace => 'Odrysuj na kartce z aparatem';

  @override
  String get traceHint =>
      'Oprzyj telefon o szklankę, aparatem w dół, nad kartką. Przeciągaj i rozsuwaj linie, żeby pasowały.';

  @override
  String get traceOpacity => 'Wyrazistość linii';

  @override
  String get traceLock => 'Zablokuj ekran';

  @override
  String get traceUnlock => 'Przytrzymaj, aby odblokować';

  @override
  String get mapWorld => 'Mój świat';

  @override
  String get worldEmpty =>
      'Przenieś tu swoje rysunki! Dotknij „Dodaj do mojego świata”, gdy któryś ożyje.';

  @override
  String get sceneOcean => 'Ocean';

  @override
  String get sceneForest => 'Las';

  @override
  String get sceneSky => 'Niebo';

  @override
  String get sceneRoom => 'Pokój';

  @override
  String get sceneValley => 'Dolina dinozaurów';

  @override
  String get sceneSpace => 'Kosmos';

  @override
  String get sceneFairyland => 'Kraina baśni';

  @override
  String get aliveAddWorld => 'Dodaj do mojego świata';

  @override
  String get aliveSeeWorld => 'Zobacz w moim świecie';

  @override
  String get parentTitle => 'Rodzice';

  @override
  String get parentMinutesThisWeek => 'minut rysowania w tym tygodniu';

  @override
  String get parentLessonsDone => 'nauczonych rysunków';

  @override
  String get parentSkills => 'Umiejętności';

  @override
  String get parentNothingYet => 'Jeszcze nic.';

  @override
  String get parentThenNow => 'Wtedy / teraz';

  @override
  String get parentThenNowHint =>
      'Gdy rysunek powstanie ponownie po co najmniej 30 dniach, pierwszy i ostatni pojawią się tu obok siebie.';

  @override
  String get parentThen => 'Wtedy';

  @override
  String get parentNow => 'Teraz';

  @override
  String get parentRecent => 'Ostatnie rysunki';

  @override
  String get parentUnlockAll => 'Odblokuj wszystkie rysunki';

  @override
  String get parentSubscribed =>
      'Wszystkie rysunki są odblokowane. Dziękujemy!';

  @override
  String get skillOval => 'Owale';

  @override
  String get skillTriangle => 'Trójkąty';

  @override
  String get skillCircle => 'Koła';

  @override
  String get skillLine => 'Linie';

  @override
  String get skillCurve => 'Krzywe';

  @override
  String get skillPattern => 'Wzory';

  @override
  String get skillSymmetry => 'Symetria';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get settingsSound => 'Lektor i dźwięki';

  @override
  String get settingsNotifications => 'Codzienne przypomnienie o rysowaniu';

  @override
  String get settingsNotificationsHint => 'W jednej z kolejnych wersji.';

  @override
  String get settingsProfiles => 'Dzieci';

  @override
  String get settingsRestore => 'Przywróć zakupy';

  @override
  String get settingsRestoreAsked =>
      'Poprosiliśmy sklep o wcześniejsze zakupy.';

  @override
  String get settingsRedeem => 'Wykorzystaj kod promocyjny';

  @override
  String get settingsAccessCode => 'Kod dostępu';

  @override
  String get settingsAccessCodeWrong => 'Ten kod jest nieprawidłowy.';

  @override
  String get settingsPrivacy => 'Prywatność';

  @override
  String get settingsPrivacyBody =>
      'Hayalo nie zbiera danych. Nie ma kont, analityki ani reklam. Rysunki zostają na tym urządzeniu; opuszczają je tylko wtedy, gdy rodzic udostępni je przez menu udostępniania telefonu. Jedyny ruch sieciowy to zakupy w App Store lub Google Play.';

  @override
  String get paywallTitle => 'Całe Hayalo dla twojej rodziny';

  @override
  String get paywallFirstTitle =>
      'Twoje dziecko skończyło swój pierwszy rysunek!';

  @override
  String get paywallThanks => 'Dziękujemy! Wszystkie rysunki są otwarte.';

  @override
  String get paywallPointLessons =>
      'Wszystkie ścieżki rysowania i nowe rysunki, gdy się pojawią';

  @override
  String get paywallPointProfiles => 'Do 5 dzieci na tym urządzeniu';

  @override
  String get paywallPointNoAds => 'Bez reklam, nigdy';

  @override
  String get paywallPointOffline =>
      'Działa offline; rysunki zostają na urządzeniu';

  @override
  String get paywallStoreUnavailable =>
      'Sklep jest teraz niedostępny. Darmowe rysunki pozostają otwarte.';

  @override
  String get paywallYearly => 'Rocznie';

  @override
  String get paywallMonthly => 'Miesięcznie';

  @override
  String get paywallLifetime => 'Na zawsze (jedna płatność)';

  @override
  String get paywallTrial => '7 dni za darmo, potem rocznie';

  @override
  String get paywallLegal =>
      'Subskrypcje odnawiają się automatycznie i można je anulować w każdej chwili w ustawieniach konta w sklepie.';

  @override
  String gateWords(String words) {
    return 'Wpisz tę liczbę cyframi: $words';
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
  String get reviewTitle => 'Podoba ci się Hayalo?';

  @override
  String get reviewBody =>
      'Twoje dziecko ożywiło już trzy rysunki. Krótka ocena pomaga innym rodzinom znaleźć Hayalo.';

  @override
  String get reviewYes => 'Oceń Hayalo';

  @override
  String get reviewLater => 'Nie teraz';

  @override
  String get share => 'Udostępnij';

  @override
  String get clipMaking => 'Przygotowuję film…';

  @override
  String get clipTagline => 'Narysuj. Zobacz, jak ożywa.';

  @override
  String get shareText => 'Narysowane na papierze, ożywione z Hayalo.';

  @override
  String get clipFailed => 'Nie udało się przygotować filmu.';

  @override
  String get skillSquare => 'Kwadraty';

  @override
  String get skillArc => 'Łuki';

  @override
  String get skillWavyLine => 'Linie faliste';

  @override
  String get skillZigzag => 'Zygzaki';

  @override
  String get skillSpiral => 'Spirale';

  @override
  String get skillStar => 'Gwiazdy';

  @override
  String get questTitle => 'Zadanie na dziś';

  @override
  String questLesson(String title) {
    return 'Dzisiejszy rysunek: $title';
  }

  @override
  String get questOwn => 'Narysuj, co chcesz, a potem zrób zdjęcie!';

  @override
  String get questHint => 'Zadanie jest gotowe, gdy twój rysunek ożyje.';

  @override
  String get questStart => 'Start';

  @override
  String get questDone => 'Gotowe!';

  @override
  String questStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni z rzędu',
      many: '$count dni z rzędu',
      few: '$count dni z rzędu',
      one: '1 dzień z rzędu',
    );
    return '$_temp0';
  }

  @override
  String get aliveQuestDone => 'Zadanie na dziś zrobione!';

  @override
  String aliveNewBadge(String name) {
    return 'Nowa odznaka: $name';
  }

  @override
  String get badgesTitle => 'Moje odznaki';

  @override
  String get mapBadges => 'Moje odznaki';

  @override
  String get badgeLocked => 'Jeszcze nie';

  @override
  String get badgeFirstDrawing => 'Pierwszy rysunek';

  @override
  String get badgeFirstDrawingHow => 'Twój pierwszy rysunek ożył.';

  @override
  String get badgeDrawings5 => 'Pięć rysunków';

  @override
  String get badgeDrawings5How => 'Pięć twoich rysunków ożyło.';

  @override
  String get badgeDrawings20 => 'Dwadzieścia rysunków';

  @override
  String get badgeDrawings20How => 'Dwadzieścia twoich rysunków ożyło.';

  @override
  String get badgeOwn3 => 'Wielka wyobraźnia';

  @override
  String get badgeOwn3How => 'Ożyły trzy twoje własne rysunki.';

  @override
  String get badgeQuests3 => 'Gwiazda zadań';

  @override
  String get badgeQuests3How => 'Trzy razy zrobiłeś zadanie na dziś.';

  @override
  String get badgeQuests10 => 'Mistrz zadań';

  @override
  String get badgeQuests10How => 'Dziesięć razy zrobiłeś zadanie na dziś.';

  @override
  String get badgeWorld10 => 'Budowniczy świata';

  @override
  String get badgeWorld10How => 'W twoim świecie mieszka dziesięć rysunków.';

  @override
  String badgePath(String path) {
    return 'Mistrz: $path';
  }

  @override
  String badgePathHow(String path) {
    return 'Skończyłeś wszystkie lekcje ścieżki $path.';
  }

  @override
  String artBookButton(String year) {
    return 'Album $year (PDF)';
  }

  @override
  String get artBookHint =>
      'Wszystkie rysunki z roku w albumie do wydrukowania i zachowania.';

  @override
  String artBookYear(String year) {
    return 'Rysunki z $year';
  }

  @override
  String get artBookOwn => 'Mój własny rysunek';

  @override
  String artBookSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rysunku',
      many: '$count rysunków',
      few: '$count rysunki',
      one: '1 rysunek',
    );
    return '$_temp0';
  }

  @override
  String get artBookClosing => 'Rysuj dalej!';

  @override
  String get artBookMaking => 'Przygotowuję album…';

  @override
  String get artBookFailed => 'Nie udało się przygotować albumu.';

  @override
  String get artBookShareText => 'Rok rysunków z Hayalo.';

  @override
  String get linkPrivacyPolicy => 'Polityka prywatności';

  @override
  String get linkTerms => 'Warunki korzystania';

  @override
  String get paywallFailed => 'Nie udało się dokończyć zakupu.';

  @override
  String get paywallPending =>
      'Zakup czeka na zatwierdzenie. Rysunki otworzą się, gdy tylko zostanie potwierdzony.';

  @override
  String get photoSaveFailed =>
      'Nie udało się zapisać rysunku. Pamięć urządzenia może być pełna.';

  @override
  String get artworkDelete => 'Usuń rysunek';

  @override
  String get artworkDeleteTitle => 'Usunąć ten rysunek?';

  @override
  String get artworkDeleteBody =>
      'Zostanie usunięty z tego urządzenia i z Mojego świata. Tego nie da się cofnąć.';
}
