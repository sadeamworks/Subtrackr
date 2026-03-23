import '../../core/utils/date_utils.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../datasources/subscription_local_datasource.dart';
import '../datasources/subscription_remote_datasource.dart';

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final SubscriptionLocalDataSource localDataSource;
  final SubscriptionRemoteDataSource? remoteDataSource;
  bool isPremium;

  SubscriptionRepositoryImpl({
    required this.localDataSource,
    this.remoteDataSource,
    this.isPremium = false,
  });

  @override
  Future<List<Subscription>> getSubscriptions() async {
    try {
      // Always get from local first (offline-first)
      final localSubscriptions = await localDataSource.getSubscriptions();

      // If premium and online, sync with remote
      if (isPremium && remoteDataSource != null) {
        try {
          final remoteSubscriptions = await remoteDataSource!.getSubscriptions();
          // Merge and sync logic here (simplified for MVP)
          return localSubscriptions;
        } catch (e) {
          // If remote fails, return local
          return localSubscriptions;
        }
      }

      return localSubscriptions;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Subscription> getSubscriptionById(String id) async {
    final subscription = await localDataSource.getSubscriptionById(id);
    if (subscription == null) {
      throw Exception('Subscription not found');
    }
    return subscription;
  }

  @override
  Future<Subscription> addSubscription(Subscription subscription) async {
    // Save locally first
    await localDataSource.addSubscription(subscription);

    // If premium and online, sync to remote
    if (isPremium && remoteDataSource != null) {
      try {
        await remoteDataSource!.addSubscription(subscription);
      } catch (e) {
        // Continue even if remote sync fails
      }
    }

    return subscription;
  }

  @override
  Future<Subscription> updateSubscription(Subscription subscription) async {
    // Update locally first
    await localDataSource.updateSubscription(subscription);

    // If premium and online, sync to remote
    if (isPremium && remoteDataSource != null) {
      try {
        await remoteDataSource!.updateSubscription(subscription);
      } catch (e) {
        // Continue even if remote sync fails
      }
    }

    return subscription;
  }

  @override
  Future<void> deleteSubscription(String id) async {
    // Delete locally first
    await localDataSource.deleteSubscription(id);

    // If premium and online, sync to remote
    if (isPremium && remoteDataSource != null) {
      try {
        await remoteDataSource!.deleteSubscription(id);
      } catch (e) {
        // Continue even if remote sync fails
      }
    }
  }

  @override
  Future<List<Subscription>> getUpcomingRenewals({int days = 7}) async {
    final subscriptions = await getSubscriptions();
    final now = DateTime.now();
    final cutoffDate = now.add(Duration(days: days));

    return subscriptions.where((sub) {
      if (!sub.isActive) return false;
      return sub.renewalDate.isAfter(now) &&
          sub.renewalDate.isBefore(cutoffDate);
    }).toList()
      ..sort((a, b) => a.renewalDate.compareTo(b.renewalDate));
  }

  @override
  Future<double> getTotalMonthlySpending() async {
    final subscriptions = await getSubscriptions();
    return subscriptions
        .where((sub) => sub.isActive)
        .fold<double>(0.0, (sum, sub) => sum + sub.monthlyCost);
  }

  @override
  Future<double> getTotalAnnualSpending() async {
    final subscriptions = await getSubscriptions();
    return subscriptions
        .where((sub) => sub.isActive)
        .fold<double>(0.0, (sum, sub) => sum + sub.annualCost);
  }

  @override
  Future<Map<String, double>> getSpendingByCategory() async {
    final subscriptions = await getSubscriptions();
    final Map<String, double> spendingByCategory = {};

    for (final sub in subscriptions) {
      if (!sub.isActive) continue;
      final categoryName = sub.category.name;
      spendingByCategory[categoryName] =
          (spendingByCategory[categoryName] ?? 0) + sub.monthlyCost;
    }

    return spendingByCategory;
  }
}
