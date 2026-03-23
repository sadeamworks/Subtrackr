import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../../core/constants/app_constants.dart';
import '../../domain/entities/subscription.dart';
import '../../core/utils/date_utils.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  FirebaseMessaging? _firebaseMessaging;

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezones
    tz_data.initializeTimeZones();

    // Try to initialize Firebase Messaging (optional)
    try {
      _firebaseMessaging = FirebaseMessaging.instance;
    } catch (e) {
      // Firebase not configured - local notifications only
    }

    // Android notification settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS notification settings
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // macOS notification settings
    const macOSSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
      macOS: macOSSettings,
    );

    try {
      await _localNotifications.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );
      await _requestPermissions();
    } catch (e) {
      debugPrint('Failed to initialize local notifications: $e');
    }

    // Initialize FCM if available
    if (_firebaseMessaging != null) {
      try {
        await _firebaseMessaging!.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
      } catch (e) {
        debugPrint('FCM permission request failed: $e');
      }
    }

    _initialized = true;
  }

  Future<void> _requestPermissions() async {
    final androidPlugin = _localNotifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap
    // Navigate to subscription detail or dashboard
  }

  Future<void> scheduleReminder(
    Subscription subscription,
    DateTime reminderDate,
    bool isTrialReminder,
  ) async {
    final now = DateTime.now();
    if (reminderDate.isBefore(now)) return;

    final id = _generateNotificationId(subscription.id, reminderDate);
    final title = isTrialReminder
        ? '${subscription.serviceName} trial ends soon!'
        : '${subscription.serviceName} renews soon!';

    final body = isTrialReminder
        ? 'Your trial ends on ${DateUtils.formatDate(subscription.trialEndDate!)}'
        : 'Your subscription renews on ${DateUtils.formatDate(subscription.renewalDate)}';

    const androidDetails = AndroidNotificationDetails(
      AppConstants.reminderChannelId,
      AppConstants.reminderChannelName,
      channelDescription: AppConstants.reminderChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _localNotifications.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(reminderDate, tz.local),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> scheduleSubscriptionReminders(Subscription subscription) async {
    if (!subscription.isActive) return;

    // Schedule renewal reminder at user-configured days before (default 3)
    final daysBefore = subscription.reminderDaysBefore;
    final reminderDate = subscription.renewalDate.subtract(
      Duration(days: daysBefore),
    );
    if (reminderDate.isAfter(DateTime.now())) {
      await scheduleReminder(subscription, reminderDate, false);
    }

    // Also schedule a 1-day-before reminder if the user's setting is > 1
    if (daysBefore > 1) {
      final oneDayBefore = subscription.renewalDate.subtract(
        const Duration(days: 1),
      );
      if (oneDayBefore.isAfter(DateTime.now())) {
        await scheduleReminder(subscription, oneDayBefore, false);
      }
    }

    // Schedule trial end reminder if applicable
    if (subscription.trialEndDate != null &&
        subscription.trialEndDate!.isAfter(DateTime.now())) {
      final trialReminderDate = subscription.trialEndDate!.subtract(
        Duration(days: daysBefore),
      );
      if (trialReminderDate.isAfter(DateTime.now())) {
        await scheduleReminder(subscription, trialReminderDate, true);
      }
    }
  }

  Future<void> cancelReminders(String subscriptionId) async {
    // Cancel known reminder IDs for this subscription
    // We generate deterministic IDs, so we can recreate and cancel them
    await _localNotifications.cancel(id: subscriptionId.hashCode);
  }

  Future<bool> isNotificationEnabled(String subscriptionId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notif_enabled_$subscriptionId') ?? true;
  }

  Future<void> setNotificationEnabled(
    String subscriptionId,
    bool enabled,
    Subscription subscription,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notif_enabled_$subscriptionId', enabled);
    if (enabled) {
      await scheduleSubscriptionReminders(subscription);
    } else {
      await cancelReminders(subscriptionId);
    }
  }

  int _generateNotificationId(String subscriptionId, DateTime date) {
    return subscriptionId.hashCode + date.millisecondsSinceEpoch.hashCode;
  }
}
