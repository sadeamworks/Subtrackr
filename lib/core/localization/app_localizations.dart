import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'en.dart';
import 'ar.dart';
import 'de.dart';
import 'zh.dart';
import 'es.dart';
import 'fr.dart';
import 'hi.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': en,
    'ar': ar,
    'de': de,
    'zh': zh,
    'es': es,
    'fr': fr,
    'hi': hi,
  };

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static final List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('ar'),
    Locale('de'),
    Locale('zh'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  // Generic getter
  String get(String key) {
    return _localizedValues[locale.languageCode]?[key] ??
        _localizedValues['en']?[key] ??
        key;
  }

  // Common
  String get appName => get('app_name');
  String get ok => get('ok');
  String get cancel => get('cancel');
  String get save => get('save');
  String get delete => get('delete');
  String get edit => get('edit');
  String get back => get('back');
  String get next => get('next');
  String get done => get('done');
  String get loading => get('loading');
  String get error => get('error');
  String get retry => get('retry');

  // Bottom Nav
  String get navHome => get('nav_home');
  String get navCalendar => get('nav_calendar');
  String get navInsights => get('nav_insights');
  String get navSettings => get('nav_settings');

  // Dashboard
  String get dashboardTitle => get('dashboard_title');
  String get dashboardSubtitle => get('dashboard_subtitle');
  String get monthlySpending => get('monthly_spending');
  String get yearlySpending => get('yearly_spending');
  String get activeSubscriptions => get('active_subscriptions');
  String get upcoming => get('upcoming');
  String get noSubscriptions => get('no_subscriptions');
  String get addFirstSubscription => get('add_first_subscription');
  String get quickAdd => get('quick_add');

  // Calendar
  String get calendarTitle => get('calendar_title');
  String get today => get('today');
  String get renewals => get('renewals');
  String get noUpcomingRenewals => get('no_upcoming_renewals');

  // Insights
  String get insightsTitle => get('insights_title');
  String get insightsSubtitle => get('insights_subtitle');
  String get spendingTrends => get('spending_trends');
  String get categoryBreakdown => get('category_breakdown');
  String get topServices => get('top_services');
  String get avgMonthlySpend => get('avg_monthly_spend');
  String get projectedAnnual => get('projected_annual');

  // Settings
  String get settingsTitle => get('settings_title');
  String get settingsSubtitle => get('settings_subtitle');
  String get myAccount => get('my_account');
  String get manageProfile => get('manage_profile');
  String get preferences => get('preferences');
  String get currencySelection => get('currency_selection');
  String get appearance => get('appearance');
  String get notifications => get('notifications');
  String get accountSecurity => get('account_security');
  String get accountSettings => get('account_settings');
  String get privacyData => get('privacy_data');
  String get support => get('support');
  String get exportAsCsv => get('export_as_csv');
  String get exportReport => get('export_report');
  String get helpFeedback => get('help_feedback');
  String get aboutSubtrackr => get('about_subtrackr');
  String get signOut => get('sign_out');
  String get selectCurrency => get('select_currency');
  String get selectLanguage => get('select_language');

  // Add/Edit Subscription
  String get addSubscription => get('add_subscription');
  String get editSubscription => get('edit_subscription');
  String get serviceName => get('service_name');
  String get searchServices => get('search_services');
  String get cost => get('cost');
  String get billingCycle => get('billing_cycle');
  String get category => get('category');
  String get paymentMethod => get('payment_method');
  String get startDate => get('start_date');
  String get renewalDate => get('renewal_date');
  String get trialPeriod => get('trial_period');
  String get trialEndDate => get('trial_end_date');
  String get hasTrial => get('has_trial');
  String get reminder => get('reminder');
  String get reminderDays => get('reminder_days');
  String get daysBefore => get('days_before');
  String get notes => get('notes');
  String get cardColor => get('card_color');
  String get addCard => get('add_card');
  String get cardName => get('card_name');
  String setCardColor(String color) => get('set_card_color').replaceAll('{color}', color);

  // Billing Cycles
  String get cycleWeekly => get('cycle_weekly');
  String get cycleMonthly => get('cycle_monthly');
  String get cycleQuarterly => get('cycle_quarterly');
  String get cycleYearly => get('cycle_yearly');

  // Categories
  String get catEntertainment => get('cat_entertainment');
  String get catProductivity => get('cat_productivity');
  String get catHealth => get('cat_health');
  String get catFinance => get('cat_finance');
  String get catEducation => get('cat_education');
  String get catShopping => get('cat_shopping');
  String get catGaming => get('cat_gaming');
  String get catNews => get('cat_news');
  String get catCloud => get('cat_cloud');
  String get catWork => get('cat_work');
  String get catSecurity => get('cat_security');
  String get catDating => get('cat_dating');
  String get catTransport => get('cat_transport');
  String get catOther => get('cat_other');

  // Subscription Details
  String get subscriptionDetails => get('subscription_details');
  String get personalShare => get('personal_share');
  String get active => get('active');
  String get inactive => get('inactive');
  String get trial => get('trial');
  String get renewsOn => get('renews_on');
  String get trialEndsOn => get('trial_ends_on');
  String get startedOn => get('started_on');
  String get personalMonthly => get('personal_monthly');
  String get personalAnnual => get('personal_annual');
  String get nextPayment => get('next_payment');
  String get inDays => get('in_days');
  String get tomorrow => get('tomorrow');
  String get todayLabel => get('today_label');
  String get enableNotifications => get('enable_notifications');
  String get notifyMeBefore => get('notify_me_before');
  String get days => get('days');
  String get deleteSubscription => get('delete_subscription');
  String get deleteSubscriptionConfirm => get('delete_subscription_confirm');
  String get deleteWarning => get('delete_warning');

  // Premium
  String get premiumTitle => get('premium_title');
  String get premiumSubtitle => get('premium_subtitle');
  String get upgradeToPremium => get('upgrade_to_premium');
  String get premiumFeatures => get('premium_features');
  String get unlimitedSubscriptions => get('unlimited_subscriptions');
  String get cloudSync => get('cloud_sync');
  String get advancedAnalytics => get('advanced_analytics');
  String get familySharing => get('get_family_sharing');
  String get prioritySupport => get('priority_support');
  String get subscribeMonthly => get('subscribe_monthly');
  String get subscribeYearly => get('subscribe_yearly');
  String get savePercent => get('save_percent');
  String get restorePurchase => get('restore_purchase');

  // Onboarding
  String get onboardingTitle1 => get('onboarding_title_1');
  String get onboardingSubtitle1 => get('onboarding_subtitle_1');
  String get onboardingTitle2 => get('onboarding_title_2');
  String get onboardingSubtitle2 => get('onboarding_subtitle_2');
  String get onboardingTitle3 => get('onboarding_title_3');
  String get onboardingSubtitle3 => get('onboarding_subtitle_3');
  String get getStarted => get('get_started');

  // Errors
  String get errorLoading => get('error_loading');
  String get errorSaving => get('error_saving');
  String get noSubscriptionsToExport => get('no_subscriptions_to_export');

  // Languages
  String get languageEnglish => get('language_english');
  String get languageArabic => get('language_arabic');
  String get languageGerman => get('language_german');
  String get languageChinese => get('language_chinese');
  String get languageSpanish => get('language_spanish');
  String get languageFrench => get('language_french');
  String get languageHindi => get('language_hindi');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar', 'de', 'zh', 'es', 'fr', 'hi'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

// Supported locales
class AppLocales {
  static const english = Locale('en');
  static const arabic = Locale('ar');
  static const german = Locale('de');
  static const chinese = Locale('zh');
  static const spanish = Locale('es');
  static const french = Locale('fr');
  static const hindi = Locale('hi');

  static const List<Locale> supported = [
    english,
    arabic,
    german,
    chinese,
    spanish,
    french,
    hindi,
  ];

  static String getLocaleName(Locale locale) {
    switch (locale.languageCode) {
      case 'en':
        return 'English';
      case 'ar':
        return 'العربية';
      case 'de':
        return 'Deutsch';
      case 'zh':
        return '中文';
      case 'es':
        return 'Español';
      case 'fr':
        return 'Français';
      case 'hi':
        return 'हिन्दी';
      default:
        return 'English';
    }
  }
}
