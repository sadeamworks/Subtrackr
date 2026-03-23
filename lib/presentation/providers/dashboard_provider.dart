import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/service_locator.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/repositories/subscription_repository.dart';

// State class for the Dashboard
class DashboardState {
  final List<Subscription> subscriptions;
  final double monthlySpending;
  final Map<String, double> spendingByCategory;
  final List<Subscription> upcomingRenewals;
  final bool isLoading;
  final String? error;

  const DashboardState({
    this.subscriptions = const [],
    this.monthlySpending = 0,
    this.spendingByCategory = const {},
    this.upcomingRenewals = const [],
    this.isLoading = false,
    this.error,
  });

  DashboardState copyWith({
    List<Subscription>? subscriptions,
    double? monthlySpending,
    Map<String, double>? spendingByCategory,
    List<Subscription>? upcomingRenewals,
    bool? isLoading,
    String? error,
  }) {
    return DashboardState(
      subscriptions: subscriptions ?? this.subscriptions,
      monthlySpending: monthlySpending ?? this.monthlySpending,
      spendingByCategory: spendingByCategory ?? this.spendingByCategory,
      upcomingRenewals: upcomingRenewals ?? this.upcomingRenewals,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Provider definition
final dashboardProvider = NotifierProvider<DashboardNotifier, DashboardState>(DashboardNotifier.new);

// Notifier class
class DashboardNotifier extends Notifier<DashboardState> {
  late final SubscriptionRepository _repository;

  @override
  DashboardState build() {
    _repository = getIt<SubscriptionRepository>();
    // Load data immediately
    loadDashboardData();
    return const DashboardState();
  }

  Future<void> loadDashboardData() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Fetch all data in parallel
      final results = await Future.wait([
        _repository.getSubscriptions(),
        _repository.getTotalMonthlySpending(),
        _repository.getSpendingByCategory(),
        _repository.getUpcomingRenewals(days: 7),
      ]);

      final subscriptions = results[0] as List<Subscription>;
      final monthlySpending = results[1] as double;
      final spendingByCategory = results[2] as Map<String, double>;
      final upcomingRenewals = results[3] as List<Subscription>;

      state = state.copyWith(
        subscriptions: subscriptions,
        monthlySpending: monthlySpending,
        spendingByCategory: spendingByCategory,
        upcomingRenewals: upcomingRenewals,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  // Refresh method for pull-to-refresh
  Future<void> refresh() async {
    await loadDashboardData();
  }
}
