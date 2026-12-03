import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/constants/app_theme.dart';
import 'package:grocery_store_app/features/profile/views/add_email_banner.dart';
import 'package:grocery_store_app/models/auth_model/user_model.dart';

/// The nudge exists for accounts that predate email being required. It must
/// appear for them and stay out of the way for everyone else — a banner that
/// shows regardless is just nagging.
void main() {
  Widget host(UserModel? user, {bool isFarm = false}) => MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: AddEmailBanner(user: user, isFarm: isFarm)),
  );

  testWidgets('shows when the account has no email', (t) async {
    await t.pumpWidget(host(const UserModel(id: '1', phoneNumber: '+233551234567')));
    expect(find.text('Add your email address'), findsOneWidget);
  });

  testWidgets('shows for an empty-string email too', (t) async {
    await t.pumpWidget(
      host(const UserModel(id: '1', phoneNumber: '+233551234567', email: '   ')),
    );
    expect(find.text('Add your email address'), findsOneWidget);
  });

  testWidgets('hides once an email is on file', (t) async {
    await t.pumpWidget(
      host(
        const UserModel(
          id: '1',
          phoneNumber: '+233551234567',
          email: 'kofi@example.com',
        ),
      ),
    );
    expect(find.text('Add your email address'), findsNothing);
  });

  testWidgets('hides while the user is unknown', (t) async {
    await t.pumpWidget(host(null));
    expect(find.text('Add your email address'), findsNothing);
  });

  testWidgets('a farm is told about payouts, a customer about receipts', (
    t,
  ) async {
    const user = UserModel(id: '1', phoneNumber: '+233551234567');

    await t.pumpWidget(host(user, isFarm: true));
    expect(find.textContaining('payout'), findsOneWidget);

    await t.pumpWidget(host(user));
    await t.pump();
    expect(find.textContaining('receipts'), findsOneWidget);
  });
}
