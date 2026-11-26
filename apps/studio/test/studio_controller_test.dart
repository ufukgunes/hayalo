import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lesson_core/lesson_core.dart';
import 'package:studio/src/controller/studio_controller.dart';
import 'package:studio/src/model/studio_doc.dart';

const _fishDir = '../../content/lessons/sea/fish_01';

List<LessonPoint> line(double x0, double y0, double x1, double y1) => [
  for (var i = 0; i <= 20; i++)
    LessonPoint(x0 + (x1 - x0) * i / 20, y0 + (y1 - y0) * i / 20),
];

void main() {
  test('re-exporting the fish lesson reproduces the repo files exactly', () {
    final lessonSource = File('$_fishDir/lesson.json').readAsStringSync();
    final animSource = File('$_fishDir/anim.json').readAsStringSync();
    final doc = StudioDoc.fromLesson(
      decodeLesson(lessonSource).value!,
      decodeAnimSpec(animSource).value,
    );
    expect(encodeContentJson(doc.toLesson().toJson()), lessonSource);
    expect(
      decodeAnimSpec(
        encodeContentJson(doc.toAnimSpec().toJson()),
      ).value!.toJson(),
      decodeAnimSpec(animSource).value!.toJson(),
    );
  });

  test('a freehand stroke is simplified, rounded and undoable', () {
    final c = StudioController();
    expect(c.addStroke(line(100.2, 100.4, 900.3, 100.1)), isTrue);
    final stroke = c.step.strokes.single;
    expect(stroke.points, const [LessonPoint(100, 100), LessonPoint(900, 100)]);
    expect(stroke.width, 8);
    expect(c.canUndo, isTrue);
    c.undo();
    expect(c.step.strokes, isEmpty);
    c.redo();
    expect(c.step.strokes, hasLength(1));
  });

  test('pen pressure scales the width, mouse does not', () {
    final c = StudioController()..setPen(width: 10);
    c.addStroke(line(0, 0, 100, 100), pressure: 0.9);
    c.addStroke(line(0, 0, 100, 100));
    c.setPen(pressure: false);
    c.addStroke(line(0, 0, 100, 100), pressure: 0.9);
    expect(c.step.strokes.map((s) => s.width), [14, 10, 10]);
  });

  test('guide pen and non-draw steps', () {
    final c = StudioController()..setPen(kind: StrokeKind.guide);
    c.addStroke(line(0, 500, 1000, 500));
    expect(c.step.strokes.single.isGuide, isTrue);
    c.addStep(StepMode.eraseGuides);
    expect(c.selectedStep, 1);
    expect(c.addStroke(line(0, 0, 10, 10)), isFalse);
    expect(c.lesson.steps[1].strokes, isEmpty);
  });

  test('typing coalesces into one undo step', () {
    final c = StudioController();
    for (final text in ['D', 'Dr', 'Draw']) {
      c.setInstruction(0, 'en', text);
    }
    c.setInstruction(0, 'tr', 'Çiz');
    expect(c.step.instruction, {'en': 'Draw', 'tr': 'Çiz'});
    c.undo(); // tr
    c.undo(); // all of en
    expect(c.step.instruction, isEmpty);
    expect(c.canUndo, isFalse);
  });

  test('moving steps keeps the selection on the same step', () {
    final c = StudioController()
      ..addStep()
      ..addStep(); // s1 s2 s3, selected s3
    c.selectStep(1);
    c.moveStep(0, 2); // s2 s3 s1
    expect(c.doc.steps.map((s) => s.id), ['s2', 's3', 's1']);
    expect(c.step.id, 's2');
    c.moveStep(0, 1); // s3 s2 s1
    expect(c.step.id, 's2');
    c.removeStep(0);
    expect(c.step.id, 's2');
  });

  test('new step ids stay unique after deletions', () {
    final c = StudioController()
      ..addStep()
      ..addStep();
    c.removeStep(1);
    c.addStep();
    expect(c.doc.steps.map((s) => s.id).toSet(), hasLength(3));
  });

  test('regrouping strokes across steps skips non-draw steps', () {
    final c = StudioController();
    c.addStroke(line(0, 0, 100, 0));
    c.addStroke(line(0, 50, 100, 50));
    c.addStep(StepMode.eraseGuides);
    c.addStep();
    c.selectStep(0);
    c.moveStrokeToStep(0, 1, 1);
    expect(c.doc.steps[0].strokes, hasLength(1));
    expect(c.doc.steps[1].strokes, isEmpty);
    expect(c.doc.steps[2].strokes.single.points.first.y, 50);
    c.moveStrokeToStep(2, 0, -1);
    expect(c.doc.steps[0].strokes, hasLength(2));
    // No earlier step: nothing happens.
    c.moveStrokeToStep(0, 0, -1);
    expect(c.doc.steps[0].strokes, hasLength(2));
  });

  test('split, reorder and toggle strokes', () {
    final c = StudioController();
    for (final y in [10.0, 20.0, 30.0]) {
      c.addStroke(line(0, y, 100, y));
    }
    c.shiftStroke(0, 2, -2);
    expect(c.step.strokes.map((s) => s.points.first.y), [30, 10, 20]);
    c.toggleStrokeKind(0, 0);
    expect(c.step.strokes.first.isGuide, isTrue);
    c.splitStep(0, 1);
    expect(c.doc.steps, hasLength(2));
    expect(c.doc.steps[0].strokes, hasLength(1));
    expect(c.doc.steps[1].strokes.map((s) => s.points.first.y), [10, 20]);
    c.removeStroke(1, 0);
    expect(c.doc.steps[1].strokes, hasLength(1));
  });

  test('regions get a default pivot and unique ids', () {
    final c = StudioController();
    const poly = [
      LessonPoint(700, 400),
      LessonPoint(900, 400),
      LessonPoint(900, 600),
      LessonPoint(700, 600),
    ];
    c.addRegion(poly);
    c.addRegion(poly);
    c.addRegion(poly.sublist(0, 2)); // too few points: ignored
    expect(c.doc.regions.map((r) => r.id), ['region1', 'region2']);
    expect(c.doc.regions.first.pivot, const LessonPoint(700, 500));
    expect(c.selectedRegion, 1);
    c.updateRegion(0, motion: RegionMotion.swing, id: 'tail');
    c.removeRegion(1);
    expect(c.doc.regions.single.id, 'tail');
    expect(c.doc.regions.single.motion, RegionMotion.swing);
    expect(c.selectedRegion, isNull);
  });

  test('validation gates export and reports missing translations', () {
    final c = StudioController();
    expect(c.canExport, isFalse, reason: 'empty lesson');
    c.addStroke([
      for (final p in line(200, 200, 800, 200)) p,
      for (final p in line(800, 200, 500, 800)) p,
      for (final p in line(500, 800, 200, 200)) p,
    ]);
    c.setInstruction(0, 'tr', 'Bir üçgen çiz.');
    c.edit(c.doc.copyWith(title: {'tr': 'Üçgen'}, skills: ['triangle']));
    expect(c.validation.errors, isEmpty, reason: '${c.issues}');
    expect(c.canExport, isTrue);
    expect(
      c.issues.where((i) => i.message.contains('missing translations')),
      hasLength(2),
    );
    expect(c.lesson.template.silhouette, hasLength(1));

    c.edit(c.doc.copyWith(name: 'Bad Name'));
    expect(c.canExport, isFalse);
  });

  test('narration is stored under audio/<locale>/<step>.<ext>', () {
    final c = StudioController();
    c.setAudio(0, 'tr', 'Kayit 3.M4A', Uint8List.fromList([1, 2, 3]));
    expect(c.step.audio, {'tr': 'audio/tr/s1.m4a'});
    expect(c.audioFiles['audio/tr/s1.m4a'], [1, 2, 3]);
    c.clearAudio(0, 'tr');
    expect(c.step.audio, isEmpty);
  });

  test('load replaces the document and clears history', () {
    final c = StudioController();
    c.addStroke(line(0, 0, 10, 10));
    c.load(const StudioDoc(name: 'other_01'));
    expect(c.doc.name, 'other_01');
    expect(c.canUndo, isFalse);
    expect(c.selectedStep, 0);
  });
}
