import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/di/service_locator.dart';
import '../../data/services/price_history_service.dart';
import 'annual_report_screen.dart';
import '../widgets/charts/spending_trends_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_extensions.dart';
import '../../data/services/deal_service.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/subscription.dart';
import '../../core/utils/category_ui.dart';
import '../providers/subscription_provider.dart';

class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionsAsync = ref.watch(subscriptionProvider);

    return Scaffold(
      backgroundColor: context.colors.surface,
      body: subscriptionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => const Center(
          child: Text(
            'Could not load insights. Please try again.',
            style: TextStyle(fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ),
        data: (subscriptions) => _buildContent(context, subscriptions),
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<Subscription> subscriptions) {
    if (subscriptions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.insights_outlined,
                size: 48,
                color: context.colors.primary.withOpacity(0.5),
              ),
              const SizedBox(height: 16),
              Text(
                'No insights yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.colors.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add some subscriptions to see spending insights and trends.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final totalMonthly = subscriptions.fold<double>(
      0,
      (sum, sub) => sum + sub.monthlyCost,
    );

    final sorted = List<Subscription>.from(subscriptions)
      ..sort((a, b) => b.monthlyCost.compareTo(a.monthlyCost));

    final topThree = sorted.take(3).toList();

    // Find top category
    final categorySpend = <String, double>{};
    for (final sub in subscriptions) {
      final catName = sub.category.name;
      categorySpend[catName] = (categorySpend[catName] ?? 0) + sub.monthlyCost;
    }
    String topCategory = 'Entertainment';
    double topCategoryPercent = 64;
    if (categorySpend.isNotEmpty) {
      final topEntry = categorySpend.entries.reduce(
        (a, b) => a.value > b.value ? a : b,
      );
      topCategory = topEntry.key;
      topCategoryPercent =
          totalMonthly > 0 ? (topEntry.value / totalMonthly * 100) : 0;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Hero Spending
          _buildHeroSpending(context, totalMonthly),
          const SizedBox(height: 28),

          // 2. Bento Grid
          _buildBentoGrid(context, topCategory, topCategoryPercent, subscriptions),
          const SizedBox(height: 28),

          // 3. Spending Trends Chart
          SpendingTrendsChart(subscriptions: subscriptions),
          const SizedBox(height: 28),

          // 4. Major Expenses
          _buildMajorExpenses(context, topThree),
          const SizedBox(height: 28),

          // 4. Price Change Alerts
          _buildPriceChangeAlerts(context),
          const SizedBox(height: 28),

          // 5. Smart Analysis Card
          _buildSmartAnalysis(context, subscriptions),
          const SizedBox(height: 28),

          // 6. Deal Suggestions
          _buildDealSuggestions(context, subscriptions),
          const SizedBox(height: 28),

          // 6. Annual Report CTA
          _buildAnnualReportButton(context),
        ],
      ),
    );
  }

  // ---------- 1. Hero Spending ----------

  Widget _buildHeroSpending(BuildContext context, double totalMonthly) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'MONTHLY OVERVIEW',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${totalMonthly.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w800,
                color: context.colors.onSurface,
                letterSpacing: -1.0,
                height: 1.1,
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(
                '+12% vs last month',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: context.colors.primary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------- 2. Bento Grid ----------

  Widget _buildBentoGrid(
    BuildContext context,
    String topCategory,
    double topCategoryPercent,
    List<Subscription> subscriptions,
  ) {
    return Column(
      children: [
        // Spending Trends (col-span-2)
        _buildSpendingTrendsCard(context),
        const SizedBox(height: 16),
        // Two square cards side by side
        Row(
          children: [
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: _buildTopSectorCard(
                  context,
                  topCategory,
                  topCategoryPercent,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: _buildPotentialSavingsCard(context, subscriptions),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSpendingTrendsCard(BuildContext context) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
    final heights = [60.0, 90.0, 50.0, 75.0, 100.0, 85.0];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppShadows.cardShadow,
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spending Trends',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: context.colors.onSurface,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(months.length, (i) {
                final isRecent = i >= 4;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: double.infinity,
                          height: heights[i],
                          decoration: BoxDecoration(
                            color: isRecent
                                ? (i == 4
                                    ? context.colors.primaryContainer
                                    : context.colors.primary)
                                : context.colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          months[i],
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopSectorCard(
    BuildContext context,
    String topCategory,
    double percent,
  ) {
    final percentInt = percent.round();

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'TOP SECTOR',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const Spacer(),
          // Simulated donut chart
          Center(
            child: SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 72,
                    height: 72,
                    child: CircularProgressIndicator(
                      value: percent / 100,
                      strokeWidth: 7,
                      backgroundColor: context.colors.surfaceContainerHigh,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        context.colors.primary,
                      ),
                    ),
                  ),
                  Text(
                    '$percentInt%',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: context.colors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Center(
            child: Text(
              topCategory,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPotentialSavingsCard(BuildContext context, List<Subscription> subscriptions) {
    // Calculate real potential savings from annual billing switch
    final monthlySubs = subscriptions
        .where((s) => s.billingCycle == BillingCycle.monthly && s.cost > 5)
        .toList();
    // Estimate 17% savings from switching to annual
    final potentialSavings = monthlySubs.fold<double>(
      0,
      (sum, s) => sum + (s.monthlyCost * 12 * 0.17),
    );
    final savingsDisplay = potentialSavings > 0
        ? '\$${potentialSavings.toStringAsFixed(0)}'
        : '\$0';
    final hint = monthlySubs.isNotEmpty
        ? '${monthlySubs.length} could go annual'
        : 'All optimized';

    return Container(
      decoration: BoxDecoration(
        color: context.colors.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_awesome,
            size: 22,
            color: context.colors.onSecondaryFixed,
          ),
          const SizedBox(height: 8),
          Text(
            'POTENTIAL SAVINGS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.2,
              color: context.colors.onSecondaryFixedVariant,
            ),
          ),
          const Spacer(),
          Text(
            savingsDisplay,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: context.colors.primary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hint,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: context.colors.onSecondaryFixedVariant,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- 3. Major Expenses ----------

  Widget _buildMajorExpenses(
    BuildContext context,
    List<Subscription> topThree,
  ) {
    final usageLabels = [
      {'label': 'High Usage', 'color': context.colors.error},
      {'label': 'Essential', 'color': context.colors.primary},
      {'label': 'Low Usage', 'color': context.colors.outline},
    ];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'MAJOR EXPENSES',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: context.colors.onSurfaceVariant,
              ),
            ),
            Text(
              'View All',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: context.colors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(topThree.length, (i) {
          final sub = topThree[i];
          final usage = usageLabels[i % usageLabels.length];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildExpenseItem(
              context,
              subscription: sub,
              usageLabel: usage['label'] as String,
              usageColor: usage['color'] as Color,
            ),
          );
        }),
      ],
    );
  }

  Widget _buildExpenseItem(
    BuildContext context, {
    required Subscription subscription,
    required String usageLabel,
    required Color usageColor,
  }) {
    final billingText = subscription.billingCycle == BillingCycle.monthly
        ? '/month'
        : '/year';
    final icon = CategoryUI.icon(subscription.category);

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: context.colors.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subscription.serviceName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${subscription.category.name} $billingText',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${subscription.cost.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: context.colors.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: usageColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  usageLabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: usageColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- 4. Smart Analysis Card ----------

  Widget _buildSmartAnalysis(BuildContext context, List<Subscription> subscriptions) {
    // Generate dynamic insights
    final insights = <String>[];

    // Check for duplicate categories
    final categoryCount = <SubscriptionCategory, int>{};
    final categorySpend = <SubscriptionCategory, double>{};
    for (final sub in subscriptions) {
      categoryCount[sub.category] = (categoryCount[sub.category] ?? 0) + 1;
      categorySpend[sub.category] =
          (categorySpend[sub.category] ?? 0) + sub.monthlyCost;
    }

    for (final entry in categoryCount.entries) {
      if (entry.value >= 2) {
        final spend = categorySpend[entry.key]!;
        insights.add(
          'You have ${entry.value} ${entry.key.name} subscriptions '
          'costing \$${spend.toStringAsFixed(2)}/month. '
          'Consider if all are essential.',
        );
      }
    }

    // Check for expensive subscriptions
    final expensive = subscriptions.where((s) => s.monthlyCost > 20).toList();
    if (expensive.isNotEmpty) {
      final names = expensive.map((s) => s.serviceName).join(', ');
      insights.add(
        '$names ${expensive.length == 1 ? "costs" : "each cost"} over \$20/month. '
        'Check if cheaper plans are available.',
      );
    }

    // Check annual vs monthly savings
    final monthlyBilled = subscriptions
        .where((s) => s.billingCycle == BillingCycle.monthly && s.cost > 5)
        .toList();
    if (monthlyBilled.length >= 2) {
      insights.add(
        'Switching ${monthlyBilled.length} monthly subscriptions to annual '
        'billing could save 15-20% on average.',
      );
    }

    if (insights.isEmpty) {
      insights.add('Your subscription portfolio looks well-optimized!');
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                size: 20,
                color: context.colors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'SMART ANALYSIS',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...insights.map((insight) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('  ', style: TextStyle(fontSize: 14)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        insight,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: context.colors.onSurface,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  // ---------- 5. Deal Suggestions ----------

  Widget _buildDealSuggestions(BuildContext context, List<Subscription> subscriptions) {
    final dealService = getIt<DealService>();
    final allSuggestions = <MapEntry<String, DealSuggestion>>[];

    for (final sub in subscriptions) {
      final deals = dealService.getSuggestionsForSubscription(sub);
      for (final deal in deals) {
        allSuggestions.add(MapEntry(sub.serviceName, deal));
      }
    }

    if (allSuggestions.isEmpty) return const SizedBox.shrink();

    // Show max 4 suggestions
    final displayDeals = allSuggestions.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ALTERNATIVES & DEALS',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        ...displayDeals.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildDealCard(context, entry.key, entry.value),
            )),
      ],
    );
  }

  Widget _buildDealCard(BuildContext context, String forService, DealSuggestion deal) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.colors.outlineVariant.withOpacity(0.3)),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: context.colors.tertiaryContainer.withOpacity(0.3),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.swap_horiz, size: 20, color: context.colors.tertiary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deal.serviceName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  deal.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.colors.onSurfaceVariant,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (deal.link != null)
            IconButton(
              icon: Icon(Icons.open_in_new, size: 18, color: context.colors.primary),
              onPressed: () async {
                final uri = Uri.parse(deal.link!);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
            ),
        ],
      ),
    );
  }

  Widget _buildPriceChangeAlerts(BuildContext context) {
    final priceService = getIt<PriceHistoryService>();

    return FutureBuilder<List<PriceChange>>(
      future: priceService.getRecentChanges(days: 90),
      builder: (context, snapshot) {
        final changes = snapshot.data ?? [];
        if (changes.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.trending_up_rounded, size: 18, color: context.colors.error),
                const SizedBox(width: 8),
                Text(
                  'PRICE CHANGES',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...changes.take(5).map((change) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: change.isIncrease
                      ? context.colors.error.withValues(alpha: 0.08)
                      : context.colors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: change.isIncrease
                        ? context.colors.error.withValues(alpha: 0.2)
                        : context.colors.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      change.isIncrease ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                      size: 20,
                      color: change.isIncrease ? context.colors.error : context.colors.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            change.serviceName,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: context.colors.onSurface,
                            ),
                          ),
                          Text(
                            '\$${change.oldPrice.toStringAsFixed(2)} → \$${change.newPrice.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 13,
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${change.isIncrease ? '+' : ''}${change.changePercent.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: change.isIncrease ? context.colors.error : context.colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            )),
          ],
        );
      },
    );
  }

  Widget _buildAnnualReportButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AnnualReportScreen()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [context.colors.primary, context.colors.primaryContainer],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.assessment_rounded, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Annual Spending Report',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'View & share your full year breakdown',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 16),
          ],
        ),
      ),
    );
  }
}
