import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:in_app_purchase_storekit/in_app_purchase_storekit.dart';
import 'package:in_app_purchase_storekit/store_kit_2_wrappers.dart';

import '../state/access.dart';
import 'purchases.dart';

/// What the paywall shows for a product and what a tap on it buys.
/// [freeTrial] is `null` where the store's list does not tell (App Store).
typedef StoreOffer = ({ProductDetails details, String price, bool? freeTrial});

/// The offer to show out of the [rows] a store lists for one product; `null`
/// when it lists none.
///
/// The App Store lists a product once. Play lists a subscription once for
/// its base plan and once for every offer this buyer may use (the yearly
/// plan's 7-day trial, SPEC §8): the row that starts free is the one to buy,
/// and the price to show is what a renewal costs, where the row's own price
/// is the first phase ("Free").
StoreOffer? pickOffer(List<ProductDetails> rows) {
  if (rows.isEmpty) return null;
  final plans = [
    for (final r in rows)
      if (r is GooglePlayProductDetails && r.subscriptionIndex != null) r,
  ];
  if (plans.isEmpty) {
    final only = rows.first;
    return (
      details: only,
      price: only.price,
      freeTrial: only is GooglePlayProductDetails ? false : null,
    );
  }
  SubscriptionOfferDetailsWrapper offer(GooglePlayProductDetails r) =>
      r.productDetails.subscriptionOfferDetails![r.subscriptionIndex!];
  final trial = plans
      .where((r) => offer(r).pricingPhases.first.priceAmountMicros == 0)
      .firstOrNull;
  final chosen =
      trial ??
      plans.where((r) => offer(r).offerId == null).firstOrNull ??
      plans.first;
  return (
    details: chosen,
    price: offer(chosen).pricingPhases.last.formattedPrice,
    freeTrial: trial != null,
  );
}

/// How a purchase ended that the store did not confirm; `null` when it did.
PurchaseEnd? purchaseEnd(PurchaseStatus status) => switch (status) {
  PurchaseStatus.canceled => PurchaseEnd.cancelled,
  PurchaseStatus.pending => PurchaseEnd.pending,
  PurchaseStatus.error => PurchaseEnd.failed,
  PurchaseStatus.purchased || PurchaseStatus.restored => null,
};

/// [PurchaseService] over App Store and Google Play (SPEC §8). No server:
///
/// * iOS: StoreKit 2. Only transactions StoreKit verified on the device
///   count (`Transaction.currentEntitlements` drops unverified ones).
/// * Android: Play Billing purchase state `purchased`, acknowledged here.
///
/// The current state is asked from the store at start and after a restore,
/// so an expired or refunded purchase relocks the lessons. If the store
/// cannot be asked (offline), the cached entitlements stay as they are.
class StorePurchases implements PurchaseService {
  StorePurchases() {
    _purchases = _iap.purchaseStream.listen(
      _onPurchases,
      onError: (Object e) => debugPrint('purchase stream: $e'),
    );
    unawaited(_refresh());
  }

  final InAppPurchase _iap = InAppPurchase.instance;
  final StreamController<PurchaseUpdate> _updates =
      StreamController.broadcast();
  final StreamController<PurchaseEnd> _ended = StreamController.broadcast();
  late final StreamSubscription<List<PurchaseDetails>> _purchases;
  final Map<String, ProductDetails> _details = {};

  @override
  Stream<PurchaseUpdate> get updates => _updates.stream;

  @override
  Stream<PurchaseEnd> get ended => _ended.stream;

  @override
  Future<List<StoreProduct>> loadProducts() async {
    try {
      if (!await _iap.isAvailable()) return const [];
      final response = await _iap.queryProductDetails(Products.all.toSet());
      final products = <StoreProduct>[];
      for (final id in Products.all) {
        final offer = pickOffer([
          for (final d in response.productDetails)
            if (d.id == id) d,
        ]);
        if (offer == null) continue;
        _details[id] = offer.details;
        products.add(
          StoreProduct(
            id: id,
            title: offer.details.title,
            price: offer.price,
            freeTrial: offer.freeTrial ?? await _trialOpen(id),
          ),
        );
      }
      return products;
    } on Object catch (e) {
      debugPrint('store products: $e');
      return const [];
    }
  }

