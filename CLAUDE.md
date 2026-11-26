# CLAUDE.md

Her oturumda önce SPEC.md'yi oku. Fazları sırayla uygula.

## Local tooling
- Flutter is installed via fvm and is not on PATH:
  `C:/Users/ugunes/fvm/versions/3.50.1/bin/flutter` (Dart 3.14).
- Monorepo uses native Dart pub workspaces (root `pubspec.yaml`). Run `flutter pub get` at the repo root.

## lesson_core layout
- `package:lesson_core/lesson_core.dart` — pure Dart (models, JSON parse/validate). Must never import Flutter, so CLI tools (`tools/site_gen`) can use it.
- `package:lesson_core/lesson_render.dart` — Flutter rendering (stroke painter, later mesh deform).

## paper_pipeline (SPEC §5)
- `packages/paper_pipeline`: photo → rectified paper → filled mask → template alignment → tier → BGRA texture, with `opencv_dart` 2.x (runs under `flutter test` on Windows).
- `test/photo_set_test.dart` checks the §5 acceptance numbers against `test_assets/photos/manifest.json`; debug images + `report.json` land in `build/photo_set/`.
- `test/swim_preview_test.dart` renders swim frames to `build/swim/`; `python tools/photo_gen/make_gifs.py` turns them into GIFs.
- Test photos are synthetic (`python tools/photo_gen/gen_photos.py`). Never treat their pass rate as proof for real drawings.
- Mesh + presets live in `lesson_core` (`src/anim`, pure Dart); `DrawingPainter` is in `lesson_render.dart`.

## Commands (from `packages/lesson_core` or `packages/paper_pipeline`)
- `flutter analyze`
- `flutter test`
- `flutter test --update-goldens` after intentional renderer changes.
