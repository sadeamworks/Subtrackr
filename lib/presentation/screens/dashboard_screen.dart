import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_extensions.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/category.dart';
import '../../core/utils/category_ui.dart';
import '../providers/subscription_provider.dart';
import 'subscription_detail_screen.dart';

class _SearchNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String value) => state = value;
}

class _CategoryFilterNotifier extends Notifier<SubscriptionCategory?> {
  @override
  SubscriptionCategory? build() => null;
  void set(SubscriptionCategory? value) => state = value;
}

final _searchQueryProvider =
    NotifierProvider<_SearchNotifier, String>(_SearchNotifier.new);
final _selectedCategoryProvider =
    NotifierProvider<_CategoryFilterNotifier, SubscriptionCategory?>(
        _CategoryFilterNotifier.new);

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionsAsync = ref.watch(subscriptionProvider);

    return Scaffold(
      backgroundColor: context.colors.surface,
      body: subscriptionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 48, color: context.colors.error),
              const SizedBox(height: 16),
              Text(
                'Something went wrong',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Could not load your subscriptions. Please try again.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  color: context.colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => ref.invalidate(subscriptionProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (subscriptions) => _buildContent(context, ref, subscriptions),
      ),
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref, List<Subscription> subscriptions) {
    final activeSubscriptions =
        subscriptions.where((s) => s.isActive).toList();
    final monthlyTotal =
        activeSubscriptions.fold<double>(0, (sum, s) => sum + s.personalMonthlyCost);

    // Sort by renewal date to find next due
    final sortedByRenewal = List<Subscription>.from(activeSubscriptions)
      ..sort((a, b) => a.renewalDate.compareTo(b.renewalDate));
    final nextDue = sortedByRenewal.isNotEmpty ? sortedByRenewal.first : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          // Hero Section
          _buildHeroSection(context, monthlyTotal),
          // Trial Expiry Warnings
          _buildTrialWarnings(context, activeSubscriptions),
          const SizedBox(height: 40),
          // Bento Quick Insights
          _buildBentoInsights(context, nextDue, activeSubscriptions.length),
          const SizedBox(height: 40),
          // Subscription List
          _buildSubscriptionList(context, ref, subscriptions),
        ],
      ),
    );
  }

  Widget _buildTrialWarnings(BuildContext context, List<Subscription> subscriptions) {
    final trialing = subscriptions.where((s) => s.hasActiveTrial).toList();
    if (trialing.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 20),
      child: Column(
        children: trialing.map((sub) {
          final daysLeft = sub.trialEndDate!.difference(DateTime.now()).inDays;
          final urgent = daysLeft <= 3;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: urgent
                  ? context.colors.error.withValues(alpha: 0.1)
                  : Colors.orange.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: urgent
                    ? context.colors.error.withValues(alpha: 0.3)
                    : Colors.orange.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  urgent ? Icons.warning_amber_rounded : Icons.timer_outlined,
                  size: 20,
                  color: urgent ? context.colors.error : Colors.orange,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: sub.serviceName,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: context.colors.onSurface,
                          ),
                        ),
                        TextSpan(
                          text: daysLeft == 0
                              ? ' trial ends today!'
                              : daysLeft == 1
                                  ? ' trial ends tomorrow!'
                                  : ' trial ends in $daysLeft days',
                          style: TextStyle(
                            fontSize: 13,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context, double monthlyTotal) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MONTHLY COMMITMENT',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: context.colors.onSurfaceVariant,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '\$${monthlyTotal.toStringAsFixed(2)}',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 56,
              fontWeight: FontWeight.w900,
              color: context.colors.onSurface,
              letterSpacing: -1.5,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: context.colors.secondaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.trending_up,
                  size: 16,
                  color: context.colors.onSecondaryFixed,
                ),
                const SizedBox(width: 6),
                Text(
                  'You\'re spending \$${monthlyTotal.toStringAsFixed(0)}/month',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSecondaryFixed,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBentoInsights(
      BuildContext context, Subscription? nextDue, int activeCount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          // Next Due card
          Expanded(
            child: Container(
              height: 128,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'NEXT DUE',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: context.colors.onSurfaceVariant,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nextDue?.serviceName ?? '--',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: context.colors.onSurface,
                          letterSpacing: -0.2,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        nextDue != null
                            ? DateFormat('MMM d').format(nextDue.renewalDate)
                            : '--',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Active count card
          Expanded(
            child: Container(
              height: 128,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ACTIVE',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: context.colors.onSurfaceVariant,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    '$activeCount',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      color: context.colors.onSurface,
                      letterSpacing: -1.0,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionList(
      BuildContext context, WidgetRef ref, List<Subscription> subscriptions) {
    final searchQuery = ref.watch(_searchQueryProvider);
    final selectedCategory = ref.watch(_selectedCategoryProvider);

    // Apply filters
    var filtered = subscriptions;
    if (searchQuery.isNotEmpty) {
      filtered = filtered
          .where((s) =>
              s.serviceName.toLowerCase().contains(searchQuery.toLowerCase()))
          .toList();
    }
    if (selectedCategory != null) {
      filtered =
          filtered.where((s) => s.category == selectedCategory).toList();
    }

    // Get unique categories from existing subscriptions for filter chips
    final categories = subscriptions.map((s) => s.category).toSet().toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          // Header row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Portfolio',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: context.colors.onSurface,
                  letterSpacing: -0.3,
                ),
              ),
              if (subscriptions.isNotEmpty)
                TextButton(
                  onPressed: () {
                    // Manage action
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'MANAGE',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: context.colors.primary,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
            ],
          ),
          if (subscriptions.length > 3) ...[
            const SizedBox(height: 12),
            // Search bar
            TextField(
              onChanged: (value) =>
                  ref.read(_searchQueryProvider.notifier).set(value),
              decoration: InputDecoration(
                hintText: 'Search subscriptions...',
                prefixIcon: const Icon(Icons.search, size: 20),
                filled: true,
                fillColor: context.colors.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                isDense: true,
              ),
              style: const TextStyle(fontSize: 14),
            ),
            if (categories.length > 1) ...[
              const SizedBox(height: 12),
              // Category filter chips
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildFilterChip(
                      context,
                      ref,
                      label: 'All',
                      isSelected: selectedCategory == null,
                      onTap: () => ref
                          .read(_selectedCategoryProvider.notifier)
                          .set(null),
                    ),
                    ...categories.map((cat) => Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: _buildFilterChip(
                            context,
                            ref,
                            label: cat.name[0].toUpperCase() +
                                cat.name.substring(1),
                            isSelected: selectedCategory == cat,
                            onTap: () => ref
                                .read(_selectedCategoryProvider.notifier)
                                .set(cat),
                          ),
                        )),
                  ],
                ),
              ),
            ],
          ],
          const SizedBox(height: 16),
          if (subscriptions.isEmpty)
            _buildEmptyState(context)
          else if (filtered.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Text(
                'No subscriptions match your search.',
                style: TextStyle(
                  fontSize: 14,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            )
          else
            // Subscription cards
            ...filtered.map(
              (sub) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildSubscriptionCard(context, sub),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? context.colors.primary : context.colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? context.colors.onPrimary : context.colors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: context.colors.outlineVariant.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.subscriptions_outlined,
            size: 48,
            color: context.colors.primary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No subscriptions yet',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.colors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to add your first subscription and start tracking your spending.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  String _billingCycleLabel(BillingCycle cycle) {
    switch (cycle) {
      case BillingCycle.weekly:
        return 'WEEKLY';
      case BillingCycle.monthly:
        return 'MONTHLY';
      case BillingCycle.quarterly:
        return 'QUARTERLY';
      case BillingCycle.annual:
      case BillingCycle.yearly:
        return 'ANNUAL';
    }
  }

  Widget _buildSubscriptionCard(BuildContext context, Subscription sub) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                SubscriptionDetailScreen(subscriptionId: sub.id),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppShadows.cardShadow,
        ),
        child: Row(
          children: [
            // Icon container
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: CategoryUI.color(sub.category).withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Icon(
                  CategoryUI.icon(sub.category),
                  size: 24,
                  color: CategoryUI.color(sub.category),
                ),
              ),
            ),
            const SizedBox(width: 14),
            // Name + due date
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sub.serviceName,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: context.colors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        'Due on ${DateFormat('MMM d').format(sub.renewalDate)}',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      if (sub.isShared) ...[
                        const SizedBox(width: 8),
                        Icon(Icons.people_outline, size: 14, color: context.colors.onSurfaceVariant),
                        const SizedBox(width: 2),
                        Text(
                          '${sub.sharedWith}',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // Price + billing cycle
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${sub.cost.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: context.colors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                if (sub.hasActiveTrial)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'TRIAL',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Colors.orange.shade700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  )
                else
                  Text(
                    _billingCycleLabel(sub.billingCycle),
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: context.colors.onSurfaceVariant,
                      letterSpacing: 1.0,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

}
