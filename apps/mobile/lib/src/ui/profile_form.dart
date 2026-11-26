import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import 'theme.dart';
import 'widgets.dart';

@immutable
class ProfileDraft {
  const ProfileDraft({
    this.name = '',
    this.avatarId = 'fox',
    this.ageBand = '7-8',
    this.leftHanded = false,
  });

  ProfileDraft.of(ChildProfile p)
    : name = p.name,
      avatarId = p.avatarId,
      ageBand = p.ageBand,
      leftHanded = p.leftHanded;

  final String name;
  final String avatarId;
  final String ageBand;
  final bool leftHanded;

  bool get isValid => name.trim().isNotEmpty;

  ProfileDraft copyWith({
    String? name,
    String? avatarId,
    String? ageBand,
    bool? leftHanded,
  }) => ProfileDraft(
    name: name ?? this.name,
    avatarId: avatarId ?? this.avatarId,
    ageBand: ageBand ?? this.ageBand,
    leftHanded: leftHanded ?? this.leftHanded,
  );
}

/// Name, avatar, age band and handedness. Used in onboarding and when a
/// parent adds or edits a profile.
class ProfileForm extends StatefulWidget {
  const ProfileForm({required this.draft, required this.onChanged, super.key});

  final ProfileDraft draft;
  final ValueChanged<ProfileDraft> onChanged;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.draft.name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = widget.draft;
    final labelStyle = Theme.of(context).textTheme.titleMedium;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('profile-name'),
          controller: _name,
          maxLength: 16,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(fontSize: 22),
          onChanged: (v) => widget.onChanged(draft.copyWith(name: v)),
          decoration: InputDecoration(
            labelText: l10n.profileName,
            counterText: '',
            filled: true,
            fillColor: Colors.white,
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(l10n.profileAvatar, style: labelStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            for (final id in kAvatars.keys)
              GestureDetector(
                key: Key('avatar-$id'),
                onTap: () => widget.onChanged(draft.copyWith(avatarId: id)),
                child: AvatarBadge(
                  avatarId: id,
                  size: 64,
                  selected: id == draft.avatarId,
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(l10n.profileAge, style: labelStyle),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: [
            for (final band in kAgeBands)
              ButtonSegment(
                value: band,
                label: Text(band.replaceFirst('-', '–')),
              ),
          ],
          selected: {draft.ageBand},
          onSelectionChanged: (s) =>
              widget.onChanged(draft.copyWith(ageBand: s.first)),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          key: const Key('profile-left-handed'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.profileLeftHanded),
          subtitle: Text(l10n.profileLeftHandedHint),
          value: draft.leftHanded,
          onChanged: (v) => widget.onChanged(draft.copyWith(leftHanded: v)),
        ),
      ],
    );
  }
}
