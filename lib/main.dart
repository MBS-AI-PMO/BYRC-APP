import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/services/app_state_service.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/content_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/splash_provider.dart';
import 'views/splash_screen.dart';
import 'views/onboarding_screen.dart';
import 'views/internet_access_view.dart';
import 'views/auth/sign_in_view.dart';
import 'views/main/main_view.dart';
import 'utils/app_colors.dart';
import 'utils/app_buttons.dart';
import 'utils/network_helper.dart';
import 'services/recaptcha_v3_service.dart';
import 'widgets/recaptcha_host.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppStateService.instance.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SplashProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()..init()),
        ChangeNotifierProvider(create: (_) => ContentProvider()),
        ChangeNotifierProvider(create: (_) => ProfileProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return Stack(
          fit: StackFit.expand,
          children: [
            if (child != null) child,
            const RecaptchaHost(),
          ],
        );
      },
      title: 'BYRC Mobile App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryGreen,
          primary: AppColors.primaryGreen,
          onPrimary: Colors.white,
          secondary: AppColors.primaryYellow,
          onSecondary: AppColors.primaryGreen,
        ),
        useMaterial3: true,
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: AppButtons.primaryElevated,
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: AppButtons.primaryOutlined,
        ),
        textButtonTheme: TextButtonThemeData(
          style: AppButtons.primaryText,
        ),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      home: const SplashScreenHandler(),
    );
  }
}

class SplashScreenHandler extends StatefulWidget {
  const SplashScreenHandler({super.key});

  @override
  State<SplashScreenHandler> createState() => _SplashScreenHandlerState();
}

class _SplashScreenHandlerState extends State<SplashScreenHandler> {
  bool? _hasInternet;

  @override
  void initState() {
    super.initState();
    _refreshNetwork();
  }

  Future<void> _refreshNetwork() async {
    final online = await NetworkHelper.hasInternetConnection();
    if (!mounted) return;
    setState(() => _hasInternet = online);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<SplashProvider, AuthProvider>(
      builder: (context, splashProvider, authProvider, child) {
        if (!splashProvider.isSplashFinished || !authProvider.isInitialized) {
          return const SplashScreen();
        }

        if (_hasInternet == null) {
          return const SplashScreen();
        }

        if (_hasInternet == false) {
          return InternetAccessView(onConnected: _refreshNetwork);
        }

        return _RecaptchaWarmup(
          child: FutureBuilder<bool>(
            future: AppStateService.instance.isOnboardingDone(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const SplashScreen();
              }

              final onboardingDone = snapshot.data ?? false;
              if (!onboardingDone) {
                return const OnboardingScreen();
              }

              if (authProvider.isLoggedIn) {
                return const MainView();
              }

              return const SignInView();
            },
          ),
        );
      },
    );
  }
}

/// Loads reCAPTCHA script once internet is available (before sign-in/register).
class _RecaptchaWarmup extends StatefulWidget {
  const _RecaptchaWarmup({required this.child});

  final Widget child;

  @override
  State<_RecaptchaWarmup> createState() => _RecaptchaWarmupState();
}

class _RecaptchaWarmupState extends State<_RecaptchaWarmup> {
  @override
  void initState() {
    super.initState();
    RecaptchaV3Service.instance.warmUp().catchError((_) {});
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
