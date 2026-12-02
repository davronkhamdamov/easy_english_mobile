import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/ads/admob_service.dart';
import 'core/network/api_client.dart';
import 'core/notifications/push_notification_service.dart';
import 'design_system/design_system.dart';
import 'features/auth/data/auth_service.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final initialMode = await ThemeController.loadThemeMode();
  final initialPalette = await ThemeController.loadPalette();
  final themeController = ThemeController(initialMode, initialPalette);

  // Initialize Google Mobile Ads SDK for real ad monetization
  AdMobService.initialize().catchError((e) {
    debugPrint('AdMobService init error: $e');
  });

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Initialize push notifications asynchronously so UI mounts immediately
    PushNotificationService()
        .initialize(userId: AuthService().currentUser?.id)
        .catchError((e) {
          debugPrint('PushNotificationService init error: $e');
        });
  } catch (e) {
    debugPrint('Firebase.initializeApp warning: $e');
  }
  runApp(EasyIeltsApp(themeController: themeController));
}

class EasyIeltsApp extends StatefulWidget {
  final ThemeController? themeController;

  const EasyIeltsApp({super.key, this.themeController});

  @override
  State<EasyIeltsApp> createState() => _EasyIeltsAppState();
}

class _EasyIeltsAppState extends State<EasyIeltsApp> {
  late final ThemeController _themeController;

  @override
  void initState() {
    super.initState();
    _themeController =
        widget.themeController ?? ThemeController(ThemeMode.dark);
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      themeController: _themeController,
      child: ListenableBuilder(
        listenable: _themeController,
        builder: (context, child) {
          return MaterialApp(
            navigatorKey: ApiClient.navigatorKey,
            title: 'Easy IELTS',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightThemeFor(_themeController.palette),
            darkTheme: AppTheme.darkThemeFor(_themeController.palette),
            themeMode: _themeController.themeMode,
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

/// Automatically checks whether user session is active on app launch
/// and reactively transitions between DashboardScreen and LoginScreen on auth state changes.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    AuthService.instance.checkAuth();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AuthStatus>(
      valueListenable: AuthService.instance.authStatus,
      builder: (context, status, child) {
        switch (status) {
          case AuthStatus.initial:
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            );
          case AuthStatus.authenticated:
            return const DashboardScreen();
          case AuthStatus.unauthenticated:
            return const LoginScreen();
        }
      },
    );
  }
}
