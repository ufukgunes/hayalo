import 'dart:async';

/// A product as the store presents it (localized title and price).
class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.title,
    required this.price,
    this.freeTrial = false,
  });

  final String id;
  final String title;

  /// Formatted by the store in the buyer's currency. For a subscription,
  /// what each renewal costs.
  final String price;

  /// Whether the store gives this buyer a free trial before the first
  /// payment (a family that already had one gets none).
  final bool freeTrial;
}

/// A purchase the store has verified on the device (SPEC §8: StoreKit 2
/// verification on iOS, purchase state + acknowledge on Android).
class PurchaseUpdate {
  const PurchaseUpdate({
    required this.productId,
    required this.active,
    this.expiresAt,
  });

  final String productId;
  final bool active;
  final DateTime? expiresAt;
}

/// Why a purchase that was started did not unlock anything (yet).
enum PurchaseEnd {
  /// The parent closed the store's sheet.
  cancelled,

  /// Waiting for approval (Ask to Buy) or a slow payment; if it goes
  /// through, it arrives as a [PurchaseUpdate].
  pending,
  failed,
}

/// The app's only door to the stores. Everything else is offline.
abstract class PurchaseService {
  /// The products that can be bought; empty when the store is unreachable.
  Future<List<StoreProduct>> loadProducts();

  /// Starts a purchase. The outcome arrives on [updates]; `false` when it
  /// could not even be started.
  Future<bool> buy(String productId);

  /// Asks the store for earlier purchases; they arrive on [updates].
  Future<void> restore();

  /// Whether the store's own sheet for redeeming an offer code can be shown
  /// in the app (App Store only; Play codes are redeemed in the Play Store).
  bool get canRedeemCode;

  /// Shows that sheet. A redeemed code arrives on [updates] like a purchase.
  Future<void> redeemCode();

  Stream<PurchaseUpdate> get updates;

  /// Purchases that ended without [updates] confirming them.
  Stream<PurchaseEnd> get ended;

  void dispose();
}

/// No store at all (tests, unsupported platforms): nothing to buy.
class NoStore implements PurchaseService {
  @override
  Future<List<StoreProduct>> loadProducts() async => const [];

  @override
  Future<bool> buy(String productId) async => false;

  @override
  Future<void> restore() async {}

  @override
  bool get canRedeemCode => false;

  @override
  Future<void> redeemCode() async {}

  @override
  Stream<PurchaseUpdate> get updates => const Stream.empty();

  @override
  Stream<PurchaseEnd> get ended => const Stream.empty();

  @override
  void dispose() {}
}
