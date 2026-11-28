import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../data/clip_writer.dart';
import '../data/database.dart';
import '../data/photo_store.dart';
import '../state/app_state.dart';
import 'widgets.dart';

/// One drawing in the book, with what to print under it.
class ArtBookPage {
  const ArtBookPage(this.artwork, {required this.caption, required this.date});

  final Artwork artwork;

  /// The lesson's title, or "my own drawing".
  final String caption;
  final String date;
}

/// The book's words, already in the child's language.
class ArtBookText {
  const ArtBookText({
    required this.title,
    required this.subtitle,
    required this.summary,
    required this.closing,
    required this.tagline,
  });

  /// The child's name.
  final String title;

  /// "Drawings of 2026".
  final String subtitle;

  /// "12 drawings".
  final String summary;
  final String closing;
  final String tagline;
}

/// Makes the year-end art book (SPEC Faz 7) as a PDF file.
abstract interface class ArtBookMaker {
  Future<ClipFile?> make(List<ArtBookPage> pages, ArtBookText text);
}

final artBookMakerProvider = Provider<ArtBookMaker>(
  (ref) => DeviceArtBookMaker(store: ref.watch(photoStoreProvider)),
);

/// Builds the book on the device: the cut-out drawing where there is one,
/// otherwise the photo, made small enough to keep the file light.
class DeviceArtBookMaker implements ArtBookMaker {
  DeviceArtBookMaker({
    required this.store,
    AssetBundle? bundle,
    Future<Directory> Function()? directory,
  }) : _bundle = bundle ?? rootBundle,
       _directory = directory ?? getTemporaryDirectory;

  final PhotoStore store;
  final AssetBundle _bundle;
  final Future<Directory> Function() _directory;

  @override
  Future<ClipFile?> make(List<ArtBookPage> pages, ArtBookText text) async {
    final images = <(ArtBookPage, Uint8List)>[];
    for (final page in pages) {
      final png = await _picture(page.artwork);
      if (png != null) images.add((page, png));
    }
    if (images.isEmpty) return null;
    final bytes = await artBookPdf(
      images,
      text,
      regular: await _bundle.load('assets/fonts/Roboto-Regular.ttf'),
      bold: await _bundle.load('assets/fonts/Roboto-Bold.ttf'),
      mascot: await mascotPng(),
    );
    final dir = Directory(p.join((await _directory()).path, 'books'))
      ..createSync(recursive: true);
    final file = File(p.join(dir.path, 'hayalo-art-book.pdf'))
      ..writeAsBytesSync(bytes, flush: true);
    return ClipFile(file.path, 'application/pdf');
  }

  Future<Uint8List?> _picture(Artwork artwork) async {
    final texture = artwork.texturePath;
    if (texture != null && store.file(texture).existsSync()) {
      return store.file(texture).readAsBytes();
    }
    final photo = store.file(artwork.photoPath);
    if (!photo.existsSync()) return null;
    try {
      return await downscalePng(await photo.readAsBytes(), 1000);
    } on Object {
      return null;
    }
  }
}

/// [encoded] (any format the platform reads) as a PNG at most [side] pixels
/// on its longer side.
Future<Uint8List> downscalePng(Uint8List encoded, int side) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(encoded);
  final codec = await ui.instantiateImageCodecWithSize(
    buffer,
    getTargetSize: (w, h) {
      final k = math.min(1.0, side / math.max(w, h));
      return ui.TargetImageSize(
        width: (w * k).round(),
        height: (h * k).round(),
      );
    },
  );
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

/// Hayalo the pencil as a PNG, for the cover.
Future<Uint8List> mascotPng() async {
  const size = ui.Size(180, 300);
  final recorder = ui.PictureRecorder();
  const MascotPainter().paint(ui.Canvas(recorder), size);
  final image = await recorder.endRecording().toImage(180, 300);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

const PdfColor _ink = PdfColor.fromInt(0xFF233142);
const PdfColor _sea = PdfColor.fromInt(0xFF219EBC);
const PdfColor _cream = PdfColor.fromInt(0xFFFFF8EC);

/// The book: a cover, two drawings a page with their captions, and a last
/// page that counts them.
Future<Uint8List> artBookPdf(
  List<(ArtBookPage, Uint8List)> pictures,
  ArtBookText text, {
  required ByteData regular,
  required ByteData bold,
  required Uint8List mascot,
}) async {
  final doc = pw.Document(
    title: '${text.title} ${text.subtitle}',
    creator: 'Hayalo',
    producer: 'Hayalo',
    theme: pw.ThemeData.withFont(
      base: pw.Font.ttf(regular),
      bold: pw.Font.ttf(bold),
    ),
  );
  final pencil = pw.MemoryImage(mascot);
  pw.Widget page(List<pw.Widget> children) => pw.Container(
    color: _cream,
    padding: const pw.EdgeInsets.all(36),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: children,
    ),
  );
  const format = PdfPageFormat.a4;

  doc.addPage(
    pw.Page(
      pageFormat: format,
      margin: pw.EdgeInsets.zero,
      build: (_) => page([
        pw.Spacer(),
        pw.Center(child: pw.Image(pencil, height: 220)),
        pw.SizedBox(height: 28),
        pw.Text(
          text.title,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            fontSize: 38,
            fontWeight: pw.FontWeight.bold,
            color: _ink,
          ),
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          text.subtitle,
          textAlign: pw.TextAlign.center,
          style: const pw.TextStyle(fontSize: 26, color: _sea),
        ),
        pw.Spacer(),
        pw.Text(
          'Hayalo · ${text.tagline}',
          textAlign: pw.TextAlign.center,
          style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey600),
        ),
      ]),
    ),
  );

  pw.Widget drawing(ArtBookPage info, Uint8List png) => pw.Expanded(
    child: pw.Column(
      children: [
        pw.Expanded(
          child: pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(16)),
            ),
            child: pw.Center(
              child: pw.Image(pw.MemoryImage(png), fit: pw.BoxFit.contain),
            ),
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          info.caption,
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            color: _ink,
          ),
        ),
        pw.Text(
          info.date,
          style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
        ),
      ],
    ),
  );

  for (var i = 0; i < pictures.length; i += 2) {
    final pair = pictures.skip(i).take(2).toList();
    doc.addPage(
      pw.Page(
        pageFormat: format,
        margin: pw.EdgeInsets.zero,
        build: (_) => page([
          drawing(pair[0].$1, pair[0].$2),
          pw.SizedBox(height: 24),
          if (pair.length > 1)
            drawing(pair[1].$1, pair[1].$2)
          else
            pw.Expanded(child: pw.SizedBox()),
        ]),
      ),
    );
  }

  doc.addPage(
    pw.Page(
      pageFormat: format,
      margin: pw.EdgeInsets.zero,
      build: (_) => page([
        pw.Spacer(),
        pw.Text(
          text.summary,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
            fontSize: 30,
            fontWeight: pw.FontWeight.bold,
            color: _ink,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Text(
          text.closing,
          textAlign: pw.TextAlign.center,
          style: const pw.TextStyle(fontSize: 22, color: _sea),
        ),
        pw.SizedBox(height: 24),
        pw.Center(child: pw.Image(pencil, height: 120)),
        pw.Spacer(),
      ]),
    ),
  );
  return doc.save();
}
