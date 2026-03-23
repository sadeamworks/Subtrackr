import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../domain/entities/subscription.dart';
import '../../core/utils/currency_utils.dart';

class ExportService {
  Future<void> exportCSV(List<Subscription> subscriptions) async {
    final buffer = StringBuffer();
    buffer.writeln('Service Name,Category,Cost,Billing Cycle,Currency,Renewal Date,Start Date,Active,Shared With,Monthly Cost,Annual Cost');

    for (final sub in subscriptions) {
      buffer.writeln(
        '"${sub.serviceName}",'
        '${sub.category.name},'
        '${sub.cost},'
        '${sub.billingCycle.name},'
        '${sub.currency},'
        '${sub.renewalDate.toIso8601String().split('T').first},'
        '${sub.startDate.toIso8601String().split('T').first},'
        '${sub.isActive},'
        '${sub.sharedWith},'
        '${sub.personalMonthlyCost.toStringAsFixed(2)},'
        '${sub.personalAnnualCost.toStringAsFixed(2)}',
      );
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/subtrackr_export.csv');
    await file.writeAsString(buffer.toString());

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'SubTrackr Subscriptions Export',
      ),
    );
  }

  Future<void> exportTextReport(List<Subscription> subscriptions) async {
    final active = subscriptions.where((s) => s.isActive).toList();
    final totalMonthly = active.fold<double>(0, (sum, s) => sum + s.personalMonthlyCost);
    final totalAnnual = active.fold<double>(0, (sum, s) => sum + s.personalAnnualCost);

    final buffer = StringBuffer();
    buffer.writeln('SubTrackr — Subscription Report');
    buffer.writeln('Generated: ${DateTime.now().toIso8601String().split('T').first}');
    buffer.writeln('════════════════════════════════════════');
    buffer.writeln('');
    buffer.writeln('Summary');
    buffer.writeln('───────');
    buffer.writeln('Active subscriptions: ${active.length}');
    buffer.writeln('Monthly total: ${CurrencyUtils.formatCurrency(totalMonthly, 'USD')}');
    buffer.writeln('Annual total: ${CurrencyUtils.formatCurrency(totalAnnual, 'USD')}');
    buffer.writeln('');
    buffer.writeln('Subscriptions');
    buffer.writeln('─────────────');

    final sorted = List<Subscription>.from(active)
      ..sort((a, b) => b.personalMonthlyCost.compareTo(a.personalMonthlyCost));

    for (final sub in sorted) {
      buffer.writeln('');
      buffer.writeln('  ${sub.serviceName}');
      buffer.writeln('    Category: ${sub.category.name}');
      buffer.writeln('    Cost: ${CurrencyUtils.formatCurrency(sub.cost, sub.currency)} / ${sub.billingCycle.name}');
      if (sub.isShared) {
        buffer.writeln('    Shared: ${sub.sharedWith} people (your share: ${CurrencyUtils.formatCurrency(sub.personalMonthlyCost, sub.currency)}/mo)');
      }
      buffer.writeln('    Renewal: ${sub.renewalDate.toIso8601String().split('T').first}');
    }

    buffer.writeln('');
    buffer.writeln('════════════════════════════════════════');
    buffer.writeln('Exported from SubTrackr');

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/subtrackr_report.txt');
    await file.writeAsString(buffer.toString());

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'SubTrackr Subscription Report',
      ),
    );
  }
}
