import 'package:lesson_core/lesson_core.dart';
import 'package:material_ui/material_ui.dart';

import '../controller/studio_controller.dart';
import '../io/platform_io.dart';
import '../io/svg_import.dart';
import '../model/studio_doc.dart';
import 'widgets.dart';

/// Left panel: ordered steps with drag-to-reorder; the selected step shows
/// its mode, duration, instructions per language and narration files.
class StepsPanel extends StatelessWidget {
  const StepsPanel({required this.controller, required this.io, super.key});

  final StudioController controller;
  final StudioIo io;

  @override
  Widget build(BuildContext context) {
    final steps = controller.doc.steps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionLabel('Steps (${steps.length})'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              FilledButton.tonalIcon(
                key: const Key('add-step'),
                onPressed: controller.addStep,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Draw'),
              ),
              OutlinedButton(
                key: const Key('add-erase-step'),
                onPressed: () => controller.addStep(StepMode.eraseGuides),
                child: const Text('Erase guides'),
              ),
              OutlinedButton(
                key: const Key('add-freeform-step'),
                onPressed: () => controller.addStep(StepMode.freeform),
                child: const Text('Freeform'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ReorderableListView.builder(
            buildDefaultDragHandles: false,
            itemCount: steps.length,
            onReorderItem: controller.moveStep,
            itemBuilder: (context, i) => _StepTile(
              key: ValueKey(steps[i].id),
              controller: controller,
              io: io,
              index: i,
            ),
          ),
        ),
      ],
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.controller,
    required this.io,
    required this.index,
    super.key,
  });

  final StudioController controller;
  final StudioIo io;
  final int index;

  @override
  Widget build(BuildContext context) {
    final step = controller.doc.steps[index];
    final selected = controller.selectedStep == index;
    final scheme = Theme.of(context).colorScheme;
    final missing = step.toLessonStep().instruction.missing(kLaunchLocales);
    final modeLabel = switch (step.mode) {
      StepMode.draw =>
        '${step.strokes.length} stroke${step.strokes.length == 1 ? '' : 's'}',
      StepMode.eraseGuides => 'erase guides',
      StepMode.freeform => 'freeform',
    };

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      elevation: 0,
      color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            key: Key('step-$index'),
            borderRadius: BorderRadius.circular(10),
            onTap: () => controller.selectStep(index),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
              child: Row(
                children: [
                  ReorderableDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.drag_indicator, size: 20),
                    ),
                  ),
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _summary(step),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          '$modeLabel · ${(step.durationMs / 1000).toStringAsFixed(1)} s',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (missing.isNotEmpty)
                    Tooltip(
                      message: 'Missing translations: ${missing.join(', ')}',
                      child: Icon(
                        Icons.translate,
                        size: 18,
                        color: scheme.error,
                      ),
                    ),
                  IconButton(
                    tooltip: 'Delete step',
                    visualDensity: VisualDensity.compact,
                    onPressed: controller.doc.steps.length > 1
                        ? () => controller.removeStep(index)
                        : null,
                    icon: const Icon(Icons.delete_outline, size: 20),
                  ),
                ],
              ),
            ),
          ),
          if (selected)
            _StepEditor(controller: controller, io: io, index: index),
        ],
      ),
    );
  }

  String _summary(StudioStep step) {
    for (final locale in kLaunchLocales) {
      final text = step.instruction[locale]?.trim() ?? '';
      if (text.isNotEmpty) return text;
    }
    return '(no instruction)';
  }
}

class _StepEditor extends StatelessWidget {
  const _StepEditor({
    required this.controller,
    required this.io,
    required this.index,
  });

  final StudioController controller;
  final StudioIo io;
  final int index;

  @override
  Widget build(BuildContext context) {
    final step = controller.doc.steps[index];
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              DropdownButton<StepMode>(
                value: step.mode,
                isDense: true,
                onChanged: (mode) =>
                    controller.updateStep(index, (s) => s.copyWith(mode: mode)),
                items: [
                  for (final m in StepMode.values)
                    DropdownMenuItem(value: m, child: Text(m.name)),
                ],
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 92,
                child: BoundTextField(
                  key: Key('duration-$index'),
                  label: 'ms',
                  numeric: true,
                  value: '${step.durationMs}',
                  onChanged: (v) {
                    final ms = int.tryParse(v);
                    if (ms == null || ms <= 0) return;
                    controller.updateStep(
                      index,
                      (s) => s.copyWith(durationMs: ms),
                      coalesce: 'duration/${step.id}',
                    );
                  },
                ),
              ),
              if (step.mode == StepMode.draw)
                TextButton(
                  onPressed: step.strokes.isEmpty
                      ? null
                      : () => controller.updateStep(
                          index,
                          (s) => s.copyWith(
                            durationMs: suggestDurationMs(s.strokes),
                          ),
                        ),
                  child: const Text('Auto'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (final locale in kLaunchLocales) ...[
            BoundTextField(
              key: Key('instruction-$index-$locale'),
              label: 'Instruction ($locale)',
              maxLines: 3,
              value: step.instruction[locale] ?? '',
              onChanged: (v) => controller.setInstruction(index, locale, v),
            ),
            const SizedBox(height: 4),
            _AudioRow(
              controller: controller,
              io: io,
              index: index,
              locale: locale,
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}

class _AudioRow extends StatelessWidget {
  const _AudioRow({
    required this.controller,
    required this.io,
    required this.index,
    required this.locale,
  });

  final StudioController controller;
  final StudioIo io;
  final int index;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final path = controller.doc.steps[index].audio[locale];
    return Row(
      children: [
        const Icon(Icons.volume_up_outlined, size: 16),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            path ?? 'No narration ($locale)',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        if (path != null)
          IconButton(
            tooltip: 'Remove narration',
            visualDensity: VisualDensity.compact,
            onPressed: () => controller.clearAudio(index, locale),
            icon: const Icon(Icons.close, size: 16),
          ),
        TextButton(
          onPressed: () async {
            final files = await io.pickFiles(
              extensions: const ['m4a', 'mp3', 'aac', 'wav'],
            );
            if (files.isEmpty) return;
            controller.setAudio(
              index,
              locale,
              files.first.name,
              files.first.bytes,
            );
          },
          child: Text(path == null ? 'Pick…' : 'Replace…'),
        ),
      ],
    );
  }
}
