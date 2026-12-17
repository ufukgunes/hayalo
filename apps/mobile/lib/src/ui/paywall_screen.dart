import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/links.dart';
import '../data/purchases.dart';
import '../state/access.dart';
import '../state/app_state.dart';
import 'theme.dart';
import 'widgets.dart';

final purchaseServiceProvider = Provider<PurchaseService>((ref) => NoStore());

/// Paywall (SPEC §8). Written for the parent, only reached through the
/// parental gate, always closable: the child carries on with the free
/// lessons.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({
    required this.then,
    this.firstDrawing = false,
    super.key,
  });

  /// Where closing (or buying) leads.
  final String then;

  /// Shown right after the first finished drawing.
  final bool firstDrawing;

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  late final Future<List<StoreProduct>> _products = ref
      .read(purchaseServiceProvider)
      .loadProducts();
  String? _buying;
  late final StreamSubscription<PurchaseEnd> _ended;

  @override
  void initState() {
    super.initState();
    _ended = ref.read(purchaseServiceProvider).ended.listen(_onEnded);
  }

  @override
  void dispose() {
    unawaited(_ended.cancel());
    super.dispose();
  }

  /// Nothing was bought (yet): the products can be tapped again.
  void _onEnded(PurchaseEnd end) {
    if (!mounted) return;
    setState(() => _buying = null);
    final text = switch (end) {
      PurchaseEnd.cancelled => null, // The parent's own choice.
      PurchaseEnd.pending => context.l10n.paywallPending,
      PurchaseEnd.failed => context.l10n.paywallFailed,
    };
    if (text != null) _say(text);
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _restore() async {
    await ref.read(purchaseServiceProvider).restore();
    if (mounted) _say(context.l10n.settingsRestoreAsked);
  }

  Future<void> _buy(String id) async {
    setState(() => _buying = id);
    final started = await ref.read(purchaseServiceProvider).buy(id);
    if (mounted && !started) _onEnded(PurchaseEnd.failed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fullAccess = ref.watch(appProvider.select((s) => s.fullAccess));
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          key: const Key('paywall-close'),
          tooltip: l10n.close,
          onPressed: () => context.go(widget.then),
          icon: const Icon(Icons.close_rounded),
        ),
      ),
      body: CenteredScroll(
        children: [
          const Center(child: HayaloMascot(size: 110)),
          const SizedBox(height: 12),
          ScreenTitle(
            fullAccess
                ? l10n.paywallThanks
                : widget.firstDrawing
                ? l10n.paywallFirstTitle
                : l10n.paywallTitle,
          ),
          const SizedBox(height: 16),
          if (fullAccess)
            FilledButton(
              key: const Key('paywall-done'),
              onPressed: () => context.go(widget.then),
              child: Text(l10n.aliveContinue),
            )
          else ...[
            for (final line in [
              l10n.paywallPointLessons,
              l10n.paywallPointProfiles,
              l10n.paywallPointNoAds,
              l10n.paywallPointOffline,
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: HayaloColors.leaf),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        line,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            FutureBuilder<List<StoreProduct>>(
              future: _products,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                final products = snapshot.data ?? const <StoreProduct>[];
                if (products.isEmpty) {
                  return Text(
                    l10n.paywallStoreUnavailable,
                    key: const Key('paywall-unavailable'),
                    textAlign: TextAlign.center,
                  );
                }
                // Yearly first: it carries the trial.
                final sorted = [
                  for (final id in Products.all)
                    ...products.where((p) => p.id == id),
                ];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final p in sorted)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ProductCard(
                          product: p,
                          label: switch (p.id) {
                            Products.yearly => l10n.paywallYearly,
                            Products.monthly => l10n.paywallMonthly,
                            _ => l10n.paywallLifetime,
                          },
                          // Only where the store really gives one: a
                          // family that had its trial pays from day one.
                          note: p.id == Products.yearly && p.freeTrial
                              ? l10n.paywallTrial
                              : null,
                          highlighted: p.id == Products.yearly,
                          busy: _buying == p.id,
                          onTap: _buying == null ? () => _buy(p.id) : null,
                        ),
                      ),
                  ],
                );
              },
            ),
            TextButton(
              key: const Key('paywall-restore'),
              onPressed: _restore,
              child: Text(l10n.settingsRestore),
            ),
            Text(
              l10n.paywallLegal,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            // The App Store wants both links next to a subscription.
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                TextButton(
                  key: const Key('paywall-privacy'),
                  onPressed: () => ref.read(openLinkProvider)(
                    privacyPolicyUrl(context.lang),
                  ),
                  child: Text(l10n.linkPrivacyPolicy),
                ),
                if (Theme.of(context).platform == TargetPlatform.iOS)
                  TextButton(
                    key: const Key('paywall-terms'),
                    onPressed: () => ref.read(openLinkProvider)(appleTermsUrl),
                    child: Text(l10n.linkTerms),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.label,
    required this.highlighted,
    required this.busy,
    required this.onTap,
    this.note,
  });

  final StoreProduct product;
  final String label;
  final String? note;
  final bool highlighted;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: highlighted ? HayaloColors.sea : Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(
        color: highlighted ? HayaloColors.deepSea : HayaloColors.sand,
        width: 3,
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      key: Key('product-${product.id}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.titleLarge),
                  if (note != null)
                    Text(note!, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            if (busy)
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 3),
              )
            else
              Text(
                product.price,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
          ],
        ),
      ),
    ),
  );
}
