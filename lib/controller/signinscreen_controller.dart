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

    if (!currentState.validate()) return;

    currentState.save();

    state.callSetState(() {
      state.model.inProgress = true;
    });

    try {
      await firebaseSignIn(
        email: state.model.email!,
        password: state.model.password!,
      );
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
