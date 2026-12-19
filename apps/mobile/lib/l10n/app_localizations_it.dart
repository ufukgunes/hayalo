// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Hayalo';

  @override
  String get next => 'Avanti';

  @override
  String get back => 'Indietro';

  @override
  String get cancel => 'Annulla';

  @override
  String get ok => 'OK';

  @override
  String get save => 'Salva';

  @override
  String get close => 'Chiudi';

  @override
  String get onboardingLanguageTitle => 'Scegli la lingua';

  @override
  String get onboardingPaperTitle => 'Prendi un foglio e una matita!';

  @override
  String get onboardingPaperBody =>
      'Hayalo si usa con carta e matita vere. Il bambino guarda ogni passaggio sullo schermo e lo disegna sul foglio.';

  @override
  String get onboardingProfileTitle => 'Chi disegna?';

  @override
  String get onboardingInterestsTitle => 'Cosa ti piace disegnare?';

  @override
  String get onboardingInterestsHint => 'Scegli tutto quello che vuoi.';

  @override
  String get onboardingStart => 'Iniziamo a disegnare';

  @override
  String get interestSea => 'Mare';

  @override
  String get interestAnimals => 'Animali';

  @override
  String get interestCute => 'Cose carine';

  @override
  String get interestDinosaurs => 'Dinosauri';

  @override
  String get interestSpace => 'Spazio';

  @override
  String get interestFairy => 'Fiabe';

  @override
  String get profileName => 'Nome';

  @override
  String get profileAvatar => 'Scegli un amico';

  @override
  String get profileAge => 'Età';

  @override
  String get profileLeftHanded => 'Mancino';

  @override
  String get profileLeftHandedHint =>
      'I disegni sono specchiati, così la mano che disegna non copre le linee.';

  @override
  String get profilePickTitle => 'Chi disegna oggi?';

  @override
  String get profileAdd => 'Aggiungi';

  @override
  String get profileEdit => 'Modifica profilo';

  @override
  String get profileNew => 'Nuovo profilo';

  @override
  String get profileDelete => 'Elimina profilo';

  @override
  String get profileDeleteTitle => 'Eliminare questo profilo?';

  @override
  String profileDeleteBody(String name) {
    return 'I disegni, i progressi e Il mio mondo di $name saranno eliminati da questo dispositivo. Non si può annullare.';
  }

  @override
  String get profileDeleteConfirm => 'Elimina';

  @override
  String get mapGallery => 'I miei disegni';

  @override
  String get mapSwitchProfile => 'Cambia profilo';

  @override
  String get mapLessonLocked => 'Prima finisci il disegno precedente.';

  @override
  String get mapComingSoon => 'Nuovi disegni in arrivo!';

  @override
  String get mapEmpty => 'Non ci sono ancora disegni da imparare.';

  @override
  String playerStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get playerPrevious => 'Passo precedente';

  @override
  String get playerNext => 'Passo successivo';

  @override
  String get playerReplay => 'Mostra di nuovo';

  @override
  String get playerDone => 'Ho finito!';

  @override
  String get playerSoundOn => 'Audio attivo';

  @override
  String get playerSoundOff => 'Audio spento';

  @override
  String get playerSpeed => 'Velocità';

  @override
  String get playerLessonMissing => 'Questo disegno non è disponibile.';

  @override
  String doneTitle(String name) {
    return 'Ottimo lavoro, $name!';
  }

  @override
  String get doneBody =>
      'Hai finito il tuo disegno. Scatta una foto e guardalo prendere vita!';

  @override
  String get doneTakePhoto => 'Scatta una foto';

  @override
  String get doneBackToMap => 'Torna alla mappa';

  @override
  String get galleryTitle => 'I miei disegni';

  @override
  String get galleryEmpty => 'Qui vivranno i tuoi disegni. Fotografane uno!';

  @override
  String get galleryAdd => 'Aggiungi una foto';

  @override
  String get galleryFreeDrawing => 'Il mio disegno';

  @override
  String get gateTitle => 'Solo per adulti';

  @override
  String get gateBody => 'Chiedi a un adulto di risolvere questo.';

  @override
  String gateQuestion(int a, int b) {
    return '$a × $b = ?';
  }

  @override
  String get gateAnswer => 'Risposta';

  @override
  String get gateWrong => 'Non è giusto. Prova questa.';

  @override
  String get cameraExplainTitle => 'Accesso alla fotocamera';

  @override
  String get cameraExplainBody =>
      'Hayalo usa la fotocamera solo per fotografare i disegni del bambino. Le foto restano su questo dispositivo; Hayalo non le invia mai da nessuna parte.';

  @override
  String get cameraExplainContinue => 'Continua';

  @override
  String get cameraUnavailable =>
      'Impossibile aprire la fotocamera. Controlla il permesso della fotocamera nelle impostazioni del dispositivo.';

  @override
  String get cameraHint => 'Inquadra tutto il foglio.';

  @override
  String get cameraShutter => 'Scatta';

  @override
  String get processingTitle => 'Il tuo disegno prende vita…';

  @override
  String get aliveTitle => 'Il tuo disegno ha preso vita!';

  @override
  String alivePraise(String name) {
    return 'Che bel disegno, $name!';
  }

  @override
  String get aliveAgain => 'Disegna di nuovo';

  @override
  String get aliveContinue => 'Continua';

  @override
  String get cornersHint =>
      'Non ho trovato il foglio. Trascina i quattro punti sui suoi angoli.';

  @override
  String get cornersSkip => 'Va bene così';

  @override
  String get playerTrace => 'Ricalca sul foglio con la fotocamera';

  @override
  String get traceHint =>
      'Appoggia il telefono a un bicchiere, con la fotocamera verso il foglio. Trascina e pizzica le linee per adattarle.';

  @override
  String get traceOpacity => 'Intensità delle linee';

  @override
  String get traceLock => 'Blocca lo schermo';

  @override
  String get traceUnlock => 'Tieni premuto per sbloccare';

  @override
  String get mapWorld => 'Il mio mondo';

  @override
  String get worldEmpty =>
      'Porta qui i tuoi disegni! Tocca «Aggiungi al mio mondo» quando uno prende vita.';

  @override
  String get sceneOcean => 'Oceano';

  @override
  String get sceneForest => 'Bosco';

  @override
  String get sceneSky => 'Cielo';

  @override
  String get sceneRoom => 'Camera';

  @override
  String get sceneValley => 'Valle dei dinosauri';

  @override
  String get sceneSpace => 'Spazio';

  @override
  String get sceneFairyland => 'Paese delle fiabe';

  @override
  String get aliveAddWorld => 'Aggiungi al mio mondo';

  @override
  String get aliveSeeWorld => 'Vedilo nel mio mondo';

  @override
  String get parentTitle => 'Genitori';

  @override
  String get parentMinutesThisWeek => 'minuti di disegno questa settimana';

  @override
  String get parentLessonsDone => 'disegni imparati';

  @override
  String get parentSkills => 'Abilità';

  @override
  String get parentNothingYet => 'Ancora niente.';

  @override
  String get parentThenNow => 'Prima / adesso';

  @override
  String get parentThenNowHint =>
      'Quando un disegno viene rifatto almeno 30 giorni dopo, il primo e l\'ultimo compaiono qui fianco a fianco.';

  @override
  String get parentThen => 'Prima';

  @override
  String get parentNow => 'Adesso';

  @override
  String get parentRecent => 'Disegni recenti';

  @override
  String get parentUnlockAll => 'Sblocca tutti i disegni';

  @override
  String get parentSubscribed => 'Tutti i disegni sono sbloccati. Grazie!';

  @override
  String get skillOval => 'Ovali';

  @override
  String get skillTriangle => 'Triangoli';

  @override
  String get skillCircle => 'Cerchi';

  @override
  String get skillLine => 'Linee';

  @override
  String get skillCurve => 'Curve';

  @override
  String get skillPattern => 'Motivi';

  @override
  String get skillSymmetry => 'Simmetria';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsSound => 'Voce e suoni';

  @override
  String get settingsNotifications => 'Promemoria giornaliero per disegnare';

  @override
  String get settingsNotificationsHint => 'In arrivo in una versione futura.';

  @override
  String get settingsProfiles => 'Bambini';

  @override
  String get settingsRestore => 'Ripristina acquisti';

  @override
  String get settingsRestoreAsked =>
      'Ho chiesto allo store gli acquisti precedenti.';

  @override
  String get settingsRedeem => 'Riscatta un codice promozionale';

  @override
  String get settingsAccessCode => 'Codice di accesso';

  @override
  String get settingsAccessCodeWrong => 'Questo codice non è valido.';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyBody =>
      'Hayalo non raccoglie dati. Niente account, analisi o pubblicità. I disegni restano su questo dispositivo; uno esce solo quando un genitore lo condivide dal menu di condivisione del telefono. L\'unico traffico di rete sono gli acquisti tramite App Store o Google Play.';

  @override
  String get paywallTitle => 'Tutto Hayalo per la tua famiglia';

  @override
  String get paywallFirstTitle => 'Il bambino ha finito il suo primo disegno!';

  @override
  String get paywallThanks => 'Grazie! Ora ogni disegno è aperto.';

  @override
  String get paywallPointLessons =>
      'Tutti i percorsi di disegno, e i nuovi disegni man mano che arrivano';

  @override
  String get paywallPointProfiles => 'Fino a 5 bambini su questo dispositivo';

  @override
  String get paywallPointNoAds => 'Niente pubblicità, mai';

  @override
  String get paywallPointOffline =>
      'Funziona offline; i disegni restano sul dispositivo';

  @override
  String get paywallStoreUnavailable =>
      'Lo store non è raggiungibile ora. I disegni gratuiti restano aperti.';

  @override
  String get paywallYearly => 'Annuale';

  @override
  String get paywallMonthly => 'Mensile';

  @override
  String get paywallLifetime => 'Per sempre (un solo pagamento)';

  @override
  String get paywallTrial => '7 giorni gratis, poi annuale';

  @override
  String get paywallLegal =>
      'Gli abbonamenti si rinnovano automaticamente e si possono annullare in qualsiasi momento nelle impostazioni dell\'account dello store.';

  @override
  String gateWords(String words) {
    return 'Scrivi questo numero in cifre: $words';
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
  String get reviewTitle => 'Ti piace Hayalo?';

  @override
  String get reviewBody =>
      'Il bambino ha dato vita a tre disegni. Una breve valutazione aiuta altre famiglie a trovare Hayalo.';

  @override
  String get reviewYes => 'Valuta Hayalo';

  @override
  String get reviewLater => 'Non ora';

  @override
  String get share => 'Condividi';

  @override
  String get clipMaking => 'Preparo il video…';

  @override
  String get clipTagline => 'Disegnalo. Guardalo prendere vita.';

  @override
  String get shareText => 'Disegnato su carta, portato in vita con Hayalo.';

  @override
  String get clipFailed => 'Non è stato possibile creare il video.';

  @override
  String get skillSquare => 'Quadrati';

  @override
  String get skillArc => 'Archi';

  @override
  String get skillWavyLine => 'Linee ondulate';

  @override
  String get skillZigzag => 'Zigzag';

  @override
  String get skillSpiral => 'Spirali';

  @override
  String get skillStar => 'Stelle';

  @override
  String get questTitle => 'Il compito di oggi';

  @override
  String questLesson(String title) {
    return 'Il disegno di oggi: $title';
  }

  @override
  String get questOwn => 'Disegna quello che vuoi, poi fotografalo!';

  @override
  String get questHint => 'È fatto quando il tuo disegno prende vita.';

  @override
  String get questStart => 'Via';

  @override
  String get questDone => 'Fatto!';

  @override
  String questStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni di fila',
      one: '1 giorno di fila',
    );
    return '$_temp0';
  }

  @override
  String get aliveQuestDone => 'Hai fatto il compito di oggi!';

  @override
  String aliveNewBadge(String name) {
    return 'Nuovo distintivo: $name';
  }

  @override
  String get badgesTitle => 'I miei distintivi';

  @override
  String get mapBadges => 'I miei distintivi';

  @override
  String get badgeLocked => 'Non ancora';

  @override
  String get badgeFirstDrawing => 'Primo disegno';

  @override
  String get badgeFirstDrawingHow => 'Il tuo primo disegno ha preso vita.';

  @override
  String get badgeDrawings5 => 'Cinque disegni';

  @override
  String get badgeDrawings5How => 'Cinque dei tuoi disegni hanno preso vita.';

  @override
  String get badgeDrawings20 => 'Venti disegni';

  @override
  String get badgeDrawings20How => 'Venti dei tuoi disegni hanno preso vita.';

  @override
  String get badgeOwn3 => 'Grande fantasia';

  @override
  String get badgeOwn3How => 'Tre disegni tutti tuoi hanno preso vita.';

  @override
  String get badgeQuests3 => 'Stella dei compiti';

  @override
  String get badgeQuests3How => 'Hai fatto il compito del giorno tre volte.';

  @override
  String get badgeQuests10 => 'Campione dei compiti';

  @override
  String get badgeQuests10How => 'Hai fatto il compito del giorno dieci volte.';

  @override
  String get badgeWorld10 => 'Costruttore di mondi';

  @override
  String get badgeWorld10How => 'Dieci disegni vivono nel tuo mondo.';

  @override
  String badgePath(String path) {
    return 'Esperto: $path';
  }

  @override
  String badgePathHow(String path) {
    return 'Hai finito tutte le lezioni del percorso $path.';
  }

  @override
  String artBookButton(String year) {
    return 'Libro d\'arte $year (PDF)';
  }

  @override
  String get artBookHint =>
      'Tutti i disegni dell\'anno in un libro da stampare e conservare.';

  @override
  String artBookYear(String year) {
    return 'Disegni del $year';
  }

  @override
  String get artBookOwn => 'Il mio disegno';

  @override
  String artBookSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count disegni',
      one: '1 disegno',
    );
    return '$_temp0';
  }

  @override
  String get artBookClosing => 'Continua a disegnare!';

  @override
  String get artBookMaking => 'Preparo il libro…';

  @override
  String get artBookFailed => 'Non è stato possibile creare il libro.';

  @override
  String get artBookShareText => 'Un anno di disegni, fatti con Hayalo.';

  @override
  String get linkPrivacyPolicy => 'Informativa sulla privacy';

  @override
  String get linkTerms => 'Condizioni d\'uso';

  @override
  String get paywallFailed => 'Non è stato possibile completare l\'acquisto.';

  @override
  String get paywallPending =>
      'L\'acquisto è in attesa di approvazione. I disegni si apriranno appena sarà confermato.';

  @override
  String get photoSaveFailed =>
      'Non è stato possibile salvare il disegno. La memoria del dispositivo potrebbe essere piena.';

  @override
  String get artworkDelete => 'Elimina disegno';

  @override
  String get artworkDeleteTitle => 'Eliminare questo disegno?';

  @override
  String get artworkDeleteBody =>
      'Sarà eliminato da questo dispositivo e da Il mio mondo. Non si può annullare.';
}
