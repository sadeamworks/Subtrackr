import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/payment_method.dart';

class SubscriptionModel extends Subscription {
  const SubscriptionModel({
    required super.id,
    required super.serviceName,
    required super.category,
    required super.cost,
    required super.billingCycle,
    required super.startDate,
    required super.renewalDate,
    super.trialEndDate,
    required super.paymentMethod,
    super.currency,
    super.usageNotes,
    super.isActive,
    super.sharedWith,
    super.reminderDaysBefore,
    super.cardColor,
    required super.createdAt,
    required super.updatedAt,
  });

  factory SubscriptionModel.fromEntity(Subscription subscription) {
    return SubscriptionModel(
      id: subscription.id,
      serviceName: subscription.serviceName,
      category: subscription.category,
      cost: subscription.cost,
      billingCycle: subscription.billingCycle,
      startDate: subscription.startDate,
      renewalDate: subscription.renewalDate,
      trialEndDate: subscription.trialEndDate,
      paymentMethod: subscription.paymentMethod,
      currency: subscription.currency,
      usageNotes: subscription.usageNotes,
      isActive: subscription.isActive,
      sharedWith: subscription.sharedWith,
      reminderDaysBefore: subscription.reminderDaysBefore,
      cardColor: subscription.cardColor,
      createdAt: subscription.createdAt,
      updatedAt: subscription.updatedAt,
    );
  }

  factory SubscriptionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final paymentData = data['paymentMethod'] as Map<String, dynamic>?;
    return SubscriptionModel(
      id: doc.id,
      serviceName: data['serviceName'] as String? ?? 'Unknown',
      category: SubscriptionCategory.values.firstWhere(
        (e) => e.name == data['category'],
        orElse: () => SubscriptionCategory.other,
      ),
      cost: (data['cost'] as num?)?.toDouble() ?? 0.0,
      billingCycle: BillingCycle.values.firstWhere(
        (e) => e.name == data['billingCycle'],
        orElse: () => BillingCycle.monthly,
      ),
      startDate: data['startDate'] is Timestamp
          ? (data['startDate'] as Timestamp).toDate()
          : DateTime.now(),
      renewalDate: data['renewalDate'] is Timestamp
          ? (data['renewalDate'] as Timestamp).toDate()
          : DateTime.now(),
      trialEndDate: data['trialEndDate'] is Timestamp
          ? (data['trialEndDate'] as Timestamp).toDate()
          : null,
      paymentMethod: PaymentMethod(
        type: paymentData?['type'] as String? ?? 'unknown',
        lastFourDigits: paymentData?['lastFourDigits'] as String?,
        displayName: paymentData?['displayName'] as String?,
      ),
      currency: data['currency'] as String? ?? 'USD',
      usageNotes: data['usageNotes'] as String?,
      isActive: data['isActive'] as bool? ?? true,
      sharedWith: (data['sharedWith'] as int?) ?? 1,
      reminderDaysBefore: (data['reminderDaysBefore'] as int?) ?? 3,
      cardColor: data['cardColor'] as String?,
      createdAt: data['createdAt'] is Timestamp
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updatedAt'] is Timestamp
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    final paymentData = json['paymentMethod'] as Map<String, dynamic>?;
    return SubscriptionModel(
      id: json['id'] as String? ?? '',
      serviceName: json['serviceName'] as String? ?? 'Unknown',
      category: SubscriptionCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => SubscriptionCategory.other,
      ),
      cost: (json['cost'] as num?)?.toDouble() ?? 0.0,
      billingCycle: BillingCycle.values.firstWhere(
        (e) => e.name == json['billingCycle'],
        orElse: () => BillingCycle.monthly,
      ),
      startDate: DateTime.tryParse(json['startDate'] as String? ?? '') ?? DateTime.now(),
      renewalDate: DateTime.tryParse(json['renewalDate'] as String? ?? '') ?? DateTime.now(),
      trialEndDate: json['trialEndDate'] != null
          ? DateTime.tryParse(json['trialEndDate'] as String)
          : null,
      paymentMethod: PaymentMethod(
        type: paymentData?['type'] as String? ?? 'unknown',
        lastFourDigits: paymentData?['lastFourDigits'] as String?,
        displayName: paymentData?['displayName'] as String?,
      ),
      currency: json['currency'] as String? ?? 'USD',
      usageNotes: json['usageNotes'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      sharedWith: (json['sharedWith'] as int?) ?? 1,
      reminderDaysBefore: (json['reminderDaysBefore'] as int?) ?? 3,
      cardColor: json['cardColor'] as String?,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'serviceName': serviceName,
      'category': category.name,
      'cost': cost,
      'billingCycle': billingCycle.name,
      'startDate': Timestamp.fromDate(startDate),
      'renewalDate': Timestamp.fromDate(renewalDate),
      'trialEndDate': trialEndDate != null
          ? Timestamp.fromDate(trialEndDate!)
          : null,
      'paymentMethod': {
        'type': paymentMethod.type,
        'lastFourDigits': paymentMethod.lastFourDigits,
        'displayName': paymentMethod.displayName,
      },
      'currency': currency,
      'usageNotes': usageNotes,
      'isActive': isActive,
      'sharedWith': sharedWith,
      'reminderDaysBefore': reminderDaysBefore,
      'cardColor': cardColor,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'serviceName': serviceName,
      'category': category.name,
      'cost': cost,
      'billingCycle': billingCycle.name,
      'startDate': startDate.toIso8601String(),
      'renewalDate': renewalDate.toIso8601String(),
      'trialEndDate': trialEndDate?.toIso8601String(),
      'paymentMethod': {
        'type': paymentMethod.type,
        'lastFourDigits': paymentMethod.lastFourDigits,
        'displayName': paymentMethod.displayName,
      },
      'currency': currency,
      'usageNotes': usageNotes,
      'isActive': isActive,
      'sharedWith': sharedWith,
      'reminderDaysBefore': reminderDaysBefore,
      'cardColor': cardColor,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}
