import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:lesson_core/lesson_render.dart';

import '../model/studio_doc.dart';

/// Editing state of the studio: the document, undo history, the current
/// selection and pen settings. Everything derived from the document (the
/// exportable lesson, its validation, render geometry) is cached per edit.
class StudioController extends ChangeNotifier {
  StudioController([StudioDoc? doc]) : _doc = doc ?? const StudioDoc();

  static const int _historyLimit = 200;

  StudioDoc _doc;
  final List<StudioDoc> _undo = [];
  final List<StudioDoc> _redo = [];
  String? _coalesceKey;

  int _selectedStep = 0;
  int? _selectedRegion;

  /// Pen settings (not part of the document).
  double penWidth = 8;
  StrokeKind penKind = StrokeKind.line;
  bool usePressure = true;

  /// Audio picked in this session: path relative to the lesson folder → bytes.
  final Map<String, Uint8List> audioFiles = {};

  Lesson? _lesson;
  ParseResult<Lesson>? _validation;
  ParseResult<AnimSpec>? _animValidation;
  LessonGeometry? _geometry;

  StudioDoc get doc => _doc;
  int get selectedStep => _selectedStep;
  int? get selectedRegion => _selectedRegion;
  bool get canUndo => _undo.isNotEmpty;
  bool get canRedo => _redo.isNotEmpty;
  StudioStep get step => _doc.steps[_selectedStep];

  Lesson get lesson => _lesson ??= _doc.toLesson();
  LessonGeometry get geometry => _geometry ??= LessonGeometry(lesson);

  /// Validation of exactly what would be exported.
  ParseResult<Lesson> get validation =>
      _validation ??= parseLesson(lesson.toJson());
  ParseResult<AnimSpec> get animValidation =>
      _animValidation ??= parseAnimSpec(_doc.toAnimSpec().toJson());

  List<ValidationIssue> get issues => [
    ...validation.issues,
    for (final i in animValidation.issues)
      ValidationIssue(i.severity, 'anim.${i.path}', i.message),
  ];

  bool get canExport =>
      validation.errors.isEmpty && animValidation.errors.isEmpty;

  // ------------------------------------------------------------ history ---

  /// Applies an edit. Consecutive edits with the same [coalesce] key (e.g.
  /// typing in one text field) collapse into a single undo step.
  void edit(StudioDoc next, {String? coalesce}) {
    if (coalesce == null || coalesce != _coalesceKey) {
      _undo.add(_doc);
      if (_undo.length > _historyLimit) _undo.removeAt(0);
    }
    _coalesceKey = coalesce;
    _redo.clear();
    _set(next);
  }

  void undo() {
    if (_undo.isEmpty) return;
    _redo.add(_doc);
    _coalesceKey = null;
    _set(_undo.removeLast());
  }

  void redo() {
    if (_redo.isEmpty) return;
    _undo.add(_doc);
    _coalesceKey = null;
    _set(_redo.removeLast());
  }

  /// Replaces the document (New / Open / Import) and clears history.
  void load(StudioDoc doc) {
    _undo.clear();
    _redo.clear();
    _coalesceKey = null;
    _selectedStep = 0;
    _selectedRegion = null;
    audioFiles.clear();
    _set(doc);
  }

  void _set(StudioDoc next) {
    _doc = next;
    _lesson = null;
    _validation = null;
    _animValidation = null;
    _geometry = null;
    _selectedStep = _selectedStep.clamp(0, math.max(0, next.steps.length - 1));
    if (_selectedRegion != null && _selectedRegion! >= next.regions.length) {
      _selectedRegion = null;
    }
    notifyListeners();
  }

  // ---------------------------------------------------------- selection ---

  void selectStep(int index) {
    if (index == _selectedStep || index < 0 || index >= _doc.steps.length) {
      return;
    }
    _selectedStep = index;
    _coalesceKey = null;
    notifyListeners();
  }

  void selectRegion(int? index) {
    _selectedRegion = index;
    notifyListeners();
  }

