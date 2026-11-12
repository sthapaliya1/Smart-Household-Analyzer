import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

import '../view/createaccount_screen.dart';
import '../view/show_snackbar.dart';
import 'auth_controller.dart';

class CreateAccountController {
  CreateAccountState state;

  CreateAccountController(this.state);

  void showHidePasswords(bool? value) {
    if (value != null && state.mounted) {
      state.callSetState(() {
        state.model.showPasswords = value;
      });
    }
  }

  Future<void> createAccount() async {
    FormState? currentState = state.formKey.currentState;

    if (currentState == null) return;
    if (!currentState.validate()) return;

    currentState.save();

    if (state.model.password != state.model.passwordConfirm) {
      showSnackbar(
        context: state.context,
        message: 'Two passwords do not match',
        seconds: 5,
      );
      return;
    }

    state.callSetState(() {
      state.model.inProgress = true;
    });

    bool accountCreated = false;

    try {
      await firebaseCreateAccount(
        email: state.model.email!,
        password: state.model.password!,
      );

      // Firebase auto-signs the new user in. Sign out so StartDispatcher
      // shows the Sign In screen instead of the Welcome screen.
      await firebaseSignOut();

      accountCreated = true;
    } on FirebaseAuthException catch (e) {
      if (state.mounted) {
        showSnackbar(
          context: state.context,
          message: '${e.code}: ${e.message}',
          seconds: 5,
        );
      }
    } catch (e) {
      if (state.mounted) {
        showSnackbar(
          context: state.context,
          message: 'Failed to create account: $e',
          seconds: 5,
        );
      }
    } finally {
      if (state.mounted && !accountCreated) {
        state.callSetState(() {
          state.model.inProgress = false;
        });
      }
    }

    if (accountCreated && state.mounted) {
      showSnackbar(
        context: state.context,
        message: 'Account created! Please sign in.',
        seconds: 4,
      );
      Navigator.of(state.context).pop();
    }
  }
}
