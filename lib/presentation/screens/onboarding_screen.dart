import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_extensions.dart';
import '../widgets/common/gradient_button.dart';
import 'app_shell.dart';
import 'quick_add_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  void _completeOnboarding(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const QuickAddScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: context.colors.surface,
      body: Stack(
        children: [
          // Background decorative gradients
          Positioned(
            top: -size.height * 0.1,
            right: -size.width * 0.1,
            child: Container(
              width: size.width * 0.5,
              height: size.height * 0.4,
              decoration: BoxDecoration(
                color: context.colors.secondaryContainer.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -size.height * 0.05,
            left: -size.width * 0.05,
            child: Container(
              width: size.width * 0.4,
              height: size.height * 0.3,
              decoration: BoxDecoration(
                color: context.colors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Main content
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: size.height - MediaQuery.of(context).padding.vertical,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 48),
                    _buildBranding(context),
                    const SizedBox(height: 24),
                    _buildIllustration(context),
                    const SizedBox(height: 24),
                    _buildMessaging(context),
                    const SizedBox(height: 24),
                    _buildFeaturePills(context),
                    const SizedBox(height: 32),
                    GradientButton(
                      label: 'Get Started',
                      icon: Icons.arrow_forward,
                      onPressed: () => _completeOnboarding(context),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: TextStyle(
                            fontSize: 14,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => _completeOnboarding(context),
                          child: Text(
                            'Log in',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: context.colors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBranding(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [context.colors.primary, context.colors.primaryContainer],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x334E45E4),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: const Icon(
            Icons.account_balance_wallet_rounded,
            color: Colors.white,
            size: 32,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Subtrackr',
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.0,
            color: context.colors.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildIllustration(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 320,
        height: 280,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -10,
              right: -10,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: context.colors.secondaryContainer.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // Card 1 - Music
            Positioned(
              top: 0,
              left: 16,
              child: _miniCard(
                context,
                icon: Icons.music_note,
                iconColor: const Color(0xFF1DB954),
                title: 'Music Pro',
                subtitle: '\$9.99/mo',
              ),
            ),
            // Card 2 - Video
            Positioned(
              top: 60,
              right: 0,
              child: Container(
                width: 192,
                height: 112,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x144E45E4),
                      blurRadius: 64,
                      offset: Offset(0, 32),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: context.colors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(Icons.subscriptions, color: context.colors.primary, size: 24),
                        ),
                        Text(
                          '\$14.99',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: context.colors.onSurface),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'DUE IN 3 DAYS',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1, color: context.colors.onSurfaceVariant),
                        ),
                        Container(width: 8, height: 8, decoration: BoxDecoration(color: context.colors.error, shape: BoxShape.circle)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Card 3 - Calendar
            Positioned(
              bottom: 8,
              left: 0,
              child: Transform.rotate(
                angle: -0.1,
                child: Container(
                  width: 160,
                  height: 96,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.colors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 48, offset: Offset(0, 24))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calendar_today, color: context.colors.tertiary, size: 16),
                          const SizedBox(width: 8),
                          Text('MARCH 24', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1.5, color: context.colors.onSurfaceVariant)),
                        ],
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('\$245', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: context.colors.onSurface)),
                          const SizedBox(width: 4),
                          Padding(
                            padding: EdgeInsets.only(bottom: 2),
                            child: Text('total spend', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: context.colors.onSurfaceVariant)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniCard(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: 176,
      height: 96,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 48, offset: Offset(0, 24))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: iconColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: context.colors.onSurface)),
                  Text(subtitle, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: context.colors.onSurfaceVariant)),
                ],
              ),
            ],
          ),
          Container(
            height: 4,
            decoration: BoxDecoration(color: context.colors.surfaceContainer, borderRadius: BorderRadius.circular(9999)),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: 0.66,
              child: Container(decoration: BoxDecoration(color: iconColor, borderRadius: BorderRadius.circular(9999))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessaging(BuildContext context) {
    return Column(
      children: [
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: TextStyle(fontFamily: 'Inter', fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.8, color: context.colors.onSurface, height: 1.1),
            children: [
              const TextSpan(text: 'Manage your bills\n'),
              TextSpan(text: 'without the stress.', style: TextStyle(color: context.colors.primary)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Track all subscriptions in one place,\nsave money, and avoid billing surprises.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: context.colors.onSurfaceVariant, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildFeaturePills(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _featurePill(context, Icons.visibility, 'UNIFIED'),
        const SizedBox(width: 12),
        _featurePill(context, Icons.savings, 'OPTIMIZED'),
        const SizedBox(width: 12),
        _featurePill(context, Icons.notifications_active, 'ALERTED'),
      ],
    );
  }

  Widget _featurePill(BuildContext context, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: context.colors.surfaceContainerLow, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          Icon(icon, color: context.colors.primary, size: 20),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: context.colors.onSurface, letterSpacing: -0.3)),
        ],
      ),
    );
  }
}
