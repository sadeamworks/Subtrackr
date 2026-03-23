import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_extensions.dart';
import '../../core/utils/category_ui.dart';
import '../../core/utils/subscription_helpers.dart';
import '../../domain/entities/subscription.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/payment_method.dart';
import '../providers/subscription_provider.dart';
import 'app_shell.dart';

class _ServiceTemplate {
  final String name;
  final double defaultPrice;
  final BillingCycle defaultCycle;
  final SubscriptionCategory category;

  const _ServiceTemplate(this.name, this.defaultPrice, this.defaultCycle, this.category);
}

class QuickAddScreen extends ConsumerStatefulWidget {
  const QuickAddScreen({super.key});

  @override
  ConsumerState<QuickAddScreen> createState() => _QuickAddScreenState();
}

class _QuickAddScreenState extends ConsumerState<QuickAddScreen> {
  final Set<int> _selected = {};

  static const _services = [
    _ServiceTemplate('Netflix', 15.49, BillingCycle.monthly, SubscriptionCategory.streaming),
    _ServiceTemplate('Spotify', 10.99, BillingCycle.monthly, SubscriptionCategory.music),
    _ServiceTemplate('Apple Music', 10.99, BillingCycle.monthly, SubscriptionCategory.music),
    _ServiceTemplate('YouTube Premium', 13.99, BillingCycle.monthly, SubscriptionCategory.streaming),
    _ServiceTemplate('Disney+', 7.99, BillingCycle.monthly, SubscriptionCategory.streaming),
    _ServiceTemplate('Amazon Prime', 14.99, BillingCycle.monthly, SubscriptionCategory.streaming),
    _ServiceTemplate('Hulu', 7.99, BillingCycle.monthly, SubscriptionCategory.streaming),
    _ServiceTemplate('HBO Max', 15.99, BillingCycle.monthly, SubscriptionCategory.streaming),
    _ServiceTemplate('iCloud+', 2.99, BillingCycle.monthly, SubscriptionCategory.cloud),
    _ServiceTemplate('Google One', 2.99, BillingCycle.monthly, SubscriptionCategory.cloud),
    _ServiceTemplate('Dropbox', 11.99, BillingCycle.monthly, SubscriptionCategory.cloud),
    _ServiceTemplate('Microsoft 365', 9.99, BillingCycle.monthly, SubscriptionCategory.productivity),
    _ServiceTemplate('Adobe Creative Cloud', 54.99, BillingCycle.monthly, SubscriptionCategory.software),
    _ServiceTemplate('ChatGPT Plus', 20.00, BillingCycle.monthly, SubscriptionCategory.software),
    _ServiceTemplate('Claude Pro', 20.00, BillingCycle.monthly, SubscriptionCategory.software),
    _ServiceTemplate('Notion', 8.00, BillingCycle.monthly, SubscriptionCategory.productivity),
    _ServiceTemplate('Gym Membership', 49.99, BillingCycle.monthly, SubscriptionCategory.fitness),
    _ServiceTemplate('NordVPN', 12.99, BillingCycle.monthly, SubscriptionCategory.utility),
  ];

  Future<void> _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.isOnboardingCompletedKey, true);

    // Add selected subscriptions
    if (_selected.isNotEmpty) {
      final now = DateTime.now();
      const uuid = Uuid();
      for (final idx in _selected) {
        final svc = _services[idx];
        final renewalDate = SubscriptionHelpers.calculateRenewalDate(now, svc.defaultCycle);
        final sub = Subscription(
          id: uuid.v4(),
          serviceName: svc.name,
          category: svc.category,
          cost: svc.defaultPrice,
          billingCycle: svc.defaultCycle,
          startDate: now,
          renewalDate: renewalDate,
          paymentMethod: const PaymentMethod(type: 'card'),
          createdAt: now,
          updatedAt: now,
        );
        await ref.read(subscriptionProvider.notifier).addSubscription(sub);
      }
    }

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AppShell()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  Text(
                    'What do you subscribe to?',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: context.colors.onSurface,
                      letterSpacing: -0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to select — you can edit prices later',
                    style: TextStyle(
                      fontSize: 15,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _services.length,
                itemBuilder: (context, index) {
                  final svc = _services[index];
                  final isSelected = _selected.contains(index);
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selected.remove(index);
                        } else {
                          _selected.add(index);
                        }
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? CategoryUI.color(svc.category).withValues(alpha: 0.12)
                            : context.colors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? CategoryUI.color(svc.category)
                              : Colors.transparent,
                          width: 2,
                        ),
                        boxShadow: isSelected ? null : AppShadows.cardShadow,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            CategoryUI.icon(svc.category),
                            size: 28,
                            color: isSelected
                                ? CategoryUI.color(svc.category)
                                : context.colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            svc.name,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? context.colors.onSurface : context.colors.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '\$${svc.defaultPrice.toStringAsFixed(2)}/mo',
                            style: TextStyle(
                              fontSize: 10,
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _finishOnboarding,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.colors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _selected.isEmpty
                            ? 'Skip for now'
                            : 'Add ${_selected.length} subscription${_selected.length > 1 ? 's' : ''}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
