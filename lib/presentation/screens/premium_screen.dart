import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_constants.dart';
import '../../core/di/service_locator.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_extensions.dart';
import '../../core/utils/currency_utils.dart';
import '../../data/services/premium_service.dart';
import '../../data/repositories/subscription_repository_impl.dart';
import '../../domain/repositories/subscription_repository.dart';

class PremiumScreen extends ConsumerStatefulWidget {
  const PremiumScreen({super.key});

  @override
  ConsumerState<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends ConsumerState<PremiumScreen> {
  final _premiumService = getIt<PremiumService>();
  bool _purchasing = false;
  StreamSubscription? _purchaseSubscription;

  @override
  void initState() {
    super.initState();
    _purchaseSubscription = _premiumService.purchaseStream.listen((purchases) {
      for (final purchase in purchases) {
        _premiumService.handlePurchaseUpdate(purchase).then((_) {
          if (mounted) {
            _onPremiumActivated();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _purchaseSubscription?.cancel();
    super.dispose();
  }

  void _onPremiumActivated() {
    if (_premiumService.isPremium) {
      // Update the repository to enable cloud sync
      final repo = getIt<SubscriptionRepository>();
      if (repo is SubscriptionRepositoryImpl) {
        repo.isPremium = true;
      }

      setState(() => _purchasing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Premium activated! Cloud sync is now enabled.')),
      );
    }
  }

  Future<void> _purchase(String productId) async {
    setState(() => _purchasing = true);
    final success = await _premiumService.purchasePremium(productId);
    if (!success && mounted) {
      setState(() => _purchasing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Purchase could not be started. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPremium = _premiumService.isPremium;

    return Scaffold(
      backgroundColor: context.colors.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Premium',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Hero
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [context.colors.primary, context.colors.primaryContainer],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isPremium ? Icons.verified : Icons.star_rounded,
                      size: 36,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isPremium ? 'You\'re Premium!' : 'SubTrackr Premium',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isPremium
                        ? 'Cloud sync is active across your devices'
                        : 'Unlock cloud sync and advanced features',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Features
            _buildFeature(Icons.cloud_sync_rounded, 'Cloud Sync', 'Your subscriptions sync across all your devices automatically'),
            _buildFeature(Icons.all_inclusive_rounded, 'Unlimited Tracking', 'No limits on how many subscriptions you can track'),
            _buildFeature(Icons.insights_rounded, 'Advanced Analytics', 'Detailed spending trends, predictions, and reports'),
            _buildFeature(Icons.share_rounded, 'Annual Reports', 'Generate and share annual spending summaries'),

            const SizedBox(height: 32),

            // Pricing
            if (!isPremium) ...[
              _buildPricingCard(
                'Monthly',
                AppConstants.premiumMonthlyPrice,
                'premium_monthly',
                false,
              ),
              const SizedBox(height: 12),
              _buildPricingCard(
                'Annual',
                AppConstants.premiumAnnualPrice,
                'premium_annual',
                true,
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () async {
                  await _premiumService.initialize();
                  if (mounted && _premiumService.isPremium) {
                    _onPremiumActivated();
                  }
                },
                child: Text(
                  'Restore Purchases',
                  style: TextStyle(
                    color: context.colors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFeature(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: context.colors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: context.colors.primary, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: context.colors.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13,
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

  Widget _buildPricingCard(String label, double price, String productId, bool recommended) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: recommended ? context.colors.primaryContainer.withValues(alpha: 0.3) : context.colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: recommended ? Border.all(color: context.colors.primary, width: 2) : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: context.colors.onSurface,
                      ),
                    ),
                    if (recommended) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: context.colors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'SAVE ${((1 - (AppConstants.premiumAnnualPrice / (AppConstants.premiumMonthlyPrice * 12))) * 100).toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  CurrencyUtils.formatCurrency(price, 'USD'),
                  style: TextStyle(
                    fontSize: 14,
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _purchasing ? null : () => _purchase(productId),
            style: ElevatedButton.styleFrom(
              backgroundColor: context.colors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: _purchasing
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text('Subscribe', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
