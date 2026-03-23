import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

class AnalyticsService {
  FirebaseAnalytics? _analytics;

  AnalyticsService() {
    try {
      _analytics = FirebaseAnalytics.instance;
    } catch (e) {
      debugPrint('FirebaseAnalytics not available: $e');
    }
  }

  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    try {
      await _analytics?.logEvent(
        name: name,
        parameters: parameters,
      );
    } catch (e) {
      // Silently fail if analytics is not configured
    }
  }

  Future<void> logSubscriptionAdded(String serviceName, String category) async {
    await logEvent('subscription_added', parameters: {
      'service_name': serviceName,
      'category': category,
    });
  }

  Future<void> logSubscriptionUpdated(String serviceName) async {
    await logEvent('subscription_updated', parameters: {
      'service_name': serviceName,
    });
  }

  Future<void> logSubscriptionDeleted(String serviceName) async {
    await logEvent('subscription_deleted', parameters: {
      'service_name': serviceName,
    });
  }

  Future<void> logReminderOpened(String subscriptionId) async {
    await logEvent('reminder_opened', parameters: {
      'subscription_id': subscriptionId,
    });
  }

  Future<void> logDealSuggestionClicked(String dealName) async {
    await logEvent('deal_suggestion_clicked', parameters: {
      'deal_name': dealName,
    });
  }

  Future<void> logCancellationGuideViewed(String serviceName) async {
    await logEvent('cancellation_guide_viewed', parameters: {
      'service_name': serviceName,
    });
  }

  Future<void> logPremiumUpgradeAttempted(String productId) async {
    await logEvent('premium_upgrade_attempted', parameters: {
      'product_id': productId,
    });
  }

  Future<void> logPremiumUpgraded(String productId) async {
    await logEvent('premium_upgraded', parameters: {
      'product_id': productId,
    });
  }

  Future<void> setUserId(String userId) async {
    try {
      await _analytics?.setUserId(id: userId);
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> setUserProperty(String name, String value) async {
    try {
      await _analytics?.setUserProperty(name: name, value: value);
    } catch (e) {
      // Silently fail
    }
  }

  Future<void> logScreenView(String screenName) async {
    try {
      await _analytics?.logScreenView(screenName: screenName);
    } catch (e) {
      // Silently fail
    }
  }
}
