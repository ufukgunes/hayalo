import 'dart:io';

import 'package:lesson_core/lesson_core.dart';
import 'package:path/path.dart' as p;
import 'package:site_gen/site_gen.dart';
import 'package:site_gen/src/drawing.dart';
import 'package:test/test.dart';

/// The repository root (tests run from tools/site_gen).
final String root = p.normalize(p.join(Directory.current.path, '..', '..'));

/// Every relative link of the HTML files under [site] that leads nowhere.
List<String> brokenLinks(Directory site) {
  final broken = <String>[];
  final link = RegExp(r'''(?:href|src)="([^"#]+)"''');
  for (final file in site.listSync(recursive: true).whereType<File>()) {
    if (!file.path.endsWith('.html')) continue;
    for (final m in link.allMatches(file.readAsStringSync())) {
      final target = m.group(1)!;
      if (target.contains(':')) continue; // https:, mailto:
      var path = p.normalize(p.join(file.parent.path, target));
      if (target.endsWith('/')) path = p.join(path, 'index.html');
      if (!File(path).existsSync()) {
        broken.add('${p.relative(file.path, from: site.path)} → $target');
      }
    }
  }
  return broken;
}

void main() {
  group('slugify', () {
    test('drops Turkish and other Latin marks', () {
      expect(slugify('Balık'), 'balik');
      expect(slugify('Balon balığı'), 'balon-baligi');
      expect(slugify('Denizyıldızı'), 'denizyildizi');
      expect(slugify('İnek'), 'inek');
      expect(slugify('Żółw morski'), 'zolw-morski');
      expect(slugify('Pesce palla!'), 'pesce-palla');
    });

    test('is empty for other scripts (the lesson id stands in)', () {
      expect(slugify('クジラ'), isEmpty);
      expect(slugify('سمكة'), isEmpty);
    });
  });

  test('paths are the app\'s curve: quadratic segments between midpoints', () {
    const points = [LessonPoint(0, 0), LessonPoint(10, 0), LessonPoint(10, 10)];
    expect(svgPathData(points), 'M0 0Q10 0 10 5L10 10');
    expect(
      svgPathData(const [LessonPoint(1, 2), LessonPoint(3, 4)]),
      'M1 2L3 4',
    );
  });

  group('step pictures', () {
    late Lesson fish;
    setUpAll(() {
      fish = decodeLesson(
        File(
          p.join(root, 'content/lessons/sea/fish_01/lesson.json'),
        ).readAsStringSync(),
      ).value!;
    });

    test('show the step in blue over the earlier ones in grey', () {
      // The first step with lines of its own after some lines.
      final i = fish.steps.indexWhere(
        (s) => s.strokes.any((k) => !k.isGuide),
        fish.steps.indexWhere((s) => s.strokes.any((k) => !k.isGuide)) + 1,
      );
      final picture = stepPicture(fish, i);
      final now = fish.steps[i].strokes.length;
      expect(
        picture.reversed.take(now).map((s) => s.color),
        everyElement(kActive),
      );
      expect(picture.where((s) => s.color == kPast), isNotEmpty);
    });

    test('lose the helper lines once they are erased', () {
      final erase = fish.steps.indexWhere(
        (s) => s.mode == StepMode.eraseGuides,
      );
      expect(erase, greaterThan(0), reason: 'the fish has an erase step');
      expect(stepPicture(fish, erase - 1).where((s) => s.dashed), isNotEmpty);
      expect(stepPicture(fish, erase).where((s) => s.dashed), isEmpty);
      expect(finalPicture(fish).where((s) => s.dashed), isEmpty);
    });
  });

  group('the site', () {
    late Directory out;
    late SiteReport report;
    late List<SiteLesson> lessons;

    setUpAll(() async {
      out = Directory.systemTemp.createTempSync('hayalo_site_');
      lessons = loadLessons(Directory(p.join(root, 'content')));
      report = await generateSite(
        content: Directory(p.join(root, 'content')),
        staticDir: Directory(p.join(root, 'site')),
        out: out,
        baseUrl: 'https://example.org/hayalo',
        fonts: loadFonts(Directory(p.join(root, 'tools/site_gen/fonts'))),
        playUrl: 'https://play.example/hayalo',
      );
    });
    tearDownAll(() => out.deleteSync(recursive: true));

    String read(String rel) => File(p.join(out.path, rel)).readAsStringSync();

    test('has a page and a worksheet per lesson and language', () {
      // Culture paths are built in their own language only.
      final shown = {
        for (final lang in kSiteCopy.keys)
          lang: lessons.where((l) => l.path.shownIn(lang)).length,
      };
      final all = shown.values.reduce((a, b) => a + b);
      expect(report.pages, hasLength(all + kSiteCopy.length));
      expect(report.worksheets, hasLength(all));
      expect(report.pages, contains('cizim/simit/index.html'));
      expect(report.pages.where((p) => p.contains('simit')), hasLength(1));
      expect(report.pages, contains('cizim/balik/index.html'));
      expect(report.pages, contains('en/draw/fish/index.html'));
      expect(report.pages, contains('cizim/index.html'));
      expect(report.pages, contains('en/draw/index.html'));
      // Latin titles make the slug; other scripts use the lesson id.
      expect(report.pages, contains('it/disegnare/pesce/index.html'));
      expect(report.pages, contains('pl/rysowanie/zolw-morski/index.html'));
      expect(report.pages, contains('ja/draw/fish/index.html'));
      expect(report.pages, contains('ar/draw/index.html'));
    });

    test('languages without pages of their own', () {
      final ja = read('ja/draw/fish/index.html');
      expect(ja, contains('<html lang="ja">'));
      expect(ja, contains('<h1>さかなの描き方</h1>'));
      // The English support page, marked as English.
      expect(ja, contains('href="../../../en/support.html" hreflang="en"'));
      // Every language links to the others.
      expect(ja, contains('hreflang="ar" lang="ar">العربية</a>'));
      expect(
        ja,
        contains(
          'hreflang="it" href="https://example.org/hayalo/it/disegnare/pesce/"',
        ),
      );
      expect(
        read('ar/draw/fish/index.html'),
        contains('<html lang="ar" dir="rtl">'),
      );
      expect(
        read('pl/rysowanie/ryba/index.html'),
        contains('<h1>Ryba: jak narysować krok po kroku</h1>'),
      );
      // Their lesson index stands in for the home page.
      expect(
        read('ko/draw/index.html'),
        contains('<a class="brand" href="../../ko/draw/index.html">'),
      );
    });

    test('keeps the hand-written pages', () {
      for (final page in ['index.html', 'gizlilik.html', 'en/privacy.html']) {
        expect(File(p.join(out.path, page)).existsSync(), isTrue, reason: page);
      }
      expect(File(p.join(out.path, 'README.md')).existsSync(), isFalse);
    });

    test('a lesson page: heading, steps, worksheet, languages', () {
      final page = read('cizim/balik/index.html');
      expect(page, contains('<html lang="tr">'));
      expect(page, contains('<h1>Balık nasıl çizilir?</h1>'));
      expect(
        page,
        contains(
          '<link rel="canonical" href="https://example.org/hayalo/cizim/balik/">',
        ),
      );
      expect(
        page,
        contains(
          'hreflang="en" href="https://example.org/hayalo/en/draw/fish/"',
        ),
      );
      expect(page, contains('hreflang="x-default"'));
      final fish = lessons.first.lesson;
      expect('<li><figure><svg'.allMatches(page), hasLength(fish.steps.length));
      expect(page, contains(fish.steps.first.instruction.resolve('tr')));
      expect(page, contains('href="balik.pdf"'));
      // Only the store that has a listing gets a button.
      expect(page, contains('https://play.example/hayalo'));
      expect(page, isNot(contains("App Store'dan indir")));

      final en = read('en/draw/fish/index.html');
      expect(en, contains('<h1>How to draw a fish</h1>'));
      expect(
        read('en/draw/octopus/index.html'),
        contains('<h1>How to draw an octopus</h1>'),
      );
    });

    test('every lesson page links on to more lessons of its path', () {
      final page = read('cizim/balik/index.html');
      expect(page, contains('<h2>Diğer dersler</h2>'));
      expect(page, contains('href="../../cizim/denizyildizi/"'));
    });

    test('no link leads nowhere', () {
      expect(brokenLinks(out), isEmpty);
    });

    test('the sitemap lists every page with its translations', () {
      final sitemap = read('sitemap.xml');
      expect(
        '<url>'.allMatches(sitemap).length,
        report.pages.length + 6,
      ); // + home, support, privacy × 2
      expect(
        sitemap,
        contains('<loc>https://example.org/hayalo/cizim/balik/</loc>'),
      );
      expect(
        read('robots.txt'),
        contains('Sitemap: https://example.org/hayalo/sitemap.xml'),
      );
    });

    test('worksheets are small PDFs', () {
      for (final rel in report.worksheets) {
        final bytes = File(p.join(out.path, rel)).readAsBytesSync();
        expect(String.fromCharCodes(bytes.take(5)), '%PDF-', reason: rel);
        expect(bytes.length, lessThan(250 * 1024), reason: rel);
      }
    });
  });

  test('a monthly pack gets its pages on its day', () {
    final content = Directory(p.join(root, 'content'));
    bool has(DateTime day, String id) =>
        loadLessons(content, today: day).any((l) => l.lesson.id == id);
    expect(has(DateTime(2027, 1, 14), 'space.star_01'), isFalse);
    expect(has(DateTime(2027, 1, 15), 'space.star_01'), isTrue);
    expect(has(DateTime(2027, 1, 15), 'fairy.wand_01'), isFalse);
    expect(has(DateTime(2027, 2, 15), 'fairy.wand_01'), isTrue);

    // The daily build must not fail on a pack's day for want of a glyph.
    final fonts = loadFonts(Directory(p.join(root, 'tools/site_gen/fonts')));
    final every = loadLessons(content, today: DateTime(2100));
    for (final copy in kSiteCopy.values) {
      final texts = [
        for (final l in every.where((l) => l.path.shownIn(copy.lang)))
          ...worksheetTexts(l.lesson, copy),
      ];
      expect(fonts.missing(copy.lang, texts), isEmpty, reason: copy.lang);
    }
  });

  test('a character the worksheet fonts lack stops the build', () {
    final fonts = loadFonts(Directory(p.join(root, 'tools/site_gen/fonts')));
    expect(fonts.missing('ja', ['さかなの描き方', 'Hayalo · 1.']), isEmpty);
    expect(fonts.missing('ar', ['طريقة رسم سمكة']), isEmpty);
    expect(fonts.missing('tr', ['Balık nasıl çizilir?']), isEmpty);
    // A kanji no lesson uses, and Japanese in a Latin language.
    expect(fonts.missing('ja', ['鬱']), ['鬱']);
    expect(fonts.missing('it', ['さ']), ['さ']);
  });
}
