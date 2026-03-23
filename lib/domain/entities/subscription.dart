import 'package:equatable/equatable.dart';
import 'category.dart';
import 'payment_method.dart';

enum BillingCycle {
  weekly,
  monthly,
  quarterly,
  annual,
  yearly,
}

class Subscription extends Equatable {
  final String id;
  final String serviceName;
  final SubscriptionCategory category;
  final double cost;
  final BillingCycle billingCycle;
  final DateTime startDate;
  final DateTime renewalDate;
  final DateTime? trialEndDate;
  final PaymentMethod paymentMethod;
  final String currency;
  final String? usageNotes;
  final bool isActive;
  final int sharedWith; // number of people sharing (1 = just you)
  final int reminderDaysBefore; // days before renewal to remind (default 3)
  final String? cardColor; // hex color for payment card (e.g. '#FF5733')
  final DateTime createdAt;
  final DateTime updatedAt;

  const Subscription({
    required this.id,
    required this.serviceName,
    required this.category,
    required this.cost,
    required this.billingCycle,
    required this.startDate,
    required this.renewalDate,
    this.trialEndDate,
    required this.paymentMethod,
    this.currency = 'USD',
    this.usageNotes,
    this.isActive = true,
    this.sharedWith = 1,
    this.reminderDaysBefore = 3,
    this.cardColor,
    required this.createdAt,
    required this.updatedAt,
  });

  double get monthlyCost {
    switch (billingCycle) {
      case BillingCycle.weekly:
        return cost * 4.33;
      case BillingCycle.monthly:
        return cost;
      case BillingCycle.quarterly:
        return cost / 3;
      case BillingCycle.annual:
      case BillingCycle.yearly:
        return cost / 12;
    }
  }

  double get annualCost {
    switch (billingCycle) {
      case BillingCycle.weekly:
        return cost * 52;
      case BillingCycle.monthly:
        return cost * 12;
      case BillingCycle.quarterly:
        return cost * 4;
      case BillingCycle.annual:
      case BillingCycle.yearly:
        return cost;
    }
  }

  bool get hasActiveTrial {
    if (trialEndDate == null) return false;
    return DateTime.now().isBefore(trialEndDate!);
  }

  bool get isShared => sharedWith > 1;

  double get personalMonthlyCost => monthlyCost / sharedWith;

  double get personalAnnualCost => annualCost / sharedWith;

  Subscription copyWith({
    String? id,
    String? serviceName,
    SubscriptionCategory? category,
    double? cost,
    BillingCycle? billingCycle,
    DateTime? startDate,
    DateTime? renewalDate,
    DateTime? trialEndDate,
    PaymentMethod? paymentMethod,
    String? currency,
    String? usageNotes,
    bool? isActive,
    int? sharedWith,
    int? reminderDaysBefore,
    String? cardColor,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Subscription(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      category: category ?? this.category,
      cost: cost ?? this.cost,
      billingCycle: billingCycle ?? this.billingCycle,
      startDate: startDate ?? this.startDate,
      renewalDate: renewalDate ?? this.renewalDate,
      trialEndDate: trialEndDate ?? this.trialEndDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      currency: currency ?? this.currency,
      usageNotes: usageNotes ?? this.usageNotes,
      isActive: isActive ?? this.isActive,
      sharedWith: sharedWith ?? this.sharedWith,
      reminderDaysBefore: reminderDaysBefore ?? this.reminderDaysBefore,
      cardColor: cardColor ?? this.cardColor,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        serviceName,
        category,
        cost,
        billingCycle,
        startDate,
        renewalDate,
        trialEndDate,
        paymentMethod,
        currency,
        usageNotes,
        isActive,
        sharedWith,
        reminderDaysBefore,
        cardColor,
        createdAt,
        updatedAt,
      ];
}
