import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../controller/auth_controller.dart';
import 'app_theme.dart';
import 'signin_screen.dart';
import 'welcomescreen.dart';

class StartDispatcher extends StatelessWidget {
  const StartDispatcher({super.key});

  static const routeName = '/startDispatcher';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(child: Text('Unable to check authentication status.')),
          );
        }

        currentUser = snapshot.data;

        if (currentUser == null) {
          // Sign in always stays in light mode.
          return Theme(data: lightTheme, child: const SignInScreen());
        }

        return const WelcomeScreen();
      },
    );
  }
}
