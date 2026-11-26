import 'package:lesson_core/lesson_core.dart';
import 'package:material_ui/material_ui.dart';

import '../controller/studio_controller.dart';
import 'widgets.dart';

/// Right panel: lesson metadata, the auto-generated template summary and the
/// validation issues of what would be exported.
class MetaPanel extends StatelessWidget {
  const MetaPanel({required this.controller, super.key});

  final StudioController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final doc = c.doc;
    final template = c.lesson.template;
    final issues = c.issues;
    final errors = issues.where((i) => i.isError).length;
    final scheme = Theme.of(context).colorScheme;

    Widget gap() => const SizedBox(height: 8);
    Widget pad(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: child,
    );

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const SectionLabel('Lesson'),
        pad(
          Row(
            children: [
              Expanded(
                child: BoundTextField(
                  key: const Key('meta-path'),
                  label: 'path',
                  value: doc.path,
                  onChanged: (v) =>
                      c.edit(doc.copyWith(path: v.trim()), coalesce: 'path'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BoundTextField(
                  key: const Key('meta-name'),
                  label: 'name',
                  value: doc.name,
                  onChanged: (v) =>
                      c.edit(doc.copyWith(name: v.trim()), coalesce: 'name'),
                ),
              ),
            ],
          ),
        ),
        pad(
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'content/lessons/${doc.path}/${doc.name}/',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
        gap(),
        for (final locale in kLaunchLocales) ...[
          pad(
            BoundTextField(
              key: Key('meta-title-$locale'),
              label: 'Title ($locale)',
              value: doc.title[locale] ?? '',
              onChanged: (v) => c.edit(
                doc.copyWith(title: {...doc.title, locale: v}),
                coalesce: 'title/$locale',
              ),
            ),
          ),
          gap(),
        ],
        pad(
          Row(
            children: [
              Expanded(
                child: BoundTextField(
                  label: 'order',
                  numeric: true,
                  value: '${doc.order}',
                  onChanged: (v) {
                    final n = int.tryParse(v);
                    if (n != null) {
                      c.edit(doc.copyWith(order: n), coalesce: 'order');
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BoundTextField(
                  label: 'level 1–5',
                  numeric: true,
                  value: '${doc.difficulty}',
                  onChanged: (v) {
                    final n = int.tryParse(v);
                    if (n != null) {
                      c.edit(
                        doc.copyWith(difficulty: n),
                        coalesce: 'difficulty',
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: BoundTextField(
                  label: 'min age',
                  numeric: true,
                  value: '${doc.ageMin}',
                  onChanged: (v) {
                    final n = int.tryParse(v);
                    if (n != null) {
                      c.edit(doc.copyWith(ageMin: n), coalesce: 'ageMin');
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        gap(),
        pad(
          BoundTextField(
            key: const Key('meta-skills'),
            label: 'skills (comma separated)',
            value: doc.skills.join(', '),
            onChanged: (v) => c.edit(
              doc.copyWith(
                skills: [
                  for (final s in v.split(','))
                    if (s.trim().isNotEmpty) s.trim(),
                ],
              ),
              coalesce: 'skills',
            ),
          ),
        ),
        gap(),
        pad(
          BoundTextField(
            label: 'season (optional)',
            value: doc.season ?? '',
            onChanged: (v) => c.edit(
              doc.copyWith(season: () => v.trim().isEmpty ? null : v.trim()),
              coalesce: 'season',
            ),
          ),
        ),
        SwitchListTile(
          dense: true,
          title: const Text('Free lesson (first of its path)'),
          value: doc.free,
          onChanged: (v) => c.edit(doc.copyWith(free: v)),
        ),
        const SectionLabel('Template (automatic)'),
        pad(
          Text(
            'bbox ${template.bbox.toJson()}\n'
            'silhouette: ${template.silhouette.length} shape(s), '
            '${template.silhouette.fold<int>(0, (n, p) => n + p.length)} points',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        SectionLabel(
          issues.isEmpty
              ? 'Validation'
              : 'Validation · $errors errors, ${issues.length - errors} warnings',
        ),
        if (issues.isEmpty)
          pad(
            Row(
              children: [
                Icon(Icons.check_circle, size: 18, color: scheme.primary),
                const SizedBox(width: 6),
                const Text('Ready to export.'),
              ],
            ),
          ),
        for (final issue in issues)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 2),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  issue.isError ? Icons.error : Icons.warning_amber,
                  size: 16,
                  color: issue.isError ? scheme.error : const Color(0xFFB7791F),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${issue.path.isEmpty ? '' : '${issue.path}: '}'
                    '${issue.message}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
