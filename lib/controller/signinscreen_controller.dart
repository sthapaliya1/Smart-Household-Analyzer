import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../view/createaccount_screen.dart';
import '../view/show_snackbar.dart';
import '../view/signin_screen.dart';
import 'auth_controller.dart';

class SignInScreenController {
  SignInState state;

  SignInScreenController(this.state);

  Future<void> signIn() async {
    FormState? currentState = state.formKey.currentState;

    if (currentState == null) return;

    // Validate email and password
    if (!currentState.validate()) return;

    // Save the entered values
    currentState.save();

    // Show loading indicator
    state.callSetState(() {
      state.model.inProgress = true;
    });

    try {
      // Authenticate user with Firebase
      await firebaseSignIn(
        email: state.model.email!,
        password: state.model.password!,
      );

      // StartDispatcher listens for authentication
      // changes and displays the EcoPulse Welcome screen.
    } on FirebaseAuthException catch (e) {
      if (state.mounted) {
        showSnackbar(
          context: state.context,
          message: 'Sign in error: ${e.message ?? e.code}',
          seconds: 10,
        );
      }
    } catch (e) {
      if (state.mounted) {
        showSnackbar(
          context: state.context,
          message: 'Unable to sign in: $e',
          seconds: 10,
        );
      }
    } finally {
      if (state.mounted) {
        state.callSetState(() {
          state.model.inProgress = false;
        });
      }
    }
  }

  void gotoCreateAccount() {
    Navigator.pushNamed(state.context, CreateAccountScreen.routeName);
  }
}
