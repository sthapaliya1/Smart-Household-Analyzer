import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'controller/session_controller.dart';

import 'view/welcomescreen.dart';
import 'view/dashboardscreen.dart';
import 'view/energybreakdownscreen.dart';
import 'view/usagehistoryscreen.dart';
import 'view/predictionscreen.dart';
import 'view/startdispatcher.dart';
import 'view/createaccount_screen.dart';
import 'view/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Follows sign in / sign out and loads each account's saved settings.
  sessionController.start();

  runApp(const SmartHouseHoldAnalyzerApp());
}

class SmartHouseHoldAnalyzerApp extends StatelessWidget {
  const SmartHouseHoldAnalyzerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds the app whenever the dark mode icon is pressed.
    return ValueListenableBuilder<bool>(
      valueListenable: darkModeNotifier,
      builder: (context, isDark, _) => MaterialApp(
        debugShowCheckedModeBanner: false,

        title: 'EcoPulse',

        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

        initialRoute: '/',

        routes: {
          '/': (context) => const StartDispatcher(),

          // Account creation always stays in light mode.
          CreateAccountScreen.routeName: (context) =>
              Theme(data: lightTheme, child: const CreateAccountScreen()),

          '/welcome': (context) => const WelcomeScreen(),

          '/dashboard': (context) => DashboardScreen(),

          '/energy-breakdown': (context) => Energybreakdownscreen(),

          '/usage-history': (context) => UsageHistoryScreen(),

          '/predictions': (context) => PredictionScreen(),
        },
      ),
    );
  }
}
