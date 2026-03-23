import 'dart:ui';
import 'package:flutter/material.dart' hide DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/di/service_locator.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_extensions.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/utils/date_utils.dart';
import '../../data/services/notification_service.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/category.dart';
import '../../core/utils/category_ui.dart';
import '../providers/subscription_provider.dart';
import 'add_subscription_screen.dart';
import 'billing_history_screen.dart';
import 'premium_screen.dart';

class SubscriptionDetailScreen extends ConsumerWidget {
  final String subscriptionId;

  const SubscriptionDetailScreen({
    super.key,
    required this.subscriptionId,
  });

  List<_BillingHistoryEntry> _generateBillingHistory(Subscription subscription) {
    final entries = <_BillingHistoryEntry>[];
    final now = DateTime.now();
    DateTime date = subscription.renewalDate;

    // Go backwards from the renewal date to generate past entries
    // If renewal is in the future, step back first
    if (date.isAfter(now)) {
      if (subscription.billingCycle == BillingCycle.monthly) {
        date = DateTime(date.year, date.month - 1, date.day);
      } else {
        date = DateTime(date.year - 1, date.month, date.day);
      }
    }

    for (int i = 0; i < 3; i++) {
      entries.add(_BillingHistoryEntry(
        date: date,
        amount: subscription.cost,
        serviceName: subscription.serviceName,
      ));
      if (subscription.billingCycle == BillingCycle.monthly) {
        date = DateTime(date.year, date.month - 1, date.day);
      } else {
        date = DateTime(date.year - 1, date.month, date.day);
      }
    }
    return entries;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionsAsync = ref.watch(subscriptionProvider);

    return subscriptionsAsync.when(
      data: (subscriptions) {
        final subscription = subscriptions.firstWhere(
          (sub) => sub.id == subscriptionId,
          orElse: () => throw Exception('Subscription not found'),
        );

        return Scaffold(
          backgroundColor: context.colors.surface,
          extendBodyBehindAppBar: true,
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(kToolbarHeight),
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: AppBar(
                  backgroundColor: context.colors.surface.withOpacity(0.8),
                  elevation: 0,
                  centerTitle: true,
                  title: Text(
                    'Subscription Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: context.colors.onSurface,
                      letterSpacing: -0.2,
                    ),
                  ),
                  leading: IconButton(
                    icon: Icon(Icons.arrow_back, color: context.colors.onSurface),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    IconButton(
                      icon: Icon(Icons.edit_outlined, color: context.colors.onSurfaceVariant),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AddSubscriptionScreen(subscription: subscription),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline, color: context.colors.error),
                      onPressed: () => _showDeleteDialog(context, ref, subscription),
                    ),
                  ],
                ),
              ),
            ),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + kToolbarHeight + 16,
              left: 20,
              right: 20,
              bottom: 32,
            ),
            child: Column(
              children: [
                // 1. Hero Section
                _buildHeroSection(context, subscription),
                const SizedBox(height: 24),

                // 2. Bento Stats Grid
                _buildBentoStatsGrid(context, subscription),
                const SizedBox(height: 16),

                // 3. Payment Method
                _buildPaymentMethodCard(context, subscription),
                const SizedBox(height: 16),

                // 4. Notification Toggle
                _buildNotificationToggle(context, subscription),
                const SizedBox(height: 24),

                // 4. Billing History
                _buildBillingHistory(context, subscription),
                const SizedBox(height: 24),

                // 5. Upgrade Button
                _buildUpgradeButton(context),
              ],
            ),
          ),
        );
      },
      loading: () => Scaffold(
        backgroundColor: context.colors.surface,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        backgroundColor: context.colors.surface,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Text(
            'Could not load subscription details.',
            style: TextStyle(fontSize: 14, color: context.colors.onSurfaceVariant),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context, Subscription subscription) {
    return Column(
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(32),
            boxShadow: AppShadows.cardShadow,
          ),
          child: Icon(
            CategoryUI.icon(subscription.category),
            size: 40,
            color: CategoryUI.color(subscription.category),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          subscription.serviceName,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: context.colors.onSurface,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: context.colors.secondaryContainer,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Text(
            subscription.category.name.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: context.colors.onSecondaryFixed,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBentoStatsGrid(BuildContext context, Subscription subscription) {
    final daysUntilRenewal = DateUtils.daysUntil(subscription.renewalDate);
    final totalThisYear = subscription.billingCycle == BillingCycle.monthly
        ? subscription.cost * 12
        : subscription.cost;
    final paymentsPerYear = subscription.billingCycle == BillingCycle.monthly ? 12 : 1;

    return Column(
      children: [
        // Monthly Price - full width
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppShadows.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MONTHLY PRICE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: context.colors.onSurfaceVariant,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    CurrencyUtils.formatCurrency(subscription.monthlyCost, subscription.currency),
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w900,
                      color: context.colors.primary,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '/mo',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (subscription.isShared) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.people_outline, size: 16, color: context.colors.onSurfaceVariant),
                    const SizedBox(width: 6),
                    Text(
                      'Your share: ${CurrencyUtils.formatCurrency(subscription.personalMonthlyCost, subscription.currency)}/mo (split ${subscription.sharedWith} ways)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Two-column row
        Row(
          children: [
            // Next Renewal
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEXT RENEWAL',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: context.colors.onSurfaceVariant,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DateUtils.formatDateShort(subscription.renewalDate),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      daysUntilRenewal >= 0
                          ? 'In $daysUntilRenewal days'
                          : '${daysUntilRenewal.abs()} days ago',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            // Total This Year
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL THIS YEAR',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: context.colors.onSurfaceVariant,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      CurrencyUtils.formatCurrency(totalThisYear, subscription.currency),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$paymentsPerYear payments',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Color? _parseHexColor(String? hex) {
    if (hex == null) return null;
    final buffer = StringBuffer();
    if (hex.length == 7) buffer.write('FF');
    buffer.write(hex.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  Widget _buildPaymentMethodCard(BuildContext context, Subscription subscription) {
    final pm = subscription.paymentMethod;
    final cardColor = _parseHexColor(subscription.cardColor);

    IconData icon;
    switch (pm.type.toLowerCase()) {
      case 'paypal':
        icon = Icons.account_balance_wallet_rounded;
        break;
      case 'apple':
      case 'apple pay':
        icon = Icons.phone_iphone_rounded;
        break;
      case 'google':
      case 'google pay':
        icon = Icons.phone_android_rounded;
        break;
      default:
        icon = Icons.credit_card_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 32,
            decoration: BoxDecoration(
              color: cardColor ?? context.colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 18,
              color: cardColor != null ? Colors.white : context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pm.displayString,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Payment method',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationToggle(BuildContext context, Subscription subscription) {
    final notificationService = getIt<NotificationService>();

    return FutureBuilder<bool>(
      future: notificationService.isNotificationEnabled(subscription.id),
      builder: (context, snapshot) {
        final enabled = snapshot.data ?? true;

        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: context.colors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    color: context.colors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notify before renewal',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: context.colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        enabled ? 'Reminder ${subscription.reminderDaysBefore} ${subscription.reminderDaysBefore == 1 ? "day" : "days"} before renewal' : 'Reminders disabled',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                StatefulBuilder(
                  builder: (context, setToggleState) {
                    return Switch(
                      value: enabled,
                      onChanged: (value) async {
                        await notificationService.setNotificationEnabled(
                          subscription.id,
                          value,
                          subscription,
                        );
                        setToggleState(() {});
                        // Force rebuild the FutureBuilder
                        (context as Element).markNeedsBuild();
                      },
                      activeColor: context.colors.primary,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBillingHistory(BuildContext context, Subscription subscription) {
    final entries = _generateBillingHistory(subscription);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Billing History',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: context.colors.onSurface,
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BillingHistoryScreen(subscription: subscription),
                  ),
                );
              },
              child: Text(
                'VIEW ALL',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: context.colors.primary,
                  letterSpacing: 0.8,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...entries.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final isFirst = index == 0;
          final isLast = index == entries.length - 1;

          return _buildTimelineItem(
            context,
            item: item,
            isFirst: isFirst,
            isLast: isLast,
            currency: subscription.currency,
          );
        }),
      ],
    );
  }

  Widget _buildTimelineItem(
    BuildContext context, {
    required _BillingHistoryEntry item,
    required bool isFirst,
    required bool isLast,
    required String currency,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline column
          SizedBox(
            width: 32,
            child: Column(
              children: [
                // Dot
                Container(
                  width: isFirst ? 16 : 10,
                  height: isFirst ? 16 : 10,
                  decoration: BoxDecoration(
                    color: isFirst ? context.colors.primary : context.colors.surfaceContainerHighest,
                    shape: BoxShape.circle,
                    border: isFirst
                        ? Border.all(
                            color: context.colors.primaryContainer.withOpacity(0.2),
                            width: 3,
                          )
                        : null,
                  ),
                ),
                // Connecting line
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: context.colors.surfaceContainerHighest,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Content
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isFirst ? context.colors.surfaceContainerLowest : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                boxShadow: isFirst ? AppShadows.cardShadow : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.serviceName,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: isFirst ? FontWeight.w600 : FontWeight.w500,
                          color: isFirst ? context.colors.onSurface : context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateUtils.formatDate(item.date),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    CurrencyUtils.formatCurrency(item.amount, currency),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isFirst ? FontWeight.w700 : FontWeight.w500,
                      color: isFirst ? context.colors.onSurface : context.colors.onSurfaceVariant,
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

  Widget _buildUpgradeButton(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [context.colors.primary, context.colors.primaryContainer],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PremiumScreen()),
            );
          },
          borderRadius: BorderRadius.circular(9999),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text(
                'UPGRADE SUBSCRIPTION',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: context.colors.onPrimary,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref, Subscription subscription) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Subscription'),
        content: Text('Are you sure you want to delete ${subscription.serviceName}?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: context.colors.surfaceContainerLowest,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: context.colors.onSurfaceVariant),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              await ref
                  .read(subscriptionProvider.notifier)
                  .deleteSubscription(subscription.id);
              if (context.mounted) {
                Navigator.pop(context); // Go back to list
              }
            },
            child: Text(
              'Delete',
              style: TextStyle(color: context.colors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _BillingHistoryEntry {
  final DateTime date;
  final double amount;
  final String serviceName;

  _BillingHistoryEntry({
    required this.date,
    required this.amount,
    required this.serviceName,
  });
}
