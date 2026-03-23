import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/service_locator.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/usecases/add_subscription.dart';
import '../../domain/usecases/get_subscriptions.dart';
import '../../domain/usecases/update_subscription.dart';
import '../../domain/usecases/delete_subscription.dart';
import '../../core/di/service_locator.dart';
import '../../data/services/analytics_service.dart';
import '../../data/services/home_widget_service.dart';
import '../../data/services/price_history_service.dart';

final subscriptionProvider =
    AsyncNotifierProvider<SubscriptionNotifier, List<Subscription>>(SubscriptionNotifier.new);

class SubscriptionNotifier extends AsyncNotifier<List<Subscription>> {
  late final GetSubscriptions _getSubscriptions;
  late final AddSubscription _addSubscription;
  late final UpdateSubscription _updateSubscription;
  late final DeleteSubscription _deleteSubscription;

  @override
  Future<List<Subscription>> build() async {
    _getSubscriptions = getIt<GetSubscriptions>();
    _addSubscription = getIt<AddSubscription>();
    _updateSubscription = getIt<UpdateSubscription>();
    _deleteSubscription = getIt<DeleteSubscription>();

    final subs = await _getSubscriptions();
    _updateHomeWidget(subs);
    _recordPrices(subs);
    return subs;
  }

  void _recordPrices(List<Subscription> subs) {
    try {
      final priceService = getIt<PriceHistoryService>();
      for (final sub in subs) {
        priceService.recordPrice(sub.id, sub.serviceName, sub.cost);
      }
    } catch (_) {}
  }

  void _updateHomeWidget(List<Subscription> subs) {
    try {
      getIt<HomeWidgetService>().updateWidgetData(subs);
    } catch (_) {
      // Widget update is non-critical
    }
  }

  Future<void> loadSubscriptions() async {
    // Invalidate self to trigger rebuild
    ref.invalidateSelf();
    await future;
  }

  Future<void> addSubscription(Subscription subscription) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _addSubscription(subscription);
      final subs = await _getSubscriptions();
      _updateHomeWidget(subs);
      return subs;
    });
  }

  Future<void> updateSubscription(Subscription subscription) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _updateSubscription(subscription);
      final subs = await _getSubscriptions();
      _updateHomeWidget(subs);
      return subs;
    });
  }

  Future<void> deleteSubscription(String id) async {
    // Get subscription before deleting for analytics
    final currentSubscriptions = state.value ?? [];
    final subscription = currentSubscriptions.firstWhere(
      (sub) => sub.id == id,
      orElse: () => throw Exception("Subscription not found"),
    );

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await _deleteSubscription(id);

      // Log analytics
      final analyticsService = getIt<AnalyticsService>();
      await analyticsService.logSubscriptionDeleted(subscription.serviceName);

      final subs = await _getSubscriptions();
      _updateHomeWidget(subs);
      return subs;
    });
  }
}
