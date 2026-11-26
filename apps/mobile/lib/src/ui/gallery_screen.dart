import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../state/app_state.dart';
import 'capture_flow.dart';
import 'theme.dart';
import 'widgets.dart';

/// Journal: every photographed drawing of the active profile, newest first.
/// Drawings made outside a lesson can be added too.
class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final artworks = ref.watch(appProvider).artworks;
    final content = ref.watch(contentProvider);
    final store = ref.watch(photoStoreProvider);

    String caption(Artwork a) {
      final lesson = a.lessonId == null ? null : content.lesson(a.lessonId!);
      return lesson?.title.resolve(context.lang) ?? l10n.galleryFreeDrawing;
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.back,
          onPressed: () => context.go('/'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(l10n.galleryTitle),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('gallery-add'),
        onPressed: () => addPhotoFlow(context, ref),
        icon: const Icon(Icons.photo_camera_rounded),
        label: Text(l10n.galleryAdd),
      ),
      body: artworks.isEmpty
          ? CenteredScroll(
              children: [
                const Center(child: KalemoMascot()),
                const SizedBox(height: 16),
                Text(
                  l10n.galleryEmpty,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.78,
              ),
              itemCount: artworks.length,
              itemBuilder: (context, i) {
                final a = artworks[i];
                final file = store.file(a.photoPath);
                return _ArtworkCard(
                  key: Key('artwork-${a.id}'),
                  file: file,
                  caption: caption(a),
                  date: DateFormat.yMMMd(context.lang).format(a.createdAt),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => _PhotoDialog(file: file),
                  ),
                );
              },
            ),
    );
  }
}

class _ArtworkCard extends StatelessWidget {
  const _ArtworkCard({
    required this.file,
    required this.caption,
    required this.date,
    required this.onTap,
    super.key,
  });

  final File file;
  final String caption;
  final String date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 2,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Image.file(
              file,
              fit: BoxFit.cover,
              cacheWidth: 440,
              errorBuilder: (_, _, _) => const ColoredBox(
                color: KalemoColors.sand,
                child: Icon(Icons.image_not_supported_outlined),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(date, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _PhotoDialog extends StatelessWidget {
  const _PhotoDialog({required this.file});

  final File file;

  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.all(16),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      children: [
        InteractiveViewer(child: Image.file(file, fit: BoxFit.contain)),
        Positioned(
          right: 4,
          top: 4,
          child: IconButton.filledTonal(
            tooltip: context.l10n.close,
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ),
      ],
    ),
  );
}
