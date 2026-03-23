import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_extensions.dart';
import '../../core/utils/currency_utils.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/category.dart';
import '../providers/subscription_provider.dart';

class AnnualReportScreen extends ConsumerWidget {
  const AnnualReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionsAsync = ref.watch(subscriptionProvider);

    return Scaffold(
      backgroundColor: context.colors.surface,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: AppBar(
              backgroundColor: context.colors.surface.withValues(alpha: 0.8),
              elevation: 0,
              title: Text(
                'Annual Report',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: context.colors.onSurface,
                ),
              ),
              leading: IconButton(
                icon: Icon(Icons.arrow_back, color: context.colors.onSurface),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                subscriptionsAsync.whenOrNull(
                  data: (subs) => IconButton(
                    icon: Icon(Icons.share_rounded, color: context.colors.primary),
                    onPressed: () => _shareReport(context, subs),
                  ),
                ) ?? const SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ),
      body: subscriptionsAsync.when(
        data: (subscriptions) => _buildReport(context, subscriptions),
        loading: () => Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(
          child: Text('Could not load report.', style: TextStyle(color: context.colors.onSurfaceVariant)),
        ),
      ),
    );
  }

  Widget _buildReport(BuildContext context, List<Subscription> subscriptions) {
    final active = subscriptions.where((s) => s.isActive).toList();
    final year = DateTime.now().year;
    final totalAnnual = active.fold<double>(0, (sum, s) => sum + s.personalAnnualCost);
    final totalMonthly = active.fold<double>(0, (sum, s) => sum + s.personalMonthlyCost);

    // Category breakdown
    final categorySpend = <SubscriptionCategory, double>{};
    for (final sub in active) {
      categorySpend[sub.category] = (categorySpend[sub.category] ?? 0) + sub.personalAnnualCost;
    }
    final sortedCategories = categorySpend.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Most expensive
    final sortedByCost = List<Subscription>.from(active)
      ..sort((a, b) => b.personalMonthlyCost.compareTo(a.personalMonthlyCost));

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
        left: 20,
        right: 20,
        bottom: 32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Year header
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: context.colors.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                '$year SPENDING REPORT',
                style: TextStyle(fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: context.colors.primary,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
          SizedBox(height: 24),

          // Total annual spend
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [context.colors.primary, context.colors.primaryContainer],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text(
                  'TOTAL ANNUAL SPEND',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.white70,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  CurrencyUtils.formatCurrency(totalAnnual, 'USD'),
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${CurrencyUtils.formatCurrency(totalMonthly, 'USD')}/month average',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Stats row
          Row(
            children: [
              _buildStatCard(context, 'Active', '${active.length}', Icons.subscriptions_rounded),
              const SizedBox(width: 12),
              _buildStatCard(
                context,
                'Daily Cost',
                CurrencyUtils.formatCurrency(totalAnnual / 365, 'USD'),
                Icons.today_rounded,
              ),
              const SizedBox(width: 12),
              _buildStatCard(
                context,
                'Categories',
                '${categorySpend.length}',
                Icons.category_rounded,
              ),
            ],
          ),
          SizedBox(height: 28),

          // Category breakdown
          Text(
            'BY CATEGORY',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: context.colors.onSurfaceVariant,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: 12),
          ...sortedCategories.map((entry) {
            final percentage = totalAnnual > 0 ? (entry.value / totalAnnual * 100) : 0.0;
            return _buildCategoryRow(context, entry.key, entry.value, percentage, totalAnnual);
          }),

          SizedBox(height: 28),

          // Top subscriptions
          Text(
            'TOP SUBSCRIPTIONS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: context.colors.onSurfaceVariant,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          ...sortedByCost.take(5).map((sub) => _buildTopSubRow(context, sub)),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppShadows.cardShadow,
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: context.colors.primary),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(fontSize: 18,
                fontWeight: FontWeight.w800,
                color: context.colors.onSurface,
              ),
            ),
            SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 11,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryRow(BuildContext context, SubscriptionCategory category, double amount, double percentage, double total) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    category.name[0].toUpperCase() + category.name.substring(1),
                    style: TextStyle(fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.colors.onSurface,
                    ),
                  ),
                ),
                Text(
                  CurrencyUtils.formatCurrency(amount, 'USD'),
                  style: TextStyle(fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.colors.onSurface,
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  '${percentage.toStringAsFixed(0)}%',
                  style: TextStyle(fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: total > 0 ? amount / total : 0,
                backgroundColor: context.colors.surfaceContainerHigh,
                valueColor: AlwaysStoppedAnimation<Color>(context.colors.primary),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopSubRow(BuildContext context, Subscription sub) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sub.serviceName,
                    style: TextStyle(fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: context.colors.onSurface,
                    ),
                  ),
                  Text(
                    sub.category.name,
                    style: TextStyle(fontSize: 12,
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
                  CurrencyUtils.formatCurrency(sub.personalAnnualCost, sub.currency),
                  style: TextStyle(fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: context.colors.onSurface,
                  ),
                ),
                Text(
                  '${CurrencyUtils.formatCurrency(sub.personalMonthlyCost, sub.currency)}/mo',
                  style: TextStyle(fontSize: 12,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _shareReport(BuildContext context, List<Subscription> subscriptions) {
    final active = subscriptions.where((s) => s.isActive).toList();
    final year = DateTime.now().year;
    final totalAnnual = active.fold<double>(0, (sum, s) => sum + s.personalAnnualCost);
    final totalMonthly = active.fold<double>(0, (sum, s) => sum + s.personalMonthlyCost);

    final sortedByCost = List<Subscription>.from(active)
      ..sort((a, b) => b.personalAnnualCost.compareTo(a.personalAnnualCost));

    final buffer = StringBuffer();
    buffer.writeln('📊 My $year Subscription Report');
    buffer.writeln('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    buffer.writeln('');
    buffer.writeln('💰 Total: ${CurrencyUtils.formatCurrency(totalAnnual, 'USD')}/year');
    buffer.writeln('📅 Monthly: ${CurrencyUtils.formatCurrency(totalMonthly, 'USD')}/month');
    buffer.writeln('📱 ${active.length} active subscriptions');
    buffer.writeln('');
    buffer.writeln('Top subscriptions:');
    for (final sub in sortedByCost.take(5)) {
      buffer.writeln('  • ${sub.serviceName}: ${CurrencyUtils.formatCurrency(sub.personalAnnualCost, sub.currency)}/yr');
    }
    buffer.writeln('');
    buffer.writeln('Generated by SubTrackr');

    SharePlus.instance.share(ShareParams(text: buffer.toString()));
  }
}
