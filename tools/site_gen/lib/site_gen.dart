/// Builds Hayalo's static site (SPEC §11): one page per lesson and
/// language with step pictures and a printable worksheet, an index per
/// language, `hreflang` links and a sitemap. Pure Dart, no network.
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:lesson_core/lesson_core.dart';
import 'package:path/path.dart' as p;

import 'src/copy.dart';
import 'src/drawing.dart';
import 'src/worksheet.dart';

export 'src/copy.dart' show SiteCopy, kSiteCopy;
export 'src/drawing.dart' show svgPathData;
export 'src/worksheet.dart' show WorksheetFonts, worksheetPdf, worksheetTexts;

/// A lesson with the path it belongs to.
class SiteLesson {
  const SiteLesson(this.lesson, this.path);

  final Lesson lesson;
  final LearningPath path;
}

/// What was written.
class SiteReport {
  final List<String> pages = [];
  final List<String> worksheets = [];
}

/// Reads `paths.json` and the lessons it lists, in order. Lessons that do
/// not parse stop the build: a broken page must not go live. A monthly pack
/// is left out before its day ([today], by default now), as in the app.
List<SiteLesson> loadLessons(Directory content, {DateTime? today}) {
  final catalog = decodePathCatalog(
    File(p.join(content.path, 'paths.json')).readAsStringSync(),
  );
  if (catalog.value == null) {
    throw StateError('paths.json: ${catalog.issues.join('; ')}');
  }
  final out = <SiteLesson>[];
  final day = today ?? DateTime.now();
  final paths = [
    for (final p in catalog.value!.paths)
      if (p.outOn(day)) p,
  ]..sort((a, b) => a.order.compareTo(b.order));
  for (final path in paths) {
    for (final id in path.lessons) {
      final dot = id.indexOf('.');
      final file = File(
        p.join(
          content.path,
          'lessons',
          id.substring(0, dot),
          id.substring(dot + 1),
          'lesson.json',
        ),
      );
      final parsed = decodeLesson(file.readAsStringSync());
      if (parsed.value == null) {
        throw StateError('$id: ${parsed.issues.join('; ')}');
      }
      out.add(SiteLesson(parsed.value!, path));
    }
  }
  return out;
}

/// ASCII URL slug of [text]: Turkish and other Latin letters lose their
/// marks; anything else becomes a hyphen.
String slugify(String text) {
  const map = {
    'ı': 'i', 'İ': 'i', 'ğ': 'g', 'Ğ': 'g', 'ü': 'u', 'Ü': 'u', //
    'ş': 's', 'Ş': 's', 'ö': 'o', 'Ö': 'o', 'ç': 'c', 'Ç': 'c',
    'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a',
    'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e', 'ì': 'i', 'í': 'i',
    'î': 'i', 'ï': 'i', 'ò': 'o', 'ó': 'o', 'ô': 'o', 'ù': 'u',
    'ú': 'u', 'û': 'u', 'ñ': 'n', 'ą': 'a', 'ć': 'c', 'ę': 'e',
    'ł': 'l', 'ń': 'n', 'ś': 's', 'ź': 'z', 'ż': 'z', 'Ł': 'l',
  };
  final b = StringBuffer();
  for (final ch in text.split('')) {
    final lower = ch.toLowerCase();
    b.write(map[ch] ?? map[lower] ?? lower);
  }
  return b
      .toString()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}

