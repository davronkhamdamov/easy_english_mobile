import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/ads/admob_service.dart';
import 'core/network/api_client.dart';
import 'core/notifications/push_notification_service.dart';
import 'design_system/design_system.dart';
import 'features/auth/data/auth_service.dart';
import 'features/auth/presentation/screens/telegram_membership_gate.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/profile/presentation/widgets/chatgpt_approval_link.dart';
import 'features/profile/presentation/widgets/chatgpt_link_dialog.dart';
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

class _EasyIeltsAppState extends State<EasyIeltsApp>
    with WidgetsBindingObserver {
  late final ThemeController _themeController;
  String? _pendingApprovalCode;
  String? _showingApprovalCode;
  bool _approvalScheduled = false;

  @override
  void initState() {
    super.initState();
    _themeController =
        widget.themeController ?? ThemeController(ThemeMode.dark);
    final binding = WidgetsBinding.instance;
    binding.addObserver(this);
    AuthService.instance.authStatus.addListener(_scheduleApproval);
    final initialUri = Uri.tryParse(
      binding.platformDispatcher.defaultRouteName,
    );
    if (initialUri != null) _receiveApprovalLink(initialUri);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AuthService.instance.authStatus.removeListener(_scheduleApproval);
    super.dispose();
  }

  @override
  Future<bool> didPushRouteInformation(
    RouteInformation routeInformation,
  ) async => _receiveApprovalLink(routeInformation.uri);

  bool _receiveApprovalLink(Uri uri) {
    if (uri.scheme != 'easyenglish' || uri.host != 'link') return false;
    final code = chatGptApprovalCode(uri);
    if (code != null && code != _showingApprovalCode) {
      _pendingApprovalCode = code;
      _scheduleApproval();
    }
    return true;
  }

  void _scheduleApproval() {
    if (_approvalScheduled ||
        _pendingApprovalCode == null ||
        _showingApprovalCode != null ||
        AuthService.instance.authStatus.value != AuthStatus.authenticated) {
      return;
    }
    _approvalScheduled = true;
    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) async {
      _approvalScheduled = false;
      if (!mounted ||
          AuthService.instance.authStatus.value != AuthStatus.authenticated) {
        return;
      }
      final context = ApiClient.navigatorKey.currentState?.overlay?.context;
      final code = _pendingApprovalCode;
      if (context == null || code == null) return;
      _pendingApprovalCode = null;
      _showingApprovalCode = code;
      await showDialog<void>(
        context: context,
        builder: (_) => ChatGptLinkDialog(initialCode: code),
      );
      if (!mounted) return;
      _showingApprovalCode = null;
      _scheduleApproval();
    });
    binding.ensureVisualUpdate();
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
            routes: {Navigator.defaultRouteName: (_) => const AuthWrapper()},
            onGenerateInitialRoutes: (_) => [
              MaterialPageRoute<void>(
                settings: const RouteSettings(name: Navigator.defaultRouteName),
                builder: (_) => const AuthWrapper(),
              ),
            ],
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
            return TelegramMembershipGate(
              consumeLoginMembership: AuthService.instance.takeLoginMembership,
              child: const DashboardScreen(),
            );
          case AuthStatus.unauthenticated:
            return const LoginScreen();
        }
      },
    );
  }
}
