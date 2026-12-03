import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../state/app_state.dart';
import 'profile_form.dart';
import 'theme.dart';
import 'widgets.dart';

/// Languages offered at launch, written in their own language (so they are
/// the same in every locale and do not belong in the ARB files).
/// Every language of the app, each in its own name (SPEC §2, Faz 7).
const Map<String, String> kLanguageNames = {
  'tr': 'Türkçe',
  'en': 'English',
  'it': 'Italiano',
  'pl': 'Polski',
  'id': 'Bahasa Indonesia',
  'ja': '日本語',
  'ko': '한국어',
  'ar': 'العربية',
};

/// Interest ids match the ids of the planned learning paths.
const Map<String, String> kInterestEmoji = {
  'sea': '🐟',
  'animals': '🦁',
  'cute': '🧁',
  'dinosaurs': '🦕',
  'space': '🚀',
  'fairy': '🦄',
};

/// Offered from the start; a monthly pack's interest once the pack is out.
const Set<String> _alwaysInterests = {'sea', 'animals', 'cute', 'dinosaurs'};

/// First launch, done together with a parent (SPEC §6.12):
/// language → paper & pencil → child profile → interests → first lesson.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _page = 0;
  ProfileDraft _draft = const ProfileDraft();
  final Set<String> _interests = {};
  bool _saving = false;

  void _go(int page) => setState(() => _page = page);

  Future<void> _pickLanguage(String code) async {
    await ref.read(appProvider.notifier).setLocale(code);
    if (mounted) _go(1);
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    final app = ref.read(appProvider.notifier);
    final interests = [
      for (final id in kInterestEmoji.keys)
        if (_interests.contains(id)) id,
    ];
    await app.saveProfile(
      name: _draft.name,
      avatarId: _draft.avatarId,
      ageBand: _draft.ageBand,
      leftHanded: _draft.leftHanded,
      interests: interests,
    );
    await app.completeOnboarding();
    if (!mounted) return;
    final first = ref.read(contentProvider).firstLessonFor(interests);
    context.go(first == null ? '/' : '/lesson/$first');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(_page - 1);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: _page == 0
              ? null
              : IconButton(
                  key: const Key('onboarding-back'),
                  tooltip: l10n.back,
                  onPressed: () => _go(_page - 1),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
          title: _Dots(count: 4, current: _page),
        ),
        body: switch (_page) {
          0 => _language(l10n),
          1 => _paper(l10n),
          2 => _profile(l10n),
          _ => _interestsPage(l10n),
        },
      ),
    );
  }

  Widget _language(AppLocalizations l10n) => CenteredScroll(
    children: [
      const Center(child: HayaloMascot()),
      const SizedBox(height: 16),
      ScreenTitle(l10n.onboardingLanguageTitle),
      const SizedBox(height: 24),
      // Language names are endonyms: readable whatever the device language.
      for (final code in kLanguageNames.keys) ...[
        FilledButton(
          key: Key('language-$code'),
          onPressed: () => _pickLanguage(code),
          child: Text(kLanguageNames[code]!),
        ),
        const SizedBox(height: 12),
      ],
    ],
  );

  Widget _paper(AppLocalizations l10n) => CenteredScroll(
    children: [
      const Center(child: HayaloMascot(size: 180)),
      const SizedBox(height: 24),
      ScreenTitle(l10n.onboardingPaperTitle),
      const SizedBox(height: 12),
      Text(
        l10n.onboardingPaperBody,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 32),
      FilledButton(
        key: const Key('onboarding-next'),
        onPressed: () => _go(2),
        child: Text(l10n.next),
      ),
    ],
  );

  Widget _profile(AppLocalizations l10n) => CenteredScroll(
    children: [
      ScreenTitle(l10n.onboardingProfileTitle),
      const SizedBox(height: 20),
      ProfileForm(draft: _draft, onChanged: (d) => setState(() => _draft = d)),
      const SizedBox(height: 20),
      FilledButton(
        key: const Key('onboarding-next'),
        onPressed: _draft.isValid ? () => _go(3) : null,
        child: Text(l10n.next),
      ),
    ],
  );

  Widget _interestsPage(AppLocalizations l10n) {
    final labels = {
      'sea': l10n.interestSea,
      'animals': l10n.interestAnimals,
      'cute': l10n.interestCute,
      'dinosaurs': l10n.interestDinosaurs,
      'space': l10n.interestSpace,
      'fairy': l10n.interestFairy,
    };
    // A monthly pack is offered once it is out.
    final out = {
      for (final p in ref.read(contentProvider).pathsFor(context.lang)) p.id,
    };
    return CenteredScroll(
      children: [
        ScreenTitle(l10n.onboardingInterestsTitle),
        const SizedBox(height: 4),
        Text(l10n.onboardingInterestsHint, textAlign: TextAlign.center),
        const SizedBox(height: 20),
        for (final id in kInterestEmoji.keys.where(
          (id) => _alwaysInterests.contains(id) || out.contains(id),
        )) ...[
          _InterestCard(
            key: Key('interest-$id'),
            emoji: kInterestEmoji[id]!,
            label: labels[id]!,
            selected: _interests.contains(id),
            onTap: () => setState(() {
              if (!_interests.remove(id)) _interests.add(id);
            }),
          ),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 12),
        FilledButton(
          key: const Key('onboarding-start'),
          onPressed: _saving ? null : _finish,
          child: Text(l10n.onboardingStart),
        ),
      ],
    );
  }
}

class _InterestCard extends StatelessWidget {
  const _InterestCard({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? HayaloColors.sea : Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(24),
      side: BorderSide(
        color: selected ? HayaloColors.deepSea : HayaloColors.sand,
        width: 3,
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 40)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.titleLarge),
            ),
            Icon(
              selected ? Icons.check_circle : Icons.circle_outlined,
              color: selected ? HayaloColors.deepSea : HayaloColors.sand,
              size: 32,
            ),
          ],
        ),
      ),
    ),
  );
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < count; i++)
        Container(
          width: i == current ? 22 : 10,
          height: 10,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: i == current ? HayaloColors.pencil : HayaloColors.sand,
            borderRadius: BorderRadius.circular(5),
          ),
        ),
    ],
  );
}
