import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transvision/screens/live_translation_screen.dart';
import 'package:transvision/screens/login_screen.dart';
import 'package:transvision/screens/pairing_screen.dart';
import 'package:transvision/screens/signup_screen.dart';
import 'package:transvision/viewmodels/auth_viewmodel.dart';
import 'core/theme.dart';
import 'screens/splash_screen.dart';
import 'viewmodels/ble_viewmodel.dart';
import 'viewmodels/translation_viewmodel.dart';

void main() {
  runApp(const TransVisionApp());
}

class TransVisionApp extends StatelessWidget {
  const TransVisionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => BleViewModel()),
        ChangeNotifierProvider(create: (_) => TranslationViewModel()),
      ],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        initialRoute: '/login',
        routes: {
          '/login': (_) => const LoginScreen(),
          '/signup': (_) => const SignupScreen(),
          '/pair': (_) => const PairingScreen(),
          '/live': (_) => const LiveTranslationScreen(),
        },
      ),
    );
  }
}
