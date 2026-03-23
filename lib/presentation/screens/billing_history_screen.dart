import 'dart:ui';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_extensions.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/utils/date_utils.dart' as app_date;
import '../../domain/entities/subscription.dart';

class BillingHistoryScreen extends StatelessWidget {
  final Subscription subscription;

  const BillingHistoryScreen({super.key, required this.subscription});

  @override
  Widget build(BuildContext context) {
    final entries = _generateFullHistory();
    final totalPaid = entries.fold<double>(0, (sum, e) => sum + e.amount);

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
                '${subscription.serviceName} History',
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
            ),
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
          left: 20,
          right: 20,
          bottom: 32,
        ),
        children: [
          // Summary card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppShadows.cardShadow,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TOTAL PAID',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: context.colors.onSurfaceVariant,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        CurrencyUtils.formatCurrency(totalPaid, subscription.currency),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: context.colors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'PAYMENTS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: context.colors.onSurfaceVariant,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${entries.length}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: context.colors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Upcoming
          if (subscription.renewalDate.isAfter(DateTime.now())) ...[
            Text(
              'UPCOMING',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: context.colors.onSurfaceVariant,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            _buildPaymentTile(
              context: context,
              date: subscription.renewalDate,
              amount: subscription.cost,
              isUpcoming: true,
            ),
            const SizedBox(height: 20),
          ],

          // Past payments
          Text(
            'PAST PAYMENTS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: context.colors.onSurfaceVariant,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          ...entries.map((e) => _buildPaymentTile(
            context: context,
            date: e.date,
            amount: e.amount,
            isUpcoming: false,
          )),
        ],
      ),
    );
  }

  Widget _buildPaymentTile({
    required BuildContext context,
    required DateTime date,
    required double amount,
    required bool isUpcoming,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isUpcoming
            ? context.colors.primaryContainer.withValues(alpha: 0.2)
            : context.colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: isUpcoming
            ? Border.all(color: context.colors.primary.withValues(alpha: 0.3))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isUpcoming
                  ? context.colors.primary.withValues(alpha: 0.1)
                  : context.colors.surfaceContainerHigh,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isUpcoming ? Icons.schedule_rounded : Icons.check_rounded,
              size: 18,
              color: isUpcoming ? context.colors.primary : context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  app_date.DateUtils.formatDate(date),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurface,
                  ),
                ),
                if (isUpcoming)
                  Text(
                    'In ${date.difference(DateTime.now()).inDays} days',
                    style: TextStyle(
                      fontSize: 12,
                      color: context.colors.primary,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            CurrencyUtils.formatCurrency(amount, subscription.currency),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isUpcoming ? context.colors.primary : context.colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  List<_HistoryEntry> _generateFullHistory() {
    final entries = <_HistoryEntry>[];
    final now = DateTime.now();
    DateTime date = subscription.startDate;

    // Generate entries from start date to now
    while (date.isBefore(now)) {
      entries.add(_HistoryEntry(date: date, amount: subscription.cost));

      switch (subscription.billingCycle) {
        case BillingCycle.weekly:
          date = date.add(const Duration(days: 7));
        case BillingCycle.monthly:
          date = DateTime(date.year, date.month + 1, date.day);
        case BillingCycle.quarterly:
          date = DateTime(date.year, date.month + 3, date.day);
        case BillingCycle.annual:
        case BillingCycle.yearly:
          date = DateTime(date.year + 1, date.month, date.day);
      }
    }

    // Most recent first
    return entries.reversed.toList();
  }
}

class _HistoryEntry {
  final DateTime date;
  final double amount;

  _HistoryEntry({required this.date, required this.amount});
}
