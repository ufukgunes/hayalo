/// The site's own words, per language. Lesson titles and step texts come
/// from the lesson JSON; this is only the frame around them.
class SiteCopy {
  const SiteCopy({
    required this.lang,
    required this.languageName,
    required this.section,
    required this.home,
    required this.support,
    required this.privacy,
    required this.supportName,
    required this.privacyName,
    required this.lessons,
    required this.lessonsIntro,
    required this.howTo,
    required this.description,
    required this.lead,
    required this.steps,
    required this.stepLabel,
    required this.eraseHint,
    required this.freeHint,
    required this.meta,
    required this.worksheet,
    required this.worksheetNote,
    required this.app,
    required this.appBody,
    required this.appStore,
    required this.googlePlay,
    required this.soon,
    required this.more,
    required this.traceIt,
    required this.drawIt,
    required this.tagline,
    this.rtl = false,
  });

  /// Language code, as in the lesson JSON.
  final String lang;
  final String languageName;

  /// URL segment of the lesson pages, e.g. `cizim` → `/cizim/balik/`.
  final String section;

  /// Paths of the hand-written pages (relative to the site root). Languages
  /// without their own use the lesson index as home and the English support
  /// and privacy pages.
  final String home;
  final String support;
  final String privacy;
  final String supportName;
  final String privacyName;

  /// Name of the lesson index ("Drawing lessons").
  final String lessons;
  final String lessonsIntro;

  /// Page heading for a lesson: "How to draw a fish".
  final String Function(String title) howTo;

  /// Meta description of a lesson page.
  final String Function(String title, int steps) description;

  /// First paragraph of a lesson page.
  final String Function(String title, int steps) lead;

  final String steps;
  final String Function(int n) stepLabel;

  /// Shown under the picture of an `eraseGuides` / `freeform` step when the
  /// lesson gives no text of its own.
  final String eraseHint;
  final String freeHint;

  /// "Difficulty 2 of 5 · 9 steps · age 6+".
  final String Function(int difficulty, int steps, int age) meta;

  final String worksheet;
  final String worksheetNote;
  final String app;
  final String appBody;
  final String appStore;
  final String googlePlay;

  /// Instead of the store buttons until the listings are live.
  final String soon;
  final String more;

  /// Worksheet: trace over the faint drawing / draw it yourself.
  final String traceIt;
  final String drawIt;
  final String tagline;
  final bool rtl;
}

String _article(String word) =>
    RegExp('^[aeiou]', caseSensitive: false).hasMatch(word) ? 'an' : 'a';

