import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:lesson_core/lesson_render.dart';

import '../controller/studio_controller.dart';
import '../model/studio_doc.dart';
import 'platform_io.dart';

/// Renders the finished drawing on white as a square PNG.
Future<Uint8List> renderThumbnail(
  LessonGeometry geometry, {
  int size = 256,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final rect = ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble());
  canvas.drawRect(rect, ui.Paint()..color = const ui.Color(0xFFFFFFFF));
  LessonPainter(
    geometry: geometry,
    frame: const LessonFrame.finished(),
    style: const LessonPaintStyle(activeColor: ui.Color(0xFF222222)),
  ).paint(canvas, rect.size);
  final image = await recorder.endRecording().toImage(size, size);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

/// Collects `lesson.json`, `anim.json`, `thumb.png` and the narration files
/// picked in this session.
Future<ExportBundle> buildExportBundle(StudioController c) async {
  final lesson = c.lesson;
  final files = <String, Uint8List>{
    'lesson.json': utf8.encode(encodeContentJson(lesson.toJson())),
    'anim.json': utf8.encode(encodeContentJson(c.doc.toAnimSpec().toJson())),
    'thumb.png': await renderThumbnail(c.geometry),
  };
  for (final step in lesson.steps) {
    for (final path in step.audio.values) {
      final bytes = c.audioFiles[path];
      // Audio from a previously exported lesson is already on disk.
      if (bytes != null) files[path] = bytes;
    }
  }
  return ExportBundle(path: c.doc.path, name: c.doc.name, files: files);
}

/// Result of opening files the author picked.
class OpenResult {
  const OpenResult({this.doc, this.messages = const []});

  final StudioDoc? doc;
  final List<String> messages;
}

/// Opens an exported lesson: `lesson.json`, optionally with its `anim.json`
/// selected alongside.
OpenResult openLessonFiles(List<PickedFile> files) {
  PickedFile? lessonFile;
  PickedFile? animFile;
  for (final f in files) {
    if (f.name == 'anim.json') {
      animFile = f;
    } else if (f.name.endsWith('.json')) {
      lessonFile = f;
    }
  }
  if (lessonFile == null) {
    return const OpenResult(messages: ['Select a lesson.json file.']);
  }
  final lesson = decodeLesson(utf8.decode(lessonFile.bytes));
  if (lesson.value == null) {
    return OpenResult(
      messages: [
        'Could not open ${lessonFile.name}:',
        for (final i in lesson.errors) '$i',
      ],
    );
  }
  final messages = <String>[];
  AnimSpec? anim;
  if (animFile != null) {
    final parsed = decodeAnimSpec(utf8.decode(animFile.bytes));
    anim = parsed.value;
    if (anim == null) {
      messages.add('anim.json ignored: ${parsed.errors.join('; ')}');
    }
  } else {
    messages.add('No anim.json selected: animation settings were reset.');
  }
  return OpenResult(
    doc: StudioDoc.fromLesson(lesson.value!, anim),
    messages: messages,
  );
}
