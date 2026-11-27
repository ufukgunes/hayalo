import 'dart:async';

/// A product as the store presents it (localized title and price).
class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.title,
    required this.price,
  });

  final String id;
  final String title;

  /// Formatted by the store in the buyer's currency.
  final String price;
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

/// The app's only door to the stores. Everything else is offline.
abstract class PurchaseService {
  /// The products that can be bought; empty when the store is unreachable.
  Future<List<StoreProduct>> loadProducts();

  /// Starts a purchase. The outcome arrives on [updates]; `false` when it
  /// could not even be started.
  Future<bool> buy(String productId);

  /// Asks the store for earlier purchases; they arrive on [updates].
  Future<void> restore();

  Stream<PurchaseUpdate> get updates;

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
  Stream<PurchaseUpdate> get updates => const Stream.empty();

  @override
  void dispose() {}
}
