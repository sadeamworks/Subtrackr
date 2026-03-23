import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_extensions.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/di/service_locator.dart';
import '../../data/services/export_service.dart';
import '../providers/currency_provider.dart';
import '../providers/subscription_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import 'onboarding_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final selectedCurrency = ref.watch(currencyProvider);
    final selectedLocale = ref.watch(localeProvider);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: context.colors.surface,
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 140),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Header
              Text(
                l10n.settingsTitle,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: context.colors.onSurface,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.settingsSubtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),

              // Profile Hero Card
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: AppShadows.cardShadow,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: context.colors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.person_rounded,
                        size: 28,
                        color: context.colors.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.myAccount,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: context.colors.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.manageProfile,
                            style: TextStyle(
                              fontSize: 14,
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _showAccountSettings(context),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: context.colors.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          l10n.edit,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: context.colors.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Preferences Section
              _buildSectionLabel(context, l10n.preferences),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => _showCurrencyPicker(context, ref, selectedCurrency),
                      child: _buildSettingsRow(
                        context,
                        icon: Icons.payments_outlined,
                        title: l10n.currencySelection,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              selectedCurrency,
                              style: TextStyle(
                                fontSize: 14,
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right,
                              color: context.colors.onSurfaceVariant,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    _buildDivider(context),
                    GestureDetector(
                      onTap: () => _showLanguagePicker(context, ref, selectedLocale),
                      child: _buildSettingsRow(
                        context,
                        icon: Icons.language_outlined,
                        title: l10n.selectLanguage,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppLocales.getLocaleName(selectedLocale),
                              style: TextStyle(
                                fontSize: 14,
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right,
                              color: context.colors.onSurfaceVariant,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                    _buildDivider(context),
                    _buildSettingsRow(
                      context,
                      icon: Icons.dark_mode_outlined,
                      title: l10n.appearance,
                      trailing: Switch(
                        value: isDark,
                        onChanged: (_) {
                          ref.read(themeModeProvider.notifier).toggle();
                        },
                        activeThumbColor: context.colors.primary,
                      ),
                    ),
                    _buildDivider(context),
                    _buildSettingsRow(
                      context,
                      icon: Icons.notifications_outlined,
                      title: l10n.notifications,
                      trailing: Icon(
                        Icons.chevron_right,
                        color: context.colors.onSurfaceVariant,
                        size: 20,
                      ),
                      onTap: () => _showNotificationsSettings(context, ref),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Account & Security Section
              _buildSectionLabel(context, l10n.accountSecurity),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildSettingsRow(
                      context,
                      icon: Icons.person_outlined,
                      title: l10n.accountSettings,
                      trailing: Icon(
                        Icons.chevron_right,
                        color: context.colors.onSurfaceVariant,
                        size: 20,
                      ),
                      onTap: () => _showAccountSettings(context),
                    ),
                    _buildDivider(context),
                    _buildSettingsRow(
                      context,
                      icon: Icons.shield_outlined,
                      title: l10n.privacyData,
                      trailing: Icon(
                        Icons.chevron_right,
                        color: context.colors.onSurfaceVariant,
                        size: 20,
                      ),
                      onTap: () => _showPrivacyData(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Support Section
              _buildSectionLabel(context, l10n.support),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    _buildSettingsRow(
                      context,
                      icon: Icons.download_rounded,
                      title: l10n.exportAsCsv,
                      trailing: Icon(Icons.chevron_right, color: context.colors.onSurfaceVariant, size: 20),
                      onTap: () async {
                        final subs = ref.read(subscriptionProvider).value ?? [];
                        if (subs.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.noSubscriptionsToExport)),
                          );
                          return;
                        }
                        await getIt<ExportService>().exportCSV(subs);
                      },
                    ),
                    _buildDivider(context),
                    _buildSettingsRow(
                      context,
                      icon: Icons.description_rounded,
                      title: l10n.exportReport,
                      trailing: Icon(Icons.chevron_right, color: context.colors.onSurfaceVariant, size: 20),
                      onTap: () async {
                        final subs = ref.read(subscriptionProvider).value ?? [];
                        if (subs.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.noSubscriptionsToExport)),
                          );
                          return;
                        }
                        await getIt<ExportService>().exportTextReport(subs);
                      },
                    ),
                    _buildDivider(context),
                    _buildSettingsRow(
                      context,
                      icon: Icons.help_outline,
                      title: l10n.helpFeedback,
                      trailing: Icon(
                        Icons.chevron_right,
                        color: context.colors.onSurfaceVariant,
                        size: 20,
                      ),
                      onTap: () => _openHelpFeedback(context),
                    ),
                    _buildDivider(context),
                    _buildSettingsRow(
                      context,
                      icon: Icons.info_outline,
                      title: l10n.aboutSubtrackr,
                      trailing: Text(
                        'v2.4.0',
                        style: TextStyle(
                          fontSize: 14,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      onTap: () => _showAbout(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Sign Out Button
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => _handleSignOut(context, ref),
                  style: TextButton.styleFrom(
                    backgroundColor: context.colors.errorContainer.withValues(alpha: 0.1),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: context.colors.error.withValues(alpha: 0.2),
                      ),
                    ),
                  ),
                  child: Text(
                    l10n.signOut,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: context.colors.error,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCurrencyPicker(BuildContext context, WidgetRef ref, String current) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        builder: (context, scrollController) => SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.selectCurrency,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: context.colors.onSurface,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: AppConstants.supportedCurrencies.length,
                  itemBuilder: (context, index) {
                    final currency = AppConstants.supportedCurrencies[index];
                    final symbol = CurrencyUtils.formatCurrency(0, currency)
                        .replaceAll(RegExp(r'[\d,.]'), '')
                        .trim();
                    final name = CurrencyUtils.getCurrencyName(currency);
                    return ListTile(
                      title: Text(
                        '$currency — $name',
                        style: TextStyle(color: context.colors.onSurface),
                      ),
                      subtitle: Text(
                        symbol,
                        style: TextStyle(color: context.colors.onSurfaceVariant),
                      ),
                      trailing: current == currency
                          ? Icon(Icons.check, color: context.colors.primary)
                          : null,
                      onTap: () {
                        ref.read(currencyProvider.notifier).setCurrency(currency);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showLanguagePicker(BuildContext context, WidgetRef ref, Locale current) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        maxChildSize: 0.8,
        minChildSize: 0.4,
        builder: (context, scrollController) => SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.selectLanguage,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: context.colors.onSurface,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: AppLocales.supported.length,
                  itemBuilder: (context, index) {
                    final locale = AppLocales.supported[index];
                    final name = AppLocales.getLocaleName(locale);
                    return ListTile(
                      title: Text(
                        name,
                        style: TextStyle(color: context.colors.onSurface),
                      ),
                      trailing: current.languageCode == locale.languageCode
                          ? Icon(Icons.check, color: context.colors.primary)
                          : null,
                      onTap: () {
                        ref.read(localeProvider.notifier).setLocale(locale);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: context.colors.onSurfaceVariant,
      ),
    );
  }

  Widget _buildSettingsRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                color: context.colors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: context.colors.onSurface,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: 16,
      endIndent: 16,
      color: context.colors.surfaceVariant.withValues(alpha: 0.3),
    );
  }

  Future<void> _handleSignOut(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOut),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppConstants.isOnboardingCompletedKey, false);
      // ignore: use_build_context_synchronously
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
        (route) => false,
      );
    }
  }

  void _showAccountSettings(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.4,
        maxChildSize: 0.6,
        minChildSize: 0.3,
        builder: (context, scrollController) => SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l10n.accountSettings,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('Profile Information'),
                subtitle: const Text('Name, email, avatar'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Profile editing coming soon!')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: const Text('Change Password'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password change coming soon!')),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotificationsSettings(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Notifications',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Enable Notifications'),
              subtitle: const Text('Get reminders for renewals'),
              value: true,
              onChanged: (value) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(value ? 'Notifications enabled' : 'Notifications disabled')),
                );
              },
            ),
            const SizedBox(height: 8),
            const ListTile(
              leading: Icon(Icons.schedule),
              title: Text('Default Reminder Time'),
              subtitle: Text('3 days before renewal'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showPrivacyData(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.5,
        maxChildSize: 0.7,
        minChildSize: 0.3,
        builder: (context, scrollController) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Privacy & Data',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  'Your data is stored locally on your device using secure storage (Hive).',
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 12),
                Text(
                  'Premium users can enable cloud sync to backup data to Firebase.',
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 12),
                Text(
                  'We never sell your personal data to third parties.',
                  style: TextStyle(fontSize: 14),
                ),
                SizedBox(height: 24),
                ListTile(
                  leading: Icon(Icons.delete_outline),
                  title: Text('Clear All Data'),
                  subtitle: Text('Delete all subscriptions and preferences'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openHelpFeedback(BuildContext context) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'support@subtrackr.app',
      queryParameters: {
        'subject': 'SubTrackr Feedback',
      },
    );

    try {
      await launchUrl(emailUri);
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open email app')),
      );
    }
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'SubTrackr',
      applicationVersion: 'v2.4.0',
      applicationIcon: const Icon(Icons.subscriptions_rounded, size: 48),
      children: const [
        Text('A simple subscription tracker app'),
        SizedBox(height: 8),
        Text('Made with ❤️'),
      ],
    );
  }
}
