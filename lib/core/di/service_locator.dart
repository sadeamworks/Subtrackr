import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../../data/datasources/subscription_local_datasource.dart';
import '../../data/datasources/subscription_remote_datasource.dart';
import '../../data/repositories/subscription_repository_impl.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/deal_service.dart';
import '../../data/services/cancellation_helper_service.dart';
import '../../data/services/premium_service.dart';
import '../../data/services/analytics_service.dart';
import '../../data/services/home_widget_service.dart';
import '../../data/services/price_history_service.dart';
import '../../data/services/export_service.dart';
import '../../domain/repositories/subscription_repository.dart';
import '../../domain/usecases/add_subscription.dart';
import '../../domain/usecases/get_subscriptions.dart';
import '../../domain/usecases/update_subscription.dart';
import '../../domain/usecases/delete_subscription.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Initialize Hive
  await Hive.initFlutter();
  final subscriptionsBox =
      await Hive.openBox<String>(AppConstants.subscriptionsBoxName);

  // Initialize SharedPreferences
  final prefs = await SharedPreferences.getInstance();

  // Firebase (optional - app works in offline mode if not configured)
  FirebaseAuth? firebaseAuth;
  FirebaseFirestore? firestore;
  
  try {
    firebaseAuth = FirebaseAuth.instance;
    firestore = FirebaseFirestore.instance;
  } catch (e) {
    debugPrint('Firebase services not available: $e');
  }

  // Data Sources
  getIt.registerLazySingleton<SubscriptionLocalDataSource>(
    () => SubscriptionLocalDataSourceImpl(box: subscriptionsBox),
  );

  // Only register remote datasource if Firebase is available
  if (firebaseAuth != null && firestore != null) {
    getIt.registerLazySingleton<SubscriptionRemoteDataSource>(
      () => SubscriptionRemoteDataSourceImpl(
        firestore: firestore!,
        auth: firebaseAuth!,
      ),
    );
  }


  // Services
  getIt.registerLazySingleton<AuthService>(
    () => AuthService(prefs),
  );

  getIt.registerLazySingleton<NotificationService>(
    () => NotificationService(),
  );

  getIt.registerLazySingleton<DealService>(
    () => DealService(),
  );

  getIt.registerLazySingleton<CancellationHelperService>(
    () => CancellationHelperService(),
  );

  getIt.registerLazySingleton<PremiumService>(
    () => PremiumService(prefs),
  );

  getIt.registerLazySingleton<AnalyticsService>(
    () => AnalyticsService(),
  );

  getIt.registerLazySingleton<HomeWidgetService>(
    () => HomeWidgetService(),
  );

  getIt.registerLazySingleton<PriceHistoryService>(
    () => PriceHistoryService(),
  );

  getIt.registerLazySingleton<ExportService>(
    () => ExportService(),
  );

  // Repository
  getIt.registerLazySingleton<SubscriptionRepository>(
    () => SubscriptionRepositoryImpl(
      localDataSource: getIt<SubscriptionLocalDataSource>(),
      remoteDataSource: getIt.isRegistered<SubscriptionRemoteDataSource>()
          ? getIt<SubscriptionRemoteDataSource>()
          : null,
      isPremium: false, // Will be updated based on user status
    ),
  );

  // Use Cases
  getIt.registerLazySingleton<AddSubscription>(
    () => AddSubscription(getIt<SubscriptionRepository>()),
  );

  getIt.registerLazySingleton<GetSubscriptions>(
    () => GetSubscriptions(getIt<SubscriptionRepository>()),
  );

  getIt.registerLazySingleton<UpdateSubscription>(
    () => UpdateSubscription(getIt<SubscriptionRepository>()),
  );

  getIt.registerLazySingleton<DeleteSubscription>(
    () => DeleteSubscription(getIt<SubscriptionRepository>()),
  );
}
