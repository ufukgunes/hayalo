import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../controller/studio_controller.dart';
import '../io/export.dart';
import '../io/platform_io.dart';
import '../io/svg_import.dart';
import '../model/studio_doc.dart';
import 'anim_view.dart';
import 'draw_view.dart';
import 'meta_panel.dart';
import 'preview_view.dart';
import 'steps_panel.dart';

/// Kalemo lesson authoring tool. Developer-only, so UI strings are plain
/// English rather than ARB-localized like the mobile app.
class StudioApp extends StatelessWidget {
  const StudioApp({this.controller, this.io, super.key});

  final StudioController? controller;
  final StudioIo? io;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Kalemo Studio',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F6FEB)),
      visualDensity: VisualDensity.compact,
    ),
    home: StudioHome(controller: controller, io: io),
  );
}

class StudioHome extends StatefulWidget {
  const StudioHome({this.controller, this.io, super.key});

  final StudioController? controller;
  final StudioIo? io;

  @override
  State<StudioHome> createState() => _StudioHomeState();
}

class _StudioHomeState extends State<StudioHome> {
  late final StudioController c = widget.controller ?? StudioController();
  late final StudioIo io = widget.io ?? createStudioIo();

  @override
  void dispose() {
    if (widget.controller == null) c.dispose();
    super.dispose();
  }

  void _say(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _open() async {
    final files = await io.pickFiles(
      extensions: const ['json'],
      multiple: true,
    );
    if (files.isEmpty || !mounted) return;
    final result = openLessonFiles(files);
    if (result.doc != null) c.load(result.doc!);
    if (result.messages.isNotEmpty) _say(result.messages.join(' '));
  }

  Future<void> _importSvg() async {
    final files = await io.pickFiles(extensions: const ['svg']);
    if (files.isEmpty || !mounted) return;
    final result = importSvg(utf8.decode(files.first.bytes));
    if (result.steps.isEmpty) {
      _say(result.warnings.join(' '));
      return;
    }
    // Keep the lesson's metadata and animation; replace only the drawing.
    c.edit(c.doc.copyWith(steps: result.steps));
    _say(
      [
        'Imported ${result.steps.length} steps from ${files.first.name}.',
        ...result.warnings,
      ].join(' '),
    );
  }

  Future<void> _export() async {
    try {
      final bundle = await buildExportBundle(c);
      final where = await io.export(bundle);
      if (mounted) _say(where);
    } on Object catch (e) {
      if (mounted) _say('Export failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) => CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyZ, control: true): c.undo,
        const SingleActivator(LogicalKeyboardKey.keyY, control: true): c.redo,
        const SingleActivator(
          LogicalKeyboardKey.keyZ,
          control: true,
          shift: true,
        ): c.redo,
      },
      child: Focus(
        autofocus: true,
        child: DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              titleSpacing: 16,
              title: Text('Kalemo Studio · ${c.doc.id}'),
              actions: [
                TextButton.icon(
                  key: const Key('new'),
                  onPressed: () => c.load(const StudioDoc()),
                  icon: const Icon(Icons.note_add_outlined, size: 18),
                  label: const Text('New'),
                ),
                TextButton.icon(
                  onPressed: _open,
                  icon: const Icon(Icons.folder_open, size: 18),
                  label: const Text('Open'),
                ),
                TextButton.icon(
                  onPressed: _importSvg,
                  icon: const Icon(Icons.upload_file, size: 18),
                  label: const Text('Import SVG'),
                ),
                const SizedBox(width: 8),
                IconButton(
                  key: const Key('undo'),
                  tooltip: 'Undo (Ctrl+Z)',
                  onPressed: c.canUndo ? c.undo : null,
                  icon: const Icon(Icons.undo),
                ),
                IconButton(
                  key: const Key('redo'),
                  tooltip: 'Redo (Ctrl+Y)',
                  onPressed: c.canRedo ? c.redo : null,
                  icon: const Icon(Icons.redo),
                ),
                const SizedBox(width: 8),
                Tooltip(
                  message: c.canExport
                      ? 'Write lesson.json, anim.json and thumb.png'
                      : 'Fix the validation errors first',
                  child: FilledButton.icon(
                    key: const Key('export'),
                    onPressed: c.canExport ? _export : null,
                    icon: const Icon(Icons.save_alt, size: 18),
                    label: const Text('Export'),
                  ),
                ),
                const SizedBox(width: 12),
              ],
            ),
            body: Row(
              children: [
                SizedBox(
                  width: 340,
                  child: StepsPanel(controller: c, io: io),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Column(
                    children: [
                      const TabBar(
                        tabs: [
                          Tab(text: 'Draw'),
                          Tab(text: 'Preview'),
                          Tab(text: 'Animation'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          // Dragging on the sheet must draw, not switch tabs.
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            DrawView(controller: c),
                            PreviewView(controller: c),
                            AnimView(controller: c),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),
                SizedBox(width: 340, child: MetaPanel(controller: c)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