  /// Whether the App Store still gives this buyer the yearly plan's trial
  /// (the only product with one, SPEC §8).
  Future<bool> _trialOpen(String id) async {
    if (id != Products.yearly || !(Platform.isIOS || Platform.isMacOS)) {
      return false;
    }
    try {
      return await SK2Product.isIntroductoryOfferEligible(id);
    } on Object catch (e) {
      debugPrint('store trial: $e');
      return true; // The App Store's own sheet states the terms either way.
    }
  }

  @override
  Future<bool> buy(String productId) async {
    try {
      if (!_details.containsKey(productId)) await loadProducts();
      final details = _details[productId];
      if (details == null) return false;
      // Subscriptions are bought through the same call in this plugin.
      return await _iap.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: details),
      );
    } on Object catch (e) {
      debugPrint('store buy: $e');
      return false;
    }
  }

  @override
  Future<void> restore() async {
    try {
      await _iap.restorePurchases();
    } on Object catch (e) {
      debugPrint('store restore: $e');
    }
    await _refresh();
  }

  @override
  bool get canRedeemCode => Platform.isIOS;

  @override
  Future<void> redeemCode() async {
    if (!canRedeemCode) return;
    try {
      // StoreKit 2's offer code sheet (SPEC §8); the redeemed transaction
      // arrives on the purchase stream like any purchase.
      await _iap
          .getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>()
          .presentCodeRedemptionSheet();
    } on Object catch (e) {
      debugPrint('store redeem: $e');
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored) {
        // StoreKit 2 only reports verified transactions; Play only reports
        // this state once the payment went through.
        _updates.add(PurchaseUpdate(productId: p.productID, active: true));
      }
      final end = purchaseEnd(p.status);
      if (end != null) _ended.add(end);
      if (p.pendingCompletePurchase) {
        // Finishes the transaction (iOS) / acknowledges it (Android);
        // unacknowledged Play purchases are refunded after three days.
        try {
          await _iap.completePurchase(p);
        } on Object catch (e) {
          debugPrint('store complete: $e');
        }
      }
    }
    if (purchases.any((p) => p.status == PurchaseStatus.restored)) {
      unawaited(_refresh());
    }
  }

  /// Reports every product as active or not, as the store sees it now.
  Future<void> _refresh() async {
    try {
      final Map<String, DateTime?> active;
      if (Platform.isIOS || Platform.isMacOS) {
        active = {
          for (final t in await SK2Transaction.currentEntitlements())
            t.productId: _millis(t.expirationDate),
        };
      } else if (Platform.isAndroid) {
        final android = _iap
            .getPlatformAddition<InAppPurchaseAndroidPlatformAddition>();
        final response = await android.queryPastPurchases();
        if (response.error != null) return; // Unknown: keep the cache.
        active = {};
        for (final p in response.pastPurchases) {
          final purchase = p.billingClientPurchase;
          if (purchase.purchaseState != PurchaseStateWrapper.purchased) {
            continue;
          }
          for (final id in purchase.products) {
            active[id] = null; // Play renews or cancels on its own.
          }
          if (!purchase.isAcknowledged) {
            await _iap.completePurchase(p);
          }
        }
      } else {
        return;
      }
      for (final id in Products.all) {
        _updates.add(
          PurchaseUpdate(
            productId: id,
            active: active.containsKey(id),
            expiresAt: active[id],
          ),
        );
      }
    } on Object catch (e) {
      debugPrint('store refresh: $e');
    }
  }

  static DateTime? _millis(String? value) {
    final ms = int.tryParse(value ?? '');
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  @override
  void dispose() {
    unawaited(_purchases.cancel());
    unawaited(_updates.close());
    unawaited(_ended.close());
  }
}
