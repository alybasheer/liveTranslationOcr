import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:transvision/screens/home_screen.dart';
import 'package:transvision/screens/live_translation_screen.dart';
import 'package:transvision/screens/login_screen.dart';
import 'package:transvision/screens/pairing_screen.dart';
import 'package:transvision/screens/settings_screen.dart';
import 'package:transvision/screens/signup_screen.dart';
import 'package:transvision/services/supabase_service.dart';
import 'package:transvision/viewmodels/auth_viewmodel.dart';
import 'package:transvision/viewmodels/extract_viewmodel.dart';
import 'package:transvision/viewmodels/history_viewmodel.dart';

import 'viewmodels/ble_viewmodel.dart';
import 'viewmodels/translation_viewmodel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await SupabaseService().initialize();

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
        ChangeNotifierProvider(create: (_) => HistoryViewModel()),
        ChangeNotifierProvider(create: (_) => ExtractViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        initialRoute: '/login',
        routes: {
          '/login': (_) => const LoginScreen(),
          '/signup': (_) => const SignupScreen(),
          '/home': (_) => const HomeScreen(),
          '/pair': (_) => const PairingScreen(),
          '/live': (_) => const LiveTranslationScreen(),
          '/settings': (_) => const SettingsScreen(),
        },
      ),
    );
  }
}
