import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'core/localization/app_localizations.dart';
import 'data/services/notification_service.dart';
import 'data/services/home_widget_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/constants/app_constants.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/providers/locale_provider.dart';
import 'presentation/screens/app_shell.dart';
import 'presentation/screens/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  await setupServiceLocator();

  final notificationService = getIt<NotificationService>();
  await notificationService.initialize();

  try {
    final homeWidgetService = getIt<HomeWidgetService>();
    await homeWidgetService.initialize();
  } catch (e) {
    debugPrint('Home widget not available on this platform: $e');
  }

  runApp(const ProviderScope(child: SubTrackrApp()));
}

Future<Widget> _getInitialScreen() async {
  final prefs = await SharedPreferences.getInstance();
  final isOnboardingCompleted =
      prefs.getBool(AppConstants.isOnboardingCompletedKey) ?? false;

  if (isOnboardingCompleted) {
    return const AppShell();
  } else {
    return const OnboardingScreen();
  }
}

class SubTrackrApp extends ConsumerWidget {
  const SubTrackrApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      title: 'Subtrackr',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: FutureBuilder<Widget>(
        future: _getInitialScreen(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return snapshot.data!;
          }
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }
}
