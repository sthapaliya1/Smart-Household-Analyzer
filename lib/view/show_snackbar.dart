import 'package:flutter/material.dart';

void showSnackbar({
  required BuildContext context,
  required String message,
  int seconds = 3,
}) {
  final messenger = ScaffoldMessenger.of(context);

  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: Duration(seconds: seconds),
      action: SnackBarAction(label: 'OK', onPressed: () {}),
    ),
  );
}
