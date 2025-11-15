import 'package:flutter/material.dart';

import 'screens/start_screen.dart';
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/verify_2fa_screen.dart';
import 'screens/reset_password_screen.dart';
import 'screens/enable_location_screen.dart';


void main() {
  runApp(const MarketMatchApp());
}

class MarketMatchApp extends StatefulWidget {
  const MarketMatchApp({super.key});

  @override
  State<MarketMatchApp> createState() => _MarketMatchAppState();
}

class _MarketMatchAppState extends State<MarketMatchApp> {
  String _currentScreen = 'start';
  String _expected2FACode = '123456';
  String _resetEmail = '';

  void _goTo(String screen) {
    setState(() {
      _currentScreen = screen;
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget screen;

    switch (_currentScreen) {
      case 'login':
        screen = LoginScreen(
          onBack: () => _goTo('start'),
          onCreateAccount: () => _goTo('signup'),
          onForgotPassword: () => _goTo('forgot'),
          on2FAStart: (code) {
            _expected2FACode = code;
            _goTo('verify2fa');
          },
        );
        break;

      case 'signup':
        screen = SignupScreen(onBack: () => _goTo('login'));
        break;
      case 'forgot':
        screen = ForgotPasswordScreen(
          onBack: () => _goTo('login'),
          onResetCodeSent: (email) {
            _resetEmail = email;
            _goTo('reset');
          },
        );
        break;
      case 'reset':
        screen = ResetPasswordScreen(
          email: _resetEmail,
          onBackToLogin: () => _goTo('login'),
        );
        break;

      case 'verify2fa':
        screen = Verify2FAScreen(
          expectedCode: _expected2FACode,
          onSuccess: () {
            _goTo('location'); // instead of _goTo('start')
          },
          onFail: () {},
        );
        break;
      case 'location':
        screen = EnableLocationScreen(
          onAllow: () => _goTo('start'),
          onSkip: () => _goTo('start'),
        );
        break;

      case 'start':
      default:
        screen = StartScreen(onLogin: () => _goTo('login'));
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MarketMatch',
      theme: ThemeData(
        // Tell Flutter: behave like an iOS app
        platform: TargetPlatform.iOS,

        // iOS-style page transitions (slide from right)
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
            TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
            TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
          },
        ),

        primaryColor: const Color(0xFF00C38E),
        scaffoldBackgroundColor: const Color(0xFFF5FFF6),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00C38E),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: screen,
    );
  }
}