  void setPen({double? width, StrokeKind? kind, bool? pressure}) {
    penWidth = width ?? penWidth;
    penKind = kind ?? penKind;
    usePressure = pressure ?? usePressure;
    notifyListeners();
  }

  // -------------------------------------------------------------- steps ---

  String _nextStepId() {
    var max = 0;
    for (final s in _doc.steps) {
      final n = int.tryParse(s.id.replaceFirst('s', ''));
      if (n != null && n > max) max = n;
    }
    return 's${max + 1}';
  }

  void addStep([StepMode mode = StepMode.draw]) {
    final steps = [..._doc.steps];
    final at = steps.isEmpty ? 0 : _selectedStep + 1;
    steps.insert(at, StudioStep(id: _nextStepId(), mode: mode));
    _selectedStep = at;
    edit(_doc.copyWith(steps: steps));
  }

  void removeStep(int index) {
    if (_doc.steps.length <= 1) return;
    final steps = [..._doc.steps]..removeAt(index);
    if (_selectedStep >= index && _selectedStep > 0) _selectedStep--;
    edit(_doc.copyWith(steps: steps));
  }

  /// Moves a step so that it ends up at [newIndex].
  void moveStep(int oldIndex, int newIndex) {
    if (oldIndex == newIndex) return;
    final steps = [..._doc.steps];
    final target = newIndex.clamp(0, steps.length - 1);
    steps.insert(target, steps.removeAt(oldIndex));
    if (_selectedStep == oldIndex) {
      _selectedStep = target;
    } else if (oldIndex < _selectedStep && target >= _selectedStep) {
      _selectedStep--;
    } else if (oldIndex > _selectedStep && target <= _selectedStep) {
      _selectedStep++;
    }
    edit(_doc.copyWith(steps: steps));
  }

  void updateStep(
    int index,
    StudioStep Function(StudioStep) change, {
    String? coalesce,
  }) {
    final steps = [..._doc.steps];
    steps[index] = change(steps[index]);
    edit(_doc.copyWith(steps: steps), coalesce: coalesce);
  }

  void setInstruction(int index, String locale, String text) => updateStep(
    index,
    (s) => s.copyWith(instruction: {...s.instruction, locale: text}),
    coalesce: 'instruction/${_doc.steps[index].id}/$locale',
  );

  /// Attaches narration picked from disk; exported as `audio/<locale>/<id>.<ext>`.
  void setAudio(int index, String locale, String fileName, Uint8List bytes) {
    final dot = fileName.lastIndexOf('.');
    final ext = dot < 0 ? 'm4a' : fileName.substring(dot + 1).toLowerCase();
    final path = 'audio/$locale/${_doc.steps[index].id}.$ext';
    audioFiles[path] = bytes;
    updateStep(index, (s) => s.copyWith(audio: {...s.audio, locale: path}));
  }

  void clearAudio(int index, String locale) =>
      updateStep(index, (s) => s.copyWith(audio: {...s.audio}..remove(locale)));

  // ------------------------------------------------------------ strokes ---

  /// Adds a freehand stroke to the selected step. [points] are raw pointer
  /// samples in canvas units; [pressure] (0–1) scales the width when enabled.
  /// Returns false when the selected step cannot hold strokes.
  bool addStroke(List<LessonPoint> points, {double? pressure}) {
    if (points.isEmpty || step.mode != StepMode.draw) return false;
    final simplified = quantizeStroke(simplifyStroke(points));
    if (simplified.isEmpty) return false;
    var width = penWidth;
    if (usePressure && pressure != null && pressure > 0 && pressure < 1) {
      width = (penWidth * (0.5 + pressure)).clamp(1, 60).roundToDouble();
    }
    updateStep(
      _selectedStep,
      (s) => s.copyWith(
        strokes: [
          ...s.strokes,
          Stroke(points: simplified, width: width, kind: penKind),
        ],
      ),
    );
    return true;
  }

  void removeStroke(int stepIndex, int strokeIndex) => updateStep(
    stepIndex,
    (s) => s.copyWith(strokes: [...s.strokes]..removeAt(strokeIndex)),
  );

