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

  /// Paths of the hand-written pages (relative to the site root).
  final String home;
  final String support;
  final String privacy;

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
    app: 'Kalemo ile canlandır',
    appBody:
        'Kalemo uygulamasında bu ders sesli anlatımla oynar. Çizim bitince '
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
    app: 'Bring it to life with Kalemo',
    appBody:
        'In the Kalemo app this lesson plays with narration. When the drawing '
        'is done, take a photo: it comes alive on screen.',
    appStore: 'Download on the App Store',
    googlePlay: 'Get it on Google Play',
    soon: 'Coming soon to the App Store and Google Play.',
    more: 'More lessons',
    traceIt: 'Trace over it',
    drawIt: 'Now you draw!',
    tagline: 'Draw it. Watch it come alive.',
  ),
};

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
