class AppConstants {
  // Free tier limits
  static const int freeTierMaxSubscriptions = 10;

  // Premium pricing
  static const double premiumMonthlyPrice = 4.99;
  static const double premiumAnnualPrice = 29.99;

  // Reminder defaults
  static const List<int> defaultReminderDays = [7, 3, 1];

  // Supported currencies (grouped by region)
  static const List<String> supportedCurrencies = [
    // Major / Global
    'USD', 'EUR', 'GBP', 'JPY', 'CHF',
    // North America
    'CAD', 'MXN',
    // Oceania
    'AUD', 'NZD',
    // Europe (non-EUR)
    'SEK', 'NOK', 'DKK', 'PLN', 'CZK', 'HUF', 'RON', 'BGN', 'HRK', 'ISK', 'RUB', 'UAH', 'TRY',
    // Asia
    'CNY', 'HKD', 'TWD', 'KRW', 'SGD', 'MYR', 'THB', 'IDR', 'PHP', 'VND', 'INR', 'PKR', 'BDT', 'LKR', 'NPR',
    // Middle East
    'AED', 'SAR', 'QAR', 'KWD', 'BHD', 'OMR', 'JOD', 'ILS', 'EGP',
    // Africa
    'ZAR', 'NGN', 'KES', 'GHS', 'MAD', 'TND', 'XOF', 'XAF',
    // South America
    'BRL', 'ARS', 'CLP', 'COP', 'PEN', 'UYU',
    // Caribbean
    'JMD', 'TTD',
  ];

  // Notification channels
  static const String reminderChannelId = 'subscription_reminders';
  static const String reminderChannelName = 'Subscription Reminders';
  static const String reminderChannelDescription =
      'Notifications for subscription renewals and trial expirations';

  // Hive box names
  static const String subscriptionsBoxName = 'subscriptions';
  static const String remindersBoxName = 'reminders';
  static const String userPreferencesBoxName = 'user_preferences';

  // Shared preferences keys
  static const String isOnboardingCompletedKey = 'is_onboarding_completed';
  static const String isPremiumKey = 'is_premium';
  static const String selectedCurrencyKey = 'selected_currency';
  static const String notificationEnabledKey = 'notifications_enabled';
  static const String reminderDaysKey = 'reminder_days';
  static const String themeModeKey = 'theme_mode';
}
