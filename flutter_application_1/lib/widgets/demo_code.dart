import 'package:flutter/material.dart';

/// No mail server is connected in this project, so the one-time code is shown
/// on screen instead of being emailed.
void showDemoCode(BuildContext context, String email, String code) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      key: const Key('demo-code'),
      duration: const Duration(seconds: 12),
      content: Text('Demo mode: the code for $email is $code. '
          'In a live app it would be emailed.'),
    ),
  );
}
