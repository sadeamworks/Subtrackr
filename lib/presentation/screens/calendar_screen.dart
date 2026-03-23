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

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptionsAsync = ref.watch(subscriptionProvider);

    return Scaffold(
      backgroundColor: context.colors.surface,
      body: subscriptionsAsync.when(
        data: (subscriptions) {
          final active = subscriptions.where((s) => s.isActive).toList();
          active.sort((a, b) => a.renewalDate.compareTo(b.renewalDate));

          if (active.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 48,
                      color: context.colors.primary.withOpacity(0.5),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No upcoming renewals',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Add subscriptions to see your renewal calendar.',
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

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MonthlySummaryCard(subscriptions: active),
                const SizedBox(height: 28),
                _SevenDayStrip(subscriptions: active),
                const SizedBox(height: 28),
                _Timeline(subscriptions: active),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text(
            'Could not load your calendar. Please try again.',
            style: TextStyle(fontSize: 14, color: context.colors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Monthly Summary Hero Card
// ---------------------------------------------------------------------------
class _MonthlySummaryCard extends StatelessWidget {
  final List<Subscription> subscriptions;

  const _MonthlySummaryCard({required this.subscriptions});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final upcomingThisMonth = subscriptions.where((s) {
      return s.renewalDate.month == now.month && s.renewalDate.year == now.year;
    }).toList();

    final total = upcomingThisMonth.fold<double>(0, (sum, s) => sum + s.cost);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppShadows.cardShadow,
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'UPCOMING THIS MONTH',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '\$${total.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        color: context.colors.onSurface,
                        letterSpacing: -1.0,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '/ ${upcomingThisMonth.length} subs',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              bottom: -16,
              right: -16,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: context.colors.primary.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Expandable Calendar Strip (7-day <-> full month)
// ---------------------------------------------------------------------------
class _SevenDayStrip extends StatefulWidget {
  final List<Subscription> subscriptions;

  const _SevenDayStrip({required this.subscriptions});

  @override
  State<_SevenDayStrip> createState() => _SevenDayStripState();
}

class _SevenDayStripState extends State<_SevenDayStrip> {
  bool _expanded = false;

  bool _hasDueSubs(DateTime day) {
    return widget.subscriptions.any((s) =>
        s.renewalDate.year == day.year &&
        s.renewalDate.month == day.month &&
        s.renewalDate.day == day.day);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monthYearFormat = DateFormat('MMMM yyyy');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _expanded ? 'This Month' : 'Next 7 Days',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.colors.onSurface,
                  letterSpacing: -0.2,
                ),
              ),
              Row(
                children: [
                  Text(
                    monthYearFormat.format(now),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: context.colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _expanded ? Icons.view_week_rounded : Icons.calendar_month_rounded,
                        size: 18,
                        color: context.colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 250),
            crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            firstChild: _buildWeekStrip(today),
            secondChild: _buildFullMonth(today, now),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekStrip(DateTime today) {
    final dayFormat = DateFormat('E');
    final days = List.generate(7, (i) => today.add(Duration(days: i)));

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: days.map((day) {
        final isToday = day == today;
        final hasDue = _hasDueSubs(day);

        return _DayPill(
          dayName: dayFormat.format(day).substring(0, 3).toUpperCase(),
          dayNumber: day.day,
          isActive: isToday,
          hasDot: hasDue,
        );
      }).toList(),
    );
  }

  Widget _buildFullMonth(DateTime today, DateTime now) {
    final firstOfMonth = DateTime(now.year, now.month, 1);
    final lastOfMonth = DateTime(now.year, now.month + 1, 0);
    final startWeekday = firstOfMonth.weekday % 7; // Sun=0
    final totalDays = lastOfMonth.day;
    final dayNames = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];

    return Column(
      children: [
        // Day name headers
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: dayNames.map((d) => SizedBox(
            width: 40,
            child: Text(
              d,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: context.colors.onSurfaceVariant,
              ),
            ),
          )).toList(),
        ),
        const SizedBox(height: 8),
        // Calendar grid
        ...List.generate(((startWeekday + totalDays + 6) ~/ 7), (week) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (weekday) {
                final dayIndex = week * 7 + weekday - startWeekday + 1;
                if (dayIndex < 1 || dayIndex > totalDays) {
                  return const SizedBox(width: 40, height: 40);
                }
                final date = DateTime(now.year, now.month, dayIndex);
                final isToday = date.year == today.year &&
                    date.month == today.month &&
                    date.day == today.day;
                final hasDue = _hasDueSubs(date);
                final isPast = date.isBefore(today);

                return GestureDetector(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isToday ? context.colors.primary : null,
                      shape: BoxShape.circle,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$dayIndex',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                            color: isToday
                                ? context.colors.onPrimary
                                : isPast
                                    ? context.colors.onSurfaceVariant.withValues(alpha: 0.4)
                                    : context.colors.onSurface,
                          ),
                        ),
                        if (hasDue)
                          Container(
                            width: 5,
                            height: 5,
                            margin: const EdgeInsets.only(top: 2),
                            decoration: BoxDecoration(
                              color: isToday ? context.colors.onPrimary : context.colors.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          );
        }),
      ],
    );
  }
}

class _DayPill extends StatelessWidget {
  final String dayName;
  final int dayNumber;
  final bool isActive;
  final bool hasDot;

  const _DayPill({
    required this.dayName,
    required this.dayNumber,
    required this.isActive,
    required this.hasDot,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: isActive ? context.colors.primary : context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(9999),
        boxShadow: isActive ? AppShadows.cardShadow : null,
      ),
      child: Column(
        children: [
          Text(
            dayName,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
              color: isActive ? context.colors.onPrimary : context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$dayNumber',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: isActive
                  ? context.colors.onPrimary
                  : context.colors.onSurface,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: hasDot
                  ? (isActive ? context.colors.onPrimary : context.colors.primary)
                  : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Vertical Timeline
// ---------------------------------------------------------------------------
class _Timeline extends StatelessWidget {
  final List<Subscription> subscriptions;

  const _Timeline({required this.subscriptions});

  @override
  Widget build(BuildContext context) {
    if (subscriptions.isEmpty) {
      return const SizedBox.shrink();
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekEnd = today.add(const Duration(days: 7));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Timeline',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: context.colors.onSurface,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(subscriptions.length, (index) {
            final sub = subscriptions[index];
            final isLast = index == subscriptions.length - 1;
            final renewalDay = DateTime(
              sub.renewalDate.year,
              sub.renewalDate.month,
              sub.renewalDate.day,
            );
            final isFuture = renewalDay.isAfter(weekEnd) ||
                renewalDay.isAtSameMomentAs(weekEnd);

            return Opacity(
              opacity: isFuture ? 0.7 : 1.0,
              child: _TimelineItem(
                subscription: sub,
                icon: CategoryUI.icon(sub.category),
                isLast: isLast,
                useSecondaryChip: index % 2 == 0,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final Subscription subscription;
  final IconData icon;
  final bool isLast;
  final bool useSecondaryChip;

  const _TimelineItem({
    required this.subscription,
    required this.icon,
    required this.isLast,
    required this.useSecondaryChip,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, yyyy');

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline column (dot + line)
          SizedBox(
            width: 40,
            child: Column(
              children: [
                // Dot with icon
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerLowest,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: context.colors.surface,
                      width: 4,
                    ),
                  ),
                  child: Icon(
                    icon,
                    size: 14,
                    color: context.colors.primary,
                  ),
                ),
                // Vertical line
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
          // Content card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subscription.serviceName,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: context.colors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateFormat.format(subscription.renewalDate),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: useSecondaryChip
                                ? context.colors.secondaryContainer
                                : context.colors.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            subscription.category.name,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: useSecondaryChip
                                  ? context.colors.onSecondaryFixed
                                  : context.colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '\$${subscription.cost.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: context.colors.onSurface,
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
}