/// The site: [staticDir] (the hand-written pages) copied into [out], plus
/// the lesson pages for every language in [locales] (default: all of
/// [kSiteCopy]).
///
/// [baseUrl] makes the absolute links (canonical, hreflang, sitemap).
/// Without [appStoreUrl] / [playUrl] the pages say the app is coming soon.
Future<SiteReport> generateSite({
  required Directory content,
  required Directory staticDir,
  required Directory out,
  required String baseUrl,
  required WorksheetFonts fonts,
  List<String>? locales,
  String? appStoreUrl,
  String? playUrl,
  DateTime? today,
}) async {
  final base = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
  final lessons = loadLessons(content, today: today);
  final copies = [for (final l in locales ?? kSiteCopy.keys) kSiteCopy[l]!];
  // A worksheet with a character its fonts lack would print a hole: stop
  // before anything is written.
  for (final copy in copies) {
    final missing = fonts.missing(copy.lang, [
      for (final l in lessons.where((l) => l.path.shownIn(copy.lang)))
        ...worksheetTexts(l.lesson, copy),
    ]);
    if (missing.isNotEmpty) {
      throw StateError(
        'The ${copy.lang} worksheet fonts lack "${missing.join()}": run '
        'python tools/site_gen/fonts/make_fonts.py',
      );
    }
  }
  if (out.existsSync()) out.deleteSync(recursive: true);
  _copyDir(staticDir, out);
  final report = SiteReport();

  // Slug of every lesson in every language: unique within the language.
  final slugs = <String, Map<String, String>>{};
  for (final copy in copies) {
    final taken = <String>{};
    final map = slugs[copy.lang] = {};
    for (final l in lessons.where((l) => l.path.shownIn(copy.lang))) {
      var slug = slugify(l.lesson.title.resolve(copy.lang));
      if (slug.isEmpty) slug = _idName(l.lesson.id);
      if (!taken.add(slug)) {
        slug = '$slug-${_idName(l.lesson.id)}';
        taken.add(slug);
      }
      map[l.lesson.id] = slug;
    }
  }
  String lessonPath(String lang, String id) =>
      '${kSiteCopy[lang]!.section}/${slugs[lang]![id]}/';

  final sitemap = <(String, Map<String, String>)>[];
  final indexAlternates = {
    for (final c in copies) c.lang: '$base${c.section}/',
  };
  // Only the hand-written pages; languages without them borrow English
  // support and privacy pages, listed once.
  bool handWritten(String page) => File(p.join(out.path, page)).existsSync();
  final homeAlternates = {
    for (final c in copies)
      if (handWritten(c.home)) c.lang: '$base${c.home}',
  };
  final listed = <String>{};
  for (final copy in copies) {
    for (final page in [copy.home, copy.support, copy.privacy]) {
      if (handWritten(page) && listed.add(page)) {
        sitemap.add((
          '$base$page',
          page == copy.home ? homeAlternates : const {},
        ));
      }
    }
  }

  for (final copy in copies) {
    final lang = copy.lang;
    // Culture paths only in their own language (SPEC Faz 7).
    final shown = [
      for (final l in lessons)
        if (l.path.shownIn(lang)) l,
    ];
    // The lesson pages.
    for (final (i, l) in shown.indexed) {
      final lesson = l.lesson;
      final rel = lessonPath(lang, lesson.id);
      final alternates = {
        for (final c in copies)
          if (l.path.shownIn(c.lang))
            c.lang: '$base${lessonPath(c.lang, lesson.id)}',
      };
      final related = [
        for (final o in shown)
          if (o.path.id == l.path.id && o.lesson.id != lesson.id) o,
      ];
      // Neighbours first, so every lesson links to the next one.
      related.sort(
        (a, b) => (shown.indexOf(a) - i).abs().compareTo(
          (shown.indexOf(b) - i).abs(),
        ),
      );
      final pdfName = '${slugs[lang]![lesson.id]}.pdf';
      _write(
        out,
        '${rel}index.html',
        _lessonPage(
          copy: copy,
          copies: copies,
          lesson: l,
          rel: rel,
          url: '$base$rel',
          alternates: alternates,
          pdfName: pdfName,
          related: [
            for (final o in related.take(6))
              (o.lesson, lessonPath(lang, o.lesson.id)),
          ],
          appStoreUrl: appStoreUrl,
          playUrl: playUrl,
        ),
      );
      report.pages.add('${rel}index.html');
      sitemap.add(('$base$rel', alternates));

      final pdf = await worksheetPdf(lesson, copy, fonts);
      File(p.join(out.path, rel, pdfName)).writeAsBytesSync(pdf);
      report.worksheets.add('$rel$pdfName');
    }

    // The index of the language.
    final rel = '${copy.section}/';
    _write(
      out,
      '${rel}index.html',
      _indexPage(
        copy: copy,
        copies: copies,
        rel: rel,
        url: '$base$rel',
        alternates: indexAlternates,
        lessons: [for (final l in shown) (l, lessonPath(lang, l.lesson.id))],
      ),
    );
    report.pages.add('${rel}index.html');
    sitemap.add(('$base$rel', indexAlternates));
  }

  _write(out, 'sitemap.xml', _sitemap(sitemap));
  _write(
    out,
    'robots.txt',
    'User-agent: *\nAllow: /\n\nSitemap: ${base}sitemap.xml\n',
  );
  return report;
}