final Map<String, SiteCopy> kSiteCopy = {
  'tr': SiteCopy(
    lang: 'tr',
    languageName: 'Türkçe',
    section: 'cizim',
    home: 'index.html',
    support: 'destek.html',
    privacy: 'gizlilik.html',
    supportName: 'Destek',
    privacyName: 'Gizlilik',
    lessons: 'Çizim dersleri',
    lessonsIntro:
        'Çocuklar için adım adım, kâğıt ve kalemle kolay çizimler. Her dersin '
        'yazdırılabilir bir çalışma sayfası da var.',
    howTo: (t) => '${_lowerTr(t)} nasıl çizilir?'.capitalized,
    description: (t, n) =>
        '${t.capitalized} çizimi $n adımda: çocuklar için kolay, adım adım '
        'çizim dersi ve yazdırılabilir çalışma sayfası.',
    lead: (t, n) =>
        'Kâğıdını ve kalemini hazırla: ${_lowerTr(t)} $n adımda çiziliyor. '
        'Her adımda yeni çizgiler mavi, öncekiler gri.',
    steps: 'Adımlar',
    stepLabel: (n) => '$n. adım',
    eraseHint: 'Yardımcı çizgileri sil.',
    freeHint: 'Kendi desenini ekle.',
    meta: (d, n, a) => 'Zorluk $d/5 · $n adım · $a+ yaş',
    worksheet: 'Çalışma sayfasını indir (PDF)',
    worksheetNote:
        'Adımlar, üstünden geçilecek soluk bir çizim ve kendi çizimin için '
        'boş bir alan.',
    app: 'Hayalo ile canlandır',
    appBody:
        'Hayalo uygulamasında bu ders sesli anlatımla oynar. Çizim bitince '
        'fotoğrafını çek: çizimin ekranda canlansın.',
    appStore: "App Store'dan indir",
    googlePlay: "Google Play'den edinin",
    soon: "Yakında App Store ve Google Play'de.",
    more: 'Diğer dersler',
    traceIt: 'Üstünden geç',
    drawIt: 'Şimdi sen çiz!',
    tagline: 'Çiz, canlansın.',
  ),
  'en': SiteCopy(
    lang: 'en',
    languageName: 'English',
    section: 'en/draw',
    home: 'en/index.html',
    support: 'en/support.html',
    privacy: 'en/privacy.html',
    supportName: 'Support',
    privacyName: 'Privacy',
    lessons: 'Drawing lessons',
    lessonsIntro:
        'Easy step-by-step drawings for kids, with paper and pencil. Every '
        'lesson has a printable worksheet too.',
    howTo: (t) => 'How to draw ${_article(t)} ${t.toLowerCase()}',
    description: (t, n) =>
        'Draw ${_article(t)} ${t.toLowerCase()} in $n steps: an easy '
        'step-by-step drawing lesson for kids, with a printable worksheet.',
    lead: (t, n) =>
        'Get your paper and pencil: ${_article(t)} ${t.toLowerCase()} takes '
        '$n steps. New lines are blue, the ones before are grey.',
    steps: 'Steps',
    stepLabel: (n) => 'Step $n',
    eraseHint: 'Erase the helper lines.',
    freeHint: 'Add your own pattern.',
    meta: (d, n, a) => 'Difficulty $d/5 · $n steps · age $a+',
    worksheet: 'Download the worksheet (PDF)',
    worksheetNote:
        'The steps, a faint drawing to trace over and an empty space for '
        'your own.',
    app: 'Bring it to life with Hayalo',
    appBody:
        'In the Hayalo app this lesson plays with narration. When the drawing '
        'is done, take a photo: it comes alive on screen.',
    appStore: 'Download on the App Store',
    googlePlay: 'Get it on Google Play',
    soon: 'Coming soon to the App Store and Google Play.',
    more: 'More lessons',
    traceIt: 'Trace over it',
    drawIt: 'Now you draw!',
    tagline: 'Draw it. Watch it come alive.',
  ),
  // The languages below have no narration in the app (only tr/en), no
  // hand-written pages and my own translations; the taglines are the app's
  // `clipTagline`, the step hints follow the lessons' wording.
  // Phrasings avoid articles and case endings that depend on the title.
  'it': SiteCopy(
    lang: 'it',
    languageName: 'Italiano',
    section: 'it/disegnare',
    home: 'it/disegnare/index.html',
    support: 'en/support.html',
    privacy: 'en/privacy.html',
    supportName: 'Supporto',
    privacyName: 'Privacy',
    lessons: 'Lezioni di disegno',
    lessonsIntro:
        'Disegni facili passo dopo passo per bambini, con carta e matita. '
        'Ogni lezione ha anche una scheda da stampare.',
    howTo: (t) => '$t: come si disegna passo passo',
    description: (t, n) =>
        '$t in $n passaggi: lezione di disegno facile per bambini, passo '
        'dopo passo, con scheda da stampare.',
    lead: (t, n) =>
        'Prendi carta e matita: bastano $n passaggi. Le linee nuove sono '
        'blu, quelle di prima grigie.',
    steps: 'Passaggi',
    stepLabel: (n) => 'Passaggio $n',
    eraseHint: 'Cancella le linee di aiuto.',
    freeHint: 'Aggiungi i tuoi motivi.',
    meta: (d, n, a) => 'Difficoltà $d/5 · $n passaggi · da $a anni',
    worksheet: 'Scarica la scheda (PDF)',
    worksheetNote:
        'I passaggi, un disegno chiaro da ricalcare e uno spazio vuoto per '
        'il tuo.',
    app: 'Fai prendere vita al disegno con Hayalo',
    appBody:
        "Nell'app Hayalo questa lezione si disegna passo dopo passo. Quando "
        'il disegno è finito, scatta una foto: prende vita sullo schermo.',
    appStore: 'Scarica su App Store',
    googlePlay: 'Disponibile su Google Play',
    soon: 'Presto su App Store e Google Play.',
    more: 'Altre lezioni',
    traceIt: 'Ripassa sopra',
    drawIt: 'Ora disegna tu!',
    tagline: 'Disegnalo. Guardalo prendere vita.',
  ),
  'pl': SiteCopy(
    lang: 'pl',
    languageName: 'Polski',
    section: 'pl/rysowanie',
    home: 'pl/rysowanie/index.html',
    support: 'en/support.html',
    privacy: 'en/privacy.html',
    supportName: 'Pomoc',
    privacyName: 'Prywatność',
    lessons: 'Lekcje rysowania',
    lessonsIntro:
        'Łatwe rysunki krok po kroku dla dzieci, na kartce i ołówkiem. '
        'Każda lekcja ma też kartę pracy do wydruku.',
    howTo: (t) => '$t: jak narysować krok po kroku',
    description: (t, n) =>
        '$t – kroki: $n. Łatwa lekcja rysowania krok po kroku dla dzieci, '
        'z kartą pracy do wydruku.',
    lead: (t, n) =>
        'Przygotuj kartkę i ołówek. Liczba kroków: $n. Nowe linie są '
        'niebieskie, wcześniejsze szare.',
    steps: 'Kroki',
    stepLabel: (n) => 'Krok $n',
    eraseHint: 'Zetrzyj linie pomocnicze.',
    freeHint: 'Dodaj własne wzory.',
    meta: (d, n, a) => 'Trudność $d/5 · kroki: $n · od $a lat',
    worksheet: 'Pobierz kartę pracy (PDF)',
    worksheetNote:
        'Kroki, blady rysunek do obrysowania i puste miejsce na twój własny.',
    app: 'Ożyw rysunek z Hayalo',
    appBody:
        'W aplikacji Hayalo ta lekcja prowadzi krok po kroku. Gdy rysunek '
        'będzie gotowy, zrób zdjęcie: ożyje na ekranie.',
    appStore: 'Pobierz z App Store',
    googlePlay: 'Pobierz z Google Play',
    soon: 'Wkrótce w App Store i Google Play.',
    more: 'Więcej lekcji',
    traceIt: 'Obrysuj',
    drawIt: 'Teraz ty narysuj!',
    tagline: 'Narysuj. Zobacz, jak ożywa.',
  ),
  'id': SiteCopy(
    lang: 'id',
    languageName: 'Bahasa Indonesia',
    section: 'id/menggambar',
    home: 'id/menggambar/index.html',
    support: 'en/support.html',
    privacy: 'en/privacy.html',
    supportName: 'Dukungan',
    privacyName: 'Privasi',
    lessons: 'Pelajaran menggambar',
    lessonsIntro:
        'Gambar mudah langkah demi langkah untuk anak, dengan kertas dan '
        'pensil. Setiap pelajaran juga punya lembar kerja yang bisa dicetak.',
    howTo: (t) => 'Cara menggambar ${t.toLowerCase()}',
    description: (t, n) =>
        'Menggambar ${t.toLowerCase()} dalam $n langkah: pelajaran menggambar '
        'mudah untuk anak, langkah demi langkah, dengan lembar kerja yang '
        'bisa dicetak.',
    lead: (t, n) =>
        'Siapkan kertas dan pensil: ${t.toLowerCase()} digambar dalam $n '
        'langkah. Garis baru berwarna biru, garis sebelumnya abu-abu.',
    steps: 'Langkah-langkah',
    stepLabel: (n) => 'Langkah $n',
    eraseHint: 'Hapus garis bantu.',
    freeHint: 'Tambahkan polamu sendiri.',
    meta: (d, n, a) => 'Tingkat kesulitan $d/5 · $n langkah · usia $a+',
    worksheet: 'Unduh lembar kerja (PDF)',
    worksheetNote:
        'Langkah-langkahnya, gambar samar untuk dijiplak, dan ruang kosong '
        'untuk gambarmu sendiri.',
    app: 'Hidupkan dengan Hayalo',
    appBody:
        'Di aplikasi Hayalo, pelajaran ini dipandu langkah demi langkah. '
        'Setelah gambar selesai, ambil fotonya: gambarmu hidup di layar.',
    appStore: 'Download di App Store',
    googlePlay: 'Temukan di Google Play',
    soon: 'Segera hadir di App Store dan Google Play.',
    more: 'Pelajaran lainnya',
    traceIt: 'Jiplak di atasnya',
    drawIt: 'Sekarang kamu yang menggambar!',
    tagline: 'Gambar, lalu lihat ia hidup.',
  ),
  'ja': SiteCopy(
    lang: 'ja',
    languageName: '日本語',
    section: 'ja/draw',
    home: 'ja/draw/index.html',
    support: 'en/support.html',
    privacy: 'en/privacy.html',
    supportName: 'サポート',
    privacyName: 'プライバシー',
    lessons: 'お絵かきレッスン',
    lessonsIntro:
        '紙とえんぴつでかける、子ども向けのかんたんなステップごとのお絵かき。'
        'どのレッスンにも印刷できるワークシートがあります。',
    howTo: (t) => '$tの描き方',
    description: (t, n) =>
        '$tを$nステップでかんたんに描こう。子ども向けのお絵かきレッスンと、'
        '印刷できるワークシート。',
    lead: (t, n) => '紙とえんぴつを用意しよう。$nステップでかけるよ。新しい線は青、前の線はグレー。',
    steps: 'ステップ',
    stepLabel: (n) => 'ステップ$n',
    eraseHint: 'たすけ線を消そう。',
    freeHint: '自分のもようをかこう。',
    meta: (d, n, a) => 'むずかしさ $d/5 · $nステップ · $a歳から',
    worksheet: 'ワークシートをダウンロード（PDF）',
    worksheetNote: 'ステップ、なぞり用のうすい絵、自分でかくための空きスペース。',
    app: 'Hayaloでうごかそう',
    appBody:
        'Hayaloアプリでは、このレッスンを一歩ずつ案内します。絵ができたら写真を'
        'とると、画面の中でうごきだします。',
    appStore: 'App Storeからダウンロード',
    googlePlay: 'Google Play で手に入れよう',
    soon: 'App StoreとGoogle Playで近日公開。',
    more: 'ほかのレッスン',
    traceIt: 'なぞってみよう',
    drawIt: 'こんどは自分でかいてみよう！',
    tagline: 'かいて、うごかそう。',
  ),
  'ko': SiteCopy(
    lang: 'ko',
    languageName: '한국어',
    section: 'ko/draw',
    home: 'ko/draw/index.html',
    support: 'en/support.html',
    privacy: 'en/privacy.html',
    supportName: '지원',
    privacyName: '개인정보',
    lessons: '그리기 수업',
    lessonsIntro:
        '종이와 연필로 한 단계씩 따라 그리는 어린이용 쉬운 그림. 모든 수업에 '
        '인쇄용 학습지가 있어요.',
    howTo: (t) => '$t 그리기',
    description: (t, n) => '$t 그리기: $n단계로 쉽게 따라 그리는 어린이 그림 수업과 인쇄용 학습지.',
    lead: (t, n) =>
        '종이와 연필을 준비해요. $n단계면 완성! 새 선은 파란색, 앞에서 그린 선은 '
        '회색이에요.',
    steps: '단계',
    stepLabel: (n) => '$n단계',
    eraseHint: '도움선을 지워요.',
    freeHint: '나만의 무늬를 그려요.',
    meta: (d, n, a) => '난이도 $d/5 · $n단계 · $a세 이상',
    worksheet: '학습지 내려받기 (PDF)',
    worksheetNote: '단계 그림, 따라 그릴 흐린 그림, 직접 그릴 빈칸.',
    app: 'Hayalo로 살아나게 해요',
    appBody:
        'Hayalo 앱에서는 이 수업을 한 단계씩 안내해요. 그림을 다 그리고 사진을 '
        '찍으면 화면 속에서 살아 움직여요.',
    appStore: 'App Store에서 다운로드',
    googlePlay: 'Google Play에서 다운로드',
    soon: 'App Store와 Google Play에 곧 출시됩니다.',
    more: '다른 수업',
    traceIt: '따라 그려요',
    drawIt: '이제 혼자 그려 봐요!',
    tagline: '그리면, 살아나요.',
  ),
  'ar': SiteCopy(
    lang: 'ar',
    languageName: 'العربية',
    section: 'ar/draw',
    home: 'ar/draw/index.html',
    support: 'en/support.html',
    privacy: 'en/privacy.html',
    supportName: 'الدعم',
    privacyName: 'الخصوصية',
    lessons: 'دروس الرسم',
    lessonsIntro:
        'رسوم سهلة خطوة بخطوة للأطفال بالورق والقلم. ولكل درس ورقة عمل '
        'للطباعة.',
    howTo: (t) => 'طريقة رسم $t',
    description: (t, n) =>
        'ارسم $t في $n ${_arSteps(n)}: درس رسم سهل خطوة بخطوة للأطفال، مع '
        'ورقة عمل للطباعة.',
    lead: (t, n) =>
        'جهّز ورقتك وقلمك: عدد الخطوات $n. الخطوط الجديدة زرقاء، والسابقة '
        'رمادية.',
    steps: 'الخطوات',
    stepLabel: (n) => 'الخطوة $n',
    eraseHint: 'امسح الخطوط المساعدة.',
    freeHint: 'أضف زخارفك.',
    meta: (d, n, a) => 'الصعوبة $d/5 · عدد الخطوات: $n · العمر $a+',
    worksheet: 'نزّل ورقة العمل (PDF)',
    worksheetNote: 'الخطوات، ورسمة باهتة للشفّ فوقها، ومساحة فارغة لرسمتك.',
    app: 'اجعلها حيّة مع Hayalo',
    appBody:
        'في تطبيق Hayalo يُعرض هذا الدرس خطوة بخطوة. وعندما تنتهي الرسمة، '
        'التقط صورتها فتصبح حيّة على الشاشة.',
    appStore: 'حمّل من App Store',
    googlePlay: 'احصل عليه من Google Play',
    soon: 'قريبًا على App Store وGoogle Play.',
    more: 'دروس أخرى',
    traceIt: 'اشفّ فوقها',
    drawIt: 'الآن ارسم أنت!',
    tagline: 'ارسمها وشاهدها تتحرك.',
    rtl: true,
  ),
};

/// "Steps" after a number in Arabic: plural from 3 to 10, singular above.
String _arSteps(int n) => n >= 3 && n <= 10 ? 'خطوات' : 'خطوة';

/// Turkish lower case (I → ı, İ → i), which `toLowerCase` gets wrong.
String _lowerTr(String s) =>
    s.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

extension on String {
  String get capitalized {
    if (isEmpty) return this;
    final first = this[0] == 'i' ? 'İ' : this[0].toUpperCase();
    return '$first${substring(1)}';
  }
}
