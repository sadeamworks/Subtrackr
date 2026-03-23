import '../../domain/entities/category.dart';
import '../../domain/entities/subscription.dart';

/// Template for popular subscription services with pre-configured defaults
class ServiceTemplate {
  final String name;
  final SubscriptionCategory category;
  final String? iconUrl;
  final BillingCycle defaultBillingCycle;
  final double? typicalCost;
  final List<String> searchKeywords;

  const ServiceTemplate({
    required this.name,
    required this.category,
    this.iconUrl,
    required this.defaultBillingCycle,
    this.typicalCost,
    required this.searchKeywords,
  });
}
