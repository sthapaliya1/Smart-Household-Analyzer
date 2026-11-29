import 'package:flutter/material.dart';

import '../controller/session_controller.dart';
import 'app_theme.dart';
import 'signin_screen.dart';
import 'welcomescreen.dart';

class StartDispatcher extends StatelessWidget {
  const StartDispatcher({super.key});

  static const routeName = '/startDispatcher';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: sessionController,
      builder: (context, _) {
        if (sessionController.authFailed) {
          return const Scaffold(
            body: Center(child: Text('Unable to check authentication status.')),
          );
        }

        // Wait until Firebase says who is signed in, and for a signed-in
        // account, until its saved theme is applied. This avoids a flash
        // of light mode before a dark mode account's setting loads.
        if (!sessionController.authChecked ||
            !sessionController.settingsLoaded) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (sessionController.user == null) {
          // Sign in always stays in light mode.
          return Theme(data: lightTheme, child: const SignInScreen());
        }

        return const WelcomeScreen();
      },
    );
  }
}
