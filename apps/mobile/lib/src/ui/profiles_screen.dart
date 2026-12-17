import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../state/app_state.dart';
import 'parent_gate.dart';
import 'profile_form.dart';
import 'theme.dart';
import 'widgets.dart';

/// "Who is drawing today?" Adding and editing profiles is for parents, so
/// both sit behind the gate.
class ProfilesScreen extends ConsumerWidget {
  const ProfilesScreen({super.key});

  Future<void> _edit(BuildContext context, WidgetRef ref, int? id) async {
    final passed = await showParentGate(context, ref.read(randomProvider));
    if (!passed || !context.mounted) return;
    context.go(id == null ? '/profiles/edit' : '/profiles/edit?id=$id');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final app = ref.watch(appProvider);
    return Scaffold(
      body: CenteredScroll(
        children: [
          ScreenTitle(l10n.profilePickTitle),
          const SizedBox(height: 28),
          Wrap(
            spacing: 20,
            runSpacing: 20,
            alignment: WrapAlignment.center,
            children: [
              for (final p in app.profiles)
                _ProfileTile(
                  profile: p,
                  onTap: () async {
                    await ref.read(appProvider.notifier).selectProfile(p.id);
                    if (context.mounted) context.go('/');
                  },
                  onEdit: () => _edit(context, ref, p.id),
                ),
              if (app.profiles.length < kMaxProfiles)
                _AddTile(
                  label: l10n.profileAdd,
                  onTap: () => _edit(context, ref, null),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  const _ProfileTile({
    required this.profile,
    required this.onTap,
    required this.onEdit,
  });

  final ChildProfile profile;
  final VoidCallback onTap;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 128,
    child: Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            GestureDetector(
              key: Key('profile-${profile.id}'),
              onTap: onTap,
              child: AvatarBadge(avatarId: profile.avatarId, size: 112),
            ),
            Positioned(
              right: -8,
              bottom: -8,
              child: IconButton.filledTonal(
                key: Key('profile-edit-${profile.id}'),
                tooltip: context.l10n.profileEdit,
                onPressed: onEdit,
                icon: const Icon(Icons.edit_rounded, size: 20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          profile.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    ),
  );
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 128,
    child: Column(
      children: [
        GestureDetector(
          key: const Key('profile-add'),
          onTap: onTap,
          child: Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: HayaloColors.sand, width: 6),
            ),
            child: const Icon(
              Icons.add_rounded,
              size: 56,
              color: HayaloColors.deepSea,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(label, style: Theme.of(context).textTheme.titleLarge),
      ],
    ),
  );
}

/// Parent-only form to add ([profileId] null) or edit a profile.
class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({this.profileId, this.backTo, super.key});

  final int? profileId;

  /// Where saving or going back leads (the parent settings, when opened
  /// from there).
  final String? backTo;

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  late ProfileDraft _draft = _initial();

  ProfileDraft _initial() {
    for (final p in ref.read(appProvider).profiles) {
      if (p.id == widget.profileId) return ProfileDraft.of(p);
    }
    return const ProfileDraft();
  }

  Future<void> _save() async {
    final app = ref.read(appProvider.notifier);
    final id = await app.saveProfile(
      id: widget.profileId,
      name: _draft.name,
      avatarId: _draft.avatarId,
      ageBand: _draft.ageBand,
      leftHanded: _draft.leftHanded,
    );
    // Editing from the parent settings must not change who is drawing.
    if (id != null && widget.backTo == null) await app.selectProfile(id);
    if (!mounted) return;
    context.go(widget.backTo ?? (id == null ? '/profiles' : '/'));
  }

  /// Parents only reach this screen through the gate; deleting asks once
  /// more, since it cannot be undone.
  Future<void> _delete() async {
    final id = widget.profileId;
    if (id == null) return;
    final l10n = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.profileDeleteTitle),
        content: Text(l10n.profileDeleteBody(_draft.name.trim())),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('profile-delete-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.profileDeleteConfirm),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    await ref.read(appProvider.notifier).deleteProfile(id);
    if (mounted) context.go(widget.backTo ?? '/profiles');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.back,
          onPressed: () => context.go(widget.backTo ?? '/profiles'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(
          widget.profileId == null ? l10n.profileNew : l10n.profileEdit,
        ),
      ),
      body: CenteredScroll(
        children: [
          ProfileForm(
            draft: _draft,
            onChanged: (d) => setState(() => _draft = d),
          ),
          const SizedBox(height: 20),
          FilledButton(
            key: const Key('profile-save'),
            onPressed: _draft.isValid ? _save : null,
            child: Text(l10n.save),
          ),
          if (widget.profileId != null) ...[
            const SizedBox(height: 28),
            TextButton.icon(
              key: const Key('profile-delete'),
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(l10n.profileDelete),
            ),
          ],
        ],
      ),
    );
  }
}
