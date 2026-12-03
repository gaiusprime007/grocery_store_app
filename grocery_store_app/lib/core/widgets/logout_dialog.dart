import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// Asks before signing out.
///
/// Logging out clears the session and drops the user back at the login screen;
/// it was a single unguarded tap sitting directly under the rows people use
/// every day. Returns true when the user means it.
Future<bool> confirmLogout(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (dctx) => AlertDialog(
      title: const Text('Log out?'),
      content: const Text(
        "You'll need to sign in again to place or manage orders.",
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dctx, false),
          child: const Text('Stay signed in'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dctx, true),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Log out'),
        ),
      ],
    ),
  );
  return ok == true;
}
