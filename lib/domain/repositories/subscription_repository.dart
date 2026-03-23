import '../entities/subscription.dart';

abstract class SubscriptionRepository {
  Future<List<Subscription>> getSubscriptions();
  Future<Subscription> getSubscriptionById(String id);
  Future<Subscription> addSubscription(Subscription subscription);
  Future<Subscription> updateSubscription(Subscription subscription);
  Future<void> deleteSubscription(String id);
  Future<List<Subscription>> getUpcomingRenewals({int days = 7});
  Future<double> getTotalMonthlySpending();
  Future<double> getTotalAnnualSpending();
  Future<Map<String, double>> getSpendingByCategory();
}
