import 'package:flutter_test/flutter_test.dart';
import 'package:hayalo/src/data/store_purchases.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

PricingPhaseWrapper phase(String price, int micros, {bool forever = true}) =>
    PricingPhaseWrapper(
      billingCycleCount: forever ? 0 : 1,
      billingPeriod: forever ? 'P1Y' : 'P1W',
      formattedPrice: price,
      priceAmountMicros: micros,
      priceCurrencyCode: 'TRY',
      recurrenceMode: forever
          ? RecurrenceMode.infiniteRecurring
          : RecurrenceMode.finiteRecurring,
    );

/// The rows Play lists for the yearly plan: its offers, then the base plan.
List<GooglePlayProductDetails> yearly({required bool trial}) =>
    GooglePlayProductDetails.fromProductDetails(
      ProductDetailsWrapper(
        description: '',
        name: 'Family – Yearly',
        title: 'Family – Yearly (Hayalo)',
        productId: 'family_yearly',
        productType: ProductType.subs,
        subscriptionOfferDetails: [
          if (trial)
            SubscriptionOfferDetailsWrapper(
              basePlanId: 'yearly',
              offerId: 'trial',
              offerTags: const [],
              offerIdToken: 'token-trial',
              pricingPhases: [
                phase('Free', 0, forever: false),
                phase('₺699,99', 699990000),
              ],
            ),
          SubscriptionOfferDetailsWrapper(
            basePlanId: 'yearly',
            offerTags: const [],
            offerIdToken: 'token-plain',
            pricingPhases: [phase('₺699,99', 699990000)],
          ),
        ],
      ),
    );

void main() {
  test('Play: the trial is bought, the renewal price is shown', () {
    final rows = yearly(trial: true);
    // Shown as they come, the plan would be there twice, once as "Free".
    expect(rows.map((r) => r.price), ['Free', '₺699,99']);

    final offer = pickOffer(rows)!;
    expect(offer.price, '₺699,99');
    expect(offer.freeTrial, isTrue);
    expect(
      (offer.details as GooglePlayProductDetails).offerToken,
      'token-trial',
    );
  });

  test('Play: a family that had its trial gets the plain plan', () {
    final offer = pickOffer(yearly(trial: false))!;
    expect(offer.price, '₺699,99');
    expect(offer.freeTrial, isFalse);
    expect(
      (offer.details as GooglePlayProductDetails).offerToken,
      'token-plain',
    );
  });

  test('Play: the one-time purchase has one row and no trial', () {
    final rows = GooglePlayProductDetails.fromProductDetails(
      const ProductDetailsWrapper(
        description: '',
        name: 'Family – Lifetime',
        title: 'Family – Lifetime (Hayalo)',
        productId: 'family_lifetime',
        productType: ProductType.inapp,
        oneTimePurchaseOfferDetails: OneTimePurchaseOfferDetailsWrapper(
          formattedPrice: '₺999,99',
          priceAmountMicros: 999990000,
          priceCurrencyCode: 'TRY',
        ),
      ),
    );
    final offer = pickOffer(rows)!;
    expect(offer.price, '₺999,99');
    expect(offer.freeTrial, isFalse);
    expect((offer.details as GooglePlayProductDetails).offerToken, isNull);
  });

  test('App Store: one row, the trial is asked separately', () {
    final row = ProductDetails(
      id: 'family_yearly',
      title: 'Family – Yearly',
      description: '',
      price: r'$39.99',
      rawPrice: 39.99,
      currencyCode: 'USD',
    );
    final offer = pickOffer([row])!;
    expect(offer.details, same(row));
    expect(offer.price, r'$39.99');
    expect(offer.freeTrial, isNull);
  });

  test('a product the store does not list', () {
    expect(pickOffer(const []), isNull);
  });
}
