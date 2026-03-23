import 'package:flutter_test/flutter_test.dart';
import 'package:subtrackr/domain/entities/subscription.dart';
import 'package:subtrackr/domain/entities/category.dart';
import 'package:subtrackr/domain/entities/payment_method.dart';
import 'package:subtrackr/core/utils/currency_utils.dart';
import 'package:subtrackr/core/utils/subscription_helpers.dart';

Subscription _createTestSubscription({
  BillingCycle billingCycle = BillingCycle.monthly,
  double cost = 9.99,
  String currency = 'USD',
  DateTime? trialEndDate,
  bool isActive = true,
}) {
  final now = DateTime.now();
  return Subscription(
    id: 'test-id',
    serviceName: 'Netflix',
    category: SubscriptionCategory.streaming,
    cost: cost,
    billingCycle: billingCycle,
    startDate: now.subtract(const Duration(days: 30)),
    renewalDate: now.add(const Duration(days: 5)),
    trialEndDate: trialEndDate,
    paymentMethod: const PaymentMethod(type: 'card', lastFourDigits: '4242'),
    currency: currency,
    isActive: isActive,
    createdAt: now,
    updatedAt: now,
  );
}

void main() {
  group('Subscription entity', () {
    test('monthlyCost returns cost for monthly billing', () {
      final sub = _createTestSubscription(
        billingCycle: BillingCycle.monthly,
        cost: 9.99,
      );
      expect(sub.monthlyCost, 9.99);
    });

    test('monthlyCost divides by 12 for annual billing', () {
      final sub = _createTestSubscription(
        billingCycle: BillingCycle.annual,
        cost: 120.0,
      );
      expect(sub.monthlyCost, 10.0);
    });

    test('monthlyCost divides by 3 for quarterly billing', () {
      final sub = _createTestSubscription(
        billingCycle: BillingCycle.quarterly,
        cost: 30.0,
      );
      expect(sub.monthlyCost, 10.0);
    });

    test('monthlyCost multiplies by 4.33 for weekly billing', () {
      final sub = _createTestSubscription(
        billingCycle: BillingCycle.weekly,
        cost: 2.0,
      );
      expect(sub.monthlyCost, closeTo(8.66, 0.01));
    });

    test('annualCost returns cost * 12 for monthly billing', () {
      final sub = _createTestSubscription(
        billingCycle: BillingCycle.monthly,
        cost: 10.0,
      );
      expect(sub.annualCost, 120.0);
    });

    test('annualCost returns cost for annual billing', () {
      final sub = _createTestSubscription(
        billingCycle: BillingCycle.annual,
        cost: 99.99,
      );
      expect(sub.annualCost, 99.99);
    });

    test('hasActiveTrial returns false when no trial date', () {
      final sub = _createTestSubscription();
      expect(sub.hasActiveTrial, false);
    });

    test('hasActiveTrial returns true when trial is in the future', () {
      final sub = _createTestSubscription(
        trialEndDate: DateTime.now().add(const Duration(days: 7)),
      );
      expect(sub.hasActiveTrial, true);
    });

    test('hasActiveTrial returns false when trial has passed', () {
      final sub = _createTestSubscription(
        trialEndDate: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(sub.hasActiveTrial, false);
    });

    test('copyWith preserves unchanged fields', () {
      final sub = _createTestSubscription(cost: 9.99);
      final updated = sub.copyWith(cost: 14.99);
      expect(updated.cost, 14.99);
      expect(updated.serviceName, 'Netflix');
      expect(updated.id, 'test-id');
    });

    test('equatable compares by value', () {
      final now = DateTime(2024, 1, 1);
      final sub1 = Subscription(
        id: 'id',
        serviceName: 'Test',
        category: SubscriptionCategory.other,
        cost: 5.0,
        billingCycle: BillingCycle.monthly,
        startDate: now,
        renewalDate: now,
        paymentMethod: const PaymentMethod(type: 'card'),
        createdAt: now,
        updatedAt: now,
      );
      final sub2 = Subscription(
        id: 'id',
        serviceName: 'Test',
        category: SubscriptionCategory.other,
        cost: 5.0,
        billingCycle: BillingCycle.monthly,
        startDate: now,
        renewalDate: now,
        paymentMethod: const PaymentMethod(type: 'card'),
        createdAt: now,
        updatedAt: now,
      );
      expect(sub1, equals(sub2));
    });
  });

  group('PaymentMethod', () {
    test('displayString shows type and last four', () {
      const pm = PaymentMethod(type: 'card', lastFourDigits: '4242');
      expect(pm.displayString, 'CARD •••• 4242');
    });

    test('displayString shows type only when no last four', () {
      const pm = PaymentMethod(type: 'paypal');
      expect(pm.displayString, 'PAYPAL');
    });

    test('displayString shows displayName when set', () {
      const pm = PaymentMethod(type: 'card', displayName: 'My Visa');
      expect(pm.displayString, 'My Visa');
    });
  });

  group('CurrencyUtils', () {
    test('formats USD correctly', () {
      final result = CurrencyUtils.formatCurrency(9.99, 'USD');
      expect(result, contains('9.99'));
      expect(result, contains('\$'));
    });

    test('formats EUR correctly', () {
      final result = CurrencyUtils.formatCurrency(9.99, 'EUR');
      expect(result, contains('9.99'));
    });

    test('formats JPY correctly', () {
      final result = CurrencyUtils.formatCurrency(1000, 'JPY');
      expect(result, contains('1,000'));
    });
  });

  group('SubscriptionHelpers', () {
    test('detectCategory identifies streaming services', () {
      expect(
        SubscriptionHelpers.detectCategory('Netflix'),
        SubscriptionCategory.entertainment,
      );
      expect(
        SubscriptionHelpers.detectCategory('Spotify'),
        SubscriptionCategory.entertainment,
      );
    });

    test('detectCategory identifies productivity services', () {
      expect(
        SubscriptionHelpers.detectCategory('Notion'),
        SubscriptionCategory.productivity,
      );
      expect(
        SubscriptionHelpers.detectCategory('Figma'),
        SubscriptionCategory.productivity,
      );
    });

    test('detectCategory returns other for unknown', () {
      expect(
        SubscriptionHelpers.detectCategory('SomeRandomApp'),
        SubscriptionCategory.other,
      );
    });

    test('calculateRenewalDate adds 1 month for monthly', () {
      final start = DateTime(2024, 3, 15);
      final renewal = SubscriptionHelpers.calculateRenewalDate(
        start,
        BillingCycle.monthly,
      );
      expect(renewal, DateTime(2024, 4, 15));
    });

    test('calculateRenewalDate adds 1 year for annual', () {
      final start = DateTime(2024, 3, 15);
      final renewal = SubscriptionHelpers.calculateRenewalDate(
        start,
        BillingCycle.annual,
      );
      expect(renewal, DateTime(2025, 3, 15));
    });

    test('calculateRenewalDate adds 7 days for weekly', () {
      final start = DateTime(2024, 3, 15);
      final renewal = SubscriptionHelpers.calculateRenewalDate(
        start,
        BillingCycle.weekly,
      );
      expect(renewal, DateTime(2024, 3, 22));
    });

    test('getBillingCycleDisplay returns correct strings', () {
      expect(
        SubscriptionHelpers.getBillingCycleDisplay(BillingCycle.monthly),
        'Monthly',
      );
      expect(
        SubscriptionHelpers.getBillingCycleDisplay(BillingCycle.annual),
        'Yearly',
      );
    });
  });
}