String _idName(String id) =>
    id.substring(id.indexOf('.') + 1).replaceAll(RegExp(r'_\d+$'), '');

void _copyDir(Directory from, Directory to) {
  for (final entity in from.listSync(recursive: true)) {
    if (entity is! File) continue;
    final rel = p.relative(entity.path, from: from.path);
    if (rel == 'README.md') continue;
    final target = File(p.join(to.path, rel))
      ..parent.createSync(recursive: true);
    entity.copySync(target.path);
  }
}

void _write(Directory out, String rel, String text) {
  File(p.join(out.path, rel))
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(text);
}

/// From a page at [rel] (a directory path, e.g. `cizim/balik/`) back to the
/// site root.
String _up(String rel) => '../' * '/'.allMatches(rel).length;

String _head({
  required SiteCopy copy,
  required String title,
  required String description,
  required String url,
  required Map<String, String> alternates,
  required String root,
}) {
  final b = StringBuffer()
    ..writeln('<!doctype html>')
    ..writeln('<html lang="${copy.lang}"${copy.rtl ? ' dir="rtl"' : ''}>')
    ..writeln('<head>')
    ..writeln('  <meta charset="utf-8">')
    ..writeln(
      '  <meta name="viewport" content="width=device-width, initial-scale=1">',
    )
    ..writeln('  <title>${escapeHtml(title)}</title>')
    ..writeln(
      '  <meta name="description" content="${escapeHtml(description)}">',
    )
    ..writeln('  <link rel="canonical" href="$url">');
  for (final e in alternates.entries) {
    b.writeln('  <link rel="alternate" hreflang="${e.key}" href="${e.value}">');
  }
  final fallback = alternates['en'] ?? alternates.values.first;
  b
    ..writeln('  <link rel="alternate" hreflang="x-default" href="$fallback">')
    ..writeln('  <meta property="og:type" content="article">')
    ..writeln('  <meta property="og:title" content="${escapeHtml(title)}">')
    ..writeln(
      '  <meta property="og:description" content="${escapeHtml(description)}">',
    )
    ..writeln('  <meta property="og:url" content="$url">')
    ..writeln('  <link rel="stylesheet" href="${root}style.css">')
    ..writeln('</head>')
    ..writeln('<body>');
  return b.toString();
}

String _header(SiteCopy copy, String root) =>
    '<header>\n'
    '  <a class="brand" href="$root${copy.home}">Hayalo</a>\n'
    '  <nav><a href="$root${copy.section}/">${copy.lessons}</a>'
    '<a href="$root${copy.support}"${_borrowed(copy, copy.support)}>'
    '${copy.supportName}</a></nav>\n'
    '</header>\n';

/// `hreflang` of a link to a page in another language (the English support
/// and privacy pages the other languages borrow).
String _borrowed(SiteCopy copy, String page) =>
    page.startsWith('en/') && copy.lang != 'en' ? ' hreflang="en"' : '';

