import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'view/welcomescreen.dart';
import 'view/dashboardscreen.dart';
import 'view/energybreakdownscreen.dart';
import 'view/usagehistoryscreen.dart';
import 'view/predictionscreen.dart';
import 'view/startdispatcher.dart';
import 'view/createaccount_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const SmartHouseHoldAnalyzerApp());
}

class SmartHouseHoldAnalyzerApp extends StatelessWidget {
  const SmartHouseHoldAnalyzerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'EcoPulse',

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF09510A)),
        scaffoldBackgroundColor: Colors.white,
      ),

      initialRoute: '/',

      routes: {
        '/': (context) => const StartDispatcher(),

        CreateAccountScreen.routeName: (context) => const CreateAccountScreen(),

        '/welcome': (context) => const WelcomeScreen(),

        '/dashboard': (context) => DashboardScreen(),

        '/energy-breakdown': (context) => Energybreakdownscreen(),

        '/usage-history': (context) => UsageHistoryScreen(),

        '/predictions': (context) => PredictionScreen(),
      },
    );
  }
}
