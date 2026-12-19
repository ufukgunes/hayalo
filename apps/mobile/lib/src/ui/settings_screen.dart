import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/links.dart';
import '../state/app_state.dart';
import 'onboarding_screen.dart';
import 'paywall_screen.dart';
import 'theme.dart';
import 'widgets.dart';

/// Parent settings (SPEC §6.11), inside the parent area.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final app = ref.watch(appProvider);
    final settings = app.settings;
    final controller = ref.read(appProvider.notifier);
    const back = '/parent/settings';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.back,
          onPressed: () => context.go('/parent'),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: Text(l10n.settingsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            title: Text(l10n.settingsLanguage),
            trailing: DropdownButton<String>(
              key: const Key('settings-language'),
              value: settings.locale ?? context.lang,
              underline: const SizedBox.shrink(),
              items: [
                for (final e in kLanguageNames.entries)
                  DropdownMenuItem(
                    key: Key('settings-language-${e.key}'),
                    value: e.key,
                    child: Text(e.value),
                  ),
              ],
              onChanged: (code) {
                if (code != null) unawaited(controller.setLocale(code));
              },
            ),
          ),
          SwitchListTile(
            key: const Key('settings-sound'),
            title: Text(l10n.settingsSound),
            value: settings.soundOn,
            onChanged: (v) => unawaited(controller.setSoundOn(v)),
          ),
          // The daily reminder (settings.notificationsOn) comes back with
          // notifications (SPEC v1.1); a switch that does nothing is hidden.
          const Divider(),
          ListTile(title: Text(l10n.settingsProfiles)),
          for (final p in app.profiles)
            ListTile(
              key: Key('settings-profile-${p.id}'),
              leading: AvatarBadge(avatarId: p.avatarId, size: 40),
              title: Text(p.name),
              subtitle: p.leftHanded ? Text(l10n.profileLeftHanded) : null,
              trailing: const Icon(Icons.edit_rounded),
              onTap: () => context.go(
                '/profiles/edit?id=${p.id}&back=${Uri.encodeComponent(back)}',
              ),
            ),
          if (app.profiles.length < kMaxProfiles)
            ListTile(
              key: const Key('settings-profile-add'),
              leading: const Icon(Icons.add_rounded),
              title: Text(l10n.profileNew),
              onTap: () => context.go(
                '/profiles/edit?back=${Uri.encodeComponent(back)}',
              ),
            ),
          const Divider(),
          ListTile(
            key: const Key('settings-restore'),
            leading: const Icon(Icons.restore_rounded),
            title: Text(l10n.settingsRestore),
            onTap: () async {
              await ref.read(purchaseServiceProvider).restore();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.settingsRestoreAsked)),
                );
              }
            },
          ),
          if (ref.read(purchaseServiceProvider).canRedeemCode)
            ListTile(
              key: const Key('settings-redeem'),
              leading: const Icon(Icons.redeem_rounded),
              title: Text(l10n.settingsRedeem),
              onTap: () => ref.read(purchaseServiceProvider).redeemCode(),
            ),
          // For the store's reviewers (see kReviewCodeHash).
          if (Theme.of(context).platform == TargetPlatform.android)
            ListTile(
              key: const Key('settings-access-code'),
              leading: const Icon(Icons.vpn_key_outlined),
              title: Text(l10n.settingsAccessCode),
              onTap: () async {
                final typed = await showDialog<String>(
                  context: context,
                  builder: (context) => const _AccessCodeDialog(),
                );
                if (typed == null) return;
                final ok = await controller.redeemAccessCode(typed);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok ? l10n.paywallThanks : l10n.settingsAccessCodeWrong,
                      ),
                    ),
                  );
                }
              },
            ),
          ListTile(
            key: const Key('settings-privacy'),
            leading: const Icon(Icons.privacy_tip_outlined),
            title: Text(l10n.settingsPrivacy),
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(l10n.settingsPrivacy),
                content: Text(l10n.settingsPrivacyBody),
                actions: [
                  TextButton(
                    key: const Key('settings-privacy-policy'),
                    onPressed: () => ref.read(openLinkProvider)(
                      privacyPolicyUrl(context.lang),
                    ),
                    child: Text(l10n.linkPrivacyPolicy),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.ok),
                  ),
                ],
              ),
            ),
          ),
          if (Theme.of(context).platform == TargetPlatform.iOS)
            ListTile(
              key: const Key('settings-terms'),
              leading: const Icon(Icons.description_outlined),
              title: Text(l10n.linkTerms),
              onTap: () => ref.read(openLinkProvider)(appleTermsUrl),
            ),
        ],
      ),
    );
  }
}

class _AccessCodeDialog extends StatefulWidget {
  const _AccessCodeDialog();

  @override
  State<_AccessCodeDialog> createState() => _AccessCodeDialogState();
}

class _AccessCodeDialogState extends State<_AccessCodeDialog> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.settingsAccessCode),
    content: TextField(
      key: const Key('access-code-field'),
      controller: _code,
      autofocus: true,
      autocorrect: false,
      textCapitalization: TextCapitalization.characters,
      onSubmitted: (v) => Navigator.of(context).pop(v),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: Text(context.l10n.cancel),
      ),
      TextButton(
        key: const Key('access-code-ok'),
        onPressed: () => Navigator.of(context).pop(_code.text),
        child: Text(context.l10n.ok),
      ),
    ],
  );
}