/// Support, privacy, the lesson index in every other language, copyright.
String _footer(SiteCopy copy, String root, List<SiteCopy> copies) {
  final b = StringBuffer('<footer>\n  <p>')
    ..write(
      '<a href="$root${copy.support}"${_borrowed(copy, copy.support)}>'
      '${copy.supportName}</a>',
    )
    ..write(
      '<a href="$root${copy.privacy}"${_borrowed(copy, copy.privacy)}>'
      '${copy.privacyName}</a>',
    )
    ..writeln('© 2026 Güneş Labs</p>')
    ..write('  <p class="langs">');
  for (final o in copies.where((c) => c.lang != copy.lang)) {
    b.write(
      '<a href="$root${o.section}/" hreflang="${o.lang}" lang="${o.lang}">'
      '${o.languageName}</a>',
    );
  }
  b.writeln('</p>\n</footer>\n</body>\n</html>');
  return b.toString();
}

String _storeButtons(SiteCopy copy, String? appStoreUrl, String? playUrl) {
  if (appStoreUrl == null && playUrl == null) {
    return '  <p class="note">${copy.soon}</p>\n';
  }
  final b = StringBuffer('  <p class="stores">');
  if (appStoreUrl != null) {
    b.write('<a class="button" href="$appStoreUrl">${copy.appStore}</a>');
  }
  if (playUrl != null) {
    b.write('<a class="button" href="$playUrl">${copy.googlePlay}</a>');
  }
  b.writeln('</p>');
  return b.toString();
}

String _lessonPage({
  required SiteCopy copy,
  required List<SiteCopy> copies,
  required SiteLesson lesson,
  required String rel,
  required String url,
  required Map<String, String> alternates,
  required String pdfName,
  required List<(Lesson, String)> related,
  String? appStoreUrl,
  String? playUrl,
}) {
  final l = lesson.lesson;
  final lang = copy.lang;
  final root = _up(rel);
  final title = l.title.resolve(lang);
  final steps = l.steps.length;
  final frame = lessonFrame(l);
  final heading = copy.howTo(title);
  final b = StringBuffer()
    ..write(
      _head(
        copy: copy,
        title: '$heading | Hayalo',
        description: copy.description(title, steps),
        url: url,
        alternates: alternates,
        root: root,
      ),
    )
    ..write(_header(copy, root))
    ..writeln('<main class="lesson">')
    ..writeln(
      '  <p class="crumbs"><a href="../">${copy.lessons}</a> › '
      '${escapeHtml(lesson.path.title.resolve(lang))}</p>',
    )
    ..writeln('  <h1>${escapeHtml(heading)}</h1>')
    ..writeln('  <p class="lead">${escapeHtml(copy.lead(title, steps))}</p>')
    ..writeln(
      '  <figure class="hero">${svg(finalPicture(l), frame, label: title)}'
      '</figure>',
    )
    ..writeln(
      '  <p class="meta">${copy.meta(l.difficulty, steps, l.ageMin)}</p>',
    )
    ..writeln('  <h2>${copy.steps}</h2>')
    ..writeln('  <ol class="steps">');
  for (final (i, step) in l.steps.indexed) {
    final text = step.instruction.resolve(lang);
    final shown = text.isNotEmpty
        ? text
        : switch (step.mode) {
            StepMode.eraseGuides => copy.eraseHint,
            StepMode.freeform => copy.freeHint,
            StepMode.draw => '',
          };
    b.writeln(
      '    <li><figure>${svg(stepPicture(l, i), frame, label: shown)}'
      '</figure><p><span class="n">${copy.stepLabel(i + 1)}</span> '
      '${escapeHtml(shown)}</p></li>',
    );
  }
  b
    ..writeln('  </ol>')
    ..writeln(
      '  <p class="print"><a class="button" href="$pdfName" download>'
      '${copy.worksheet}</a><br><span class="hint">${copy.worksheetNote}'
      '</span></p>',
    )
    ..writeln('  <section class="app">')
    ..writeln('  <h2>${copy.app}</h2>')
    ..writeln('  <p>${copy.appBody}</p>')
    ..write(_storeButtons(copy, appStoreUrl, playUrl))
    ..writeln('  </section>');
  if (related.isNotEmpty) {
    b
      ..writeln('  <h2>${copy.more}</h2>')
      ..write(_grid(copy, related, root));
  }
  b
    ..writeln('</main>')
    ..write(_footer(copy, root, copies));
  return b.toString();
}

