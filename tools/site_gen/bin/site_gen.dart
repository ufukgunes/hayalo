import 'dart:io';

import 'package:args/args.dart';
import 'package:path/path.dart' as p;
import 'package:site_gen/site_gen.dart';

/// dart run tools/site_gen/bin/site_gen.dart [--base-url https://…]
///
/// Writes the whole site (the hand-written pages in `site/` plus a page and
/// a worksheet per lesson and language) to `build/site/`.
Future<void> main(List<String> args) async {
  final parser = ArgParser()
    ..addOption(
      'base-url',
      defaultsTo: 'https://SITE_URL/',
      help: 'Where the site is served (canonical, hreflang and sitemap).',
    )
    ..addOption('out', defaultsTo: 'build/site', help: 'Output directory.')
    ..addOption('app-store-url', help: 'App Store listing (store button).')
    ..addOption('play-url', help: 'Google Play listing (store button).')
    ..addOption(
      'today',
      help:
          'Build the site as on this day (YYYY-MM-DD), e.g. to look at a '
          'monthly pack before it is out.',
    )
    ..addFlag('help', abbr: 'h', negatable: false);
  final options = parser.parse(args);
  if (options.flag('help')) {
    stdout.writeln(parser.usage);
    return;
  }
  final root = _repoRoot();
  final out = options.option('out')!;
  final report = await generateSite(
    content: Directory(p.join(root, 'content')),
    staticDir: Directory(p.join(root, 'site')),
    out: Directory(p.isAbsolute(out) ? out : p.join(root, out)),
    baseUrl: options.option('base-url')!,
    fonts: loadFonts(Directory(p.join(root, 'tools', 'site_gen', 'fonts'))),
    appStoreUrl: options.option('app-store-url'),
    playUrl: options.option('play-url'),
    today: switch (options.option('today')) {
      null => null,
      final day => DateTime.parse(day),
    },
  );
  stdout.writeln(
    '${report.pages.length} pages and ${report.worksheets.length} '
    'worksheets in $out',
  );
}

/// The repository root: the first directory up from here with the content.
String _repoRoot() {
  var dir = Directory.current.absolute;
  while (!File(p.join(dir.path, 'content', 'paths.json')).existsSync()) {
    final parent = dir.parent;
    if (parent.path == dir.path) {
      throw StateError('Run site_gen inside the Hayalo repository.');
    }
    dir = parent;
  }
  return dir.path;
}
