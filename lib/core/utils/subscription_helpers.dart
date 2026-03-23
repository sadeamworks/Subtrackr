import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/subscription.dart';
import 'currency_utils.dart';

/// Helper utilities for subscription management
class SubscriptionHelpers {
  /// Calculate renewal date based on start date and billing cycle
  static DateTime calculateRenewalDate(DateTime startDate, BillingCycle cycle) {
    switch (cycle) {
      case BillingCycle.weekly:
        return startDate.add(const Duration(days: 7));
      case BillingCycle.monthly:
        return DateTime(
          startDate.year,
          startDate.month + 1,
          startDate.day,
        );
      case BillingCycle.quarterly:
        return DateTime(
          startDate.year,
          startDate.month + 3,
          startDate.day,
        );
      case BillingCycle.yearly:
      case BillingCycle.annual:
        return DateTime(
          startDate.year + 1,
          startDate.month,
          startDate.day,
        );
    }
  }

  /// Detect category from service name using fuzzy matching
  static SubscriptionCategory detectCategory(String serviceName) {
    final name = serviceName.toLowerCase();

    // Entertainment keywords
    if (_matchesAny(name, [
      'netflix', 'hulu', 'disney', 'hbo', 'prime', 'video', 'tv',
      'spotify', 'apple music', 'youtube', 'music', 'tidal', 'pandora',
      'xbox', 'playstation', 'nintendo', 'gaming', 'game', 'twitch',
      'streaming', 'podcast'
    ])) {
      return SubscriptionCategory.entertainment;
    }

    // Productivity keywords
    if (_matchesAny(name, [
      'microsoft', 'office', '365', 'google', 'workspace', 'notion',
      'evernote', 'dropbox', 'icloud', 'drive', 'storage', 'cloud',
      'adobe', 'figma', 'canva', 'sketch', 'design', 'slack', 'zoom',
      'github', 'gitlab', 'jira', 'confluence', 'asana', 'trello'
    ])) {
      return SubscriptionCategory.productivity;
    }

    // Health & Fitness keywords
    if (_matchesAny(name, [
      'peloton', 'fitness', 'gym', 'workout', 'health', 'strava',
      'myfitnesspal', 'headspace', 'calm', 'meditation', 'yoga'
    ])) {
      return SubscriptionCategory.health;
    }

    // Default to other
    return SubscriptionCategory.other;
  }

  /// Check if name matches any of the keywords
  static bool _matchesAny(String name, List<String> keywords) {
    return keywords.any((keyword) => name.contains(keyword));
  }

  /// Get device currency based on locale
  static String getDeviceCurrency() {
    try {
      final locale = WidgetsBinding.instance.platformDispatcher.locale;
      final format = NumberFormat.simpleCurrency(locale: locale.toString());
      return format.currencySymbol == '\$' ? 'USD' : format.currencyName ?? 'USD';
    } catch (e) {
      return 'USD'; // Default fallback
    }
  }

  /// Format currency for display (delegates to CurrencyUtils)
  static String formatCurrency(double amount, String currency) {
    return CurrencyUtils.formatCurrency(amount, currency);
  }

  /// Get billing cycle display name
  static String getBillingCycleDisplay(BillingCycle cycle) {
    switch (cycle) {
      case BillingCycle.weekly:
        return 'Weekly';
      case BillingCycle.monthly:
        return 'Monthly';
      case BillingCycle.quarterly:
        return 'Quarterly';
      case BillingCycle.yearly:
      case BillingCycle.annual:
        return 'Yearly';
    }
  }

  /// Get billing cycle hint for cost input
  static String getBillingCycleHint(BillingCycle cycle) {
    switch (cycle) {
      case BillingCycle.weekly:
        return 'e.g., \$2.99/week';
      case BillingCycle.monthly:
        return 'e.g., \$9.99/month';
      case BillingCycle.quarterly:
        return 'e.g., \$29.99/quarter';
      case BillingCycle.yearly:
      case BillingCycle.annual:
        return 'e.g., \$99.99/year';
    }
  }
}