String _grid(SiteCopy copy, List<(Lesson, String)> lessons, String root) {
  final b = StringBuffer('  <ul class="grid">\n');
  for (final (l, path) in lessons) {
    final title = l.title.resolve(copy.lang);
    b.writeln(
      '    <li><a href="$root$path">'
      '${svg(finalPicture(l), lessonFrame(l), label: title)}'
      '<span>${escapeHtml(title)}</span></a></li>',
    );
  }
  b.writeln('  </ul>');
  return b.toString();
}

String _indexPage({
  required SiteCopy copy,
  required List<SiteCopy> copies,
  required String rel,
  required String url,
  required Map<String, String> alternates,
  required List<(SiteLesson, String)> lessons,
}) {
  final root = _up(rel);
  final b = StringBuffer()
    ..write(
      _head(
        copy: copy,
        title: '${copy.lessons} | Hayalo',
        description: copy.lessonsIntro,
        url: url,
        alternates: alternates,
        root: root,
      ),
    )
    ..write(_header(copy, root))
    ..writeln('<main>')
    ..writeln('  <h1>${copy.lessons}</h1>')
    ..writeln('  <p class="lead">${copy.lessonsIntro}</p>');
  String? pathId;
  final group = <(Lesson, String)>[];
  void flush() {
    if (group.isEmpty) return;
    b.write(_grid(copy, group, root));
    group.clear();
  }

  for (final (l, path) in lessons) {
    if (l.path.id != pathId) {
      flush();
      pathId = l.path.id;
      b.writeln('  <h2>${escapeHtml(l.path.title.resolve(copy.lang))}</h2>');
    }
    group.add((l.lesson, path));
  }
  flush();
  b
    ..writeln('</main>')
    ..write(_footer(copy, root, copies));
  return b.toString();
}

String _sitemap(List<(String, Map<String, String>)> urls) {
  final b = StringBuffer()
    ..writeln('<?xml version="1.0" encoding="UTF-8"?>')
    ..writeln(
      '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" '
      'xmlns:xhtml="http://www.w3.org/1999/xhtml">',
    );
  for (final (url, alternates) in urls) {
    b.writeln('  <url>\n    <loc>$url</loc>');
    for (final e in alternates.entries) {
      b.writeln(
        '    <xhtml:link rel="alternate" hreflang="${e.key}" '
        'href="${e.value}"/>',
      );
    }
    b.writeln('  </url>');
  }
  b.writeln('</urlset>');
  return b.toString();
}

/// Languages whose worksheets need a font of their own (`fonts/`, made by
/// `fonts/make_fonts.py`).
const kScriptFonts = {
  'ja': 'NotoSansJP',
  'ko': 'NotoSansKR',
  'ar': 'NotoSansArabic',
};

/// Roboto and the [kScriptFonts] from `tools/site_gen/fonts/`.
WorksheetFonts loadFonts(Directory fontsDir) {
  ByteData read(String name) =>
      ByteData.sublistView(File(p.join(fontsDir.path, name)).readAsBytesSync());
  return WorksheetFonts(
    read('Roboto-Regular.ttf'),
    read('Roboto-Bold.ttf'),
    scripts: {
      for (final MapEntry(key: lang, value: family) in kScriptFonts.entries)
        lang: (read('$family-Regular.ttf'), read('$family-Bold.ttf')),
    },
  );
}
