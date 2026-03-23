import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';
import '../../domain/entities/subscription.dart';
import '../../core/utils/currency_utils.dart';

class HomeWidgetService {
  static const String _appGroupId = 'group.com.subtrackr.subtrackr';
  static const String _iOSWidgetName = 'SubTrackrWidget';
  static const String _androidWidgetName = 'SubTrackrWidgetProvider';
  bool _available = false;

  Future<void> initialize() async {
    try {
      await HomeWidget.setAppGroupId(_appGroupId);
      _available = true;
    } catch (e) {
      debugPrint('Home widget not available: $e');
    }
  }

  Future<void> updateWidgetData(List<Subscription> subscriptions) async {
    if (!_available) return;
    final active = subscriptions.where((s) => s.isActive).toList();

    // Monthly total (personal share)
    final monthlyTotal = active.fold<double>(
      0,
      (sum, s) => sum + s.personalMonthlyCost,
    );

    // Count
    final count = active.length;

    // Next renewal
    final sorted = List<Subscription>.from(active)
      ..sort((a, b) => a.renewalDate.compareTo(b.renewalDate));
    final nextRenewal = sorted.isNotEmpty ? sorted.first : null;

    // Save data for widget
    await HomeWidget.saveWidgetData('monthly_total',
        CurrencyUtils.formatCurrency(monthlyTotal, 'USD'));
    await HomeWidget.saveWidgetData('sub_count', count.toString());

    if (nextRenewal != null) {
      await HomeWidget.saveWidgetData('next_name', nextRenewal.serviceName);
      await HomeWidget.saveWidgetData('next_cost',
          CurrencyUtils.formatCurrency(nextRenewal.personalMonthlyCost, nextRenewal.currency));
      final daysUntil = nextRenewal.renewalDate.difference(DateTime.now()).inDays;
      await HomeWidget.saveWidgetData('next_days', daysUntil.toString());
    } else {
      await HomeWidget.saveWidgetData('next_name', '');
      await HomeWidget.saveWidgetData('next_cost', '');
      await HomeWidget.saveWidgetData('next_days', '');
    }

    // Top 3 subscriptions by cost
    final topSubs = List<Subscription>.from(active)
      ..sort((a, b) => b.personalMonthlyCost.compareTo(a.personalMonthlyCost));
    for (int i = 0; i < 3; i++) {
      if (i < topSubs.length) {
        await HomeWidget.saveWidgetData('top_${i}_name', topSubs[i].serviceName);
        await HomeWidget.saveWidgetData('top_${i}_cost',
            CurrencyUtils.formatCurrency(topSubs[i].personalMonthlyCost, topSubs[i].currency));
      } else {
        await HomeWidget.saveWidgetData('top_${i}_name', '');
        await HomeWidget.saveWidgetData('top_${i}_cost', '');
      }
    }

    // Trigger widget update
    await HomeWidget.updateWidget(
      iOSName: _iOSWidgetName,
      androidName: _androidWidgetName,
    );
  }
}