  void toggleStrokeKind(int stepIndex, int strokeIndex) =>
      updateStep(stepIndex, (s) {
        final strokes = [...s.strokes];
        final old = strokes[strokeIndex];
        strokes[strokeIndex] = Stroke(
          points: old.points,
          width: old.width,
          tool: old.tool,
          kind: old.isGuide ? StrokeKind.line : StrokeKind.guide,
        );
        return s.copyWith(strokes: strokes);
      });

  /// Changes the drawing order of a stroke inside its step.
  void shiftStroke(int stepIndex, int strokeIndex, int delta) {
    final target = strokeIndex + delta;
    if (target < 0 || target >= _doc.steps[stepIndex].strokes.length) return;
    updateStep(stepIndex, (s) {
      final strokes = [...s.strokes];
      strokes.insert(target, strokes.removeAt(strokeIndex));
      return s.copyWith(strokes: strokes);
    });
  }

  /// Regroups: moves a stroke to the nearest draw step in direction [delta]
  /// (-1 = earlier, +1 = later).
  void moveStrokeToStep(int stepIndex, int strokeIndex, int delta) {
    var target = stepIndex + delta;
    while (target >= 0 &&
        target < _doc.steps.length &&
        _doc.steps[target].mode != StepMode.draw) {
      target += delta;
    }
    if (target < 0 || target >= _doc.steps.length) return;
    final steps = [..._doc.steps];
    final from = [...steps[stepIndex].strokes];
    final stroke = from.removeAt(strokeIndex);
    final to = delta < 0
        ? [...steps[target].strokes, stroke]
        : [stroke, ...steps[target].strokes];
    steps[stepIndex] = steps[stepIndex].copyWith(strokes: from);
    steps[target] = steps[target].copyWith(strokes: to);
    edit(_doc.copyWith(steps: steps));
  }

  /// Splits the selected step: strokes from [strokeIndex] on move to a new
  /// step right after it.
  void splitStep(int stepIndex, int strokeIndex) {
    final s = _doc.steps[stepIndex];
    if (strokeIndex <= 0 || strokeIndex >= s.strokes.length) return;
    final steps = [..._doc.steps];
    steps[stepIndex] = s.copyWith(strokes: s.strokes.sublist(0, strokeIndex));
    steps.insert(
      stepIndex + 1,
      StudioStep(
        id: _nextStepId(),
        strokes: s.strokes.sublist(strokeIndex),
        durationMs: s.durationMs,
      ),
    );
    edit(_doc.copyWith(steps: steps));
  }

  // ------------------------------------------------------------ regions ---

  void addRegion(List<LessonPoint> polygon) {
    if (polygon.length < 3) return;
    var n = _doc.regions.length + 1;
    while (_doc.regions.any((r) => r.id == 'region$n')) {
      n++;
    }
    final box = BBox.around(polygon)!;
    final region = AnimRegion(
      id: 'region$n',
      polygon: quantizeStroke(polygon),
      motion: RegionMotion.flap,
      // Default pivot: middle of the left edge (where a tail joins a body).
      pivot: LessonPoint(
        box.left.roundToDouble(),
        ((box.top + box.bottom) / 2).roundToDouble(),
      ),
    );
    _selectedRegion = _doc.regions.length;
    edit(_doc.copyWith(regions: [..._doc.regions, region]));
  }

  void updateRegion(
    int index, {
    String? id,
    RegionMotion? motion,
    LessonPoint? pivot,
    String? coalesce,
  }) {
    final regions = [..._doc.regions];
    final old = regions[index];
    regions[index] = AnimRegion(
      id: id ?? old.id,
      polygon: old.polygon,
      motion: motion ?? old.motion,
      pivot: pivot ?? old.pivot,
    );
    edit(_doc.copyWith(regions: regions), coalesce: coalesce);
  }

  void removeRegion(int index) {
    _selectedRegion = null;
    edit(_doc.copyWith(regions: [..._doc.regions]..removeAt(index)));
  }
}
