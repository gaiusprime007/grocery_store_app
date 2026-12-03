import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Email is required at sign-up: it is the only backstop when an SMS code
/// doesn't arrive, and the address every receipt and payout prompt is sent
/// to. The server refuses a sign-up without one, so the form must too —
/// otherwise the customer meets a 400 instead of a field error.
///
/// Mirrors the validator in register.dart.
String? emailValidator(String? v) {
  final value = (v ?? '').trim();
  if (value.isEmpty) return 'Required';
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  return ok ? null : 'Enter a valid email';
}

void main() {
  test('an empty email is rejected', () {
    expect(emailValidator(null), 'Required');
    expect(emailValidator(''), 'Required');
    expect(emailValidator('   '), 'Required');
  });

  test('a malformed email is rejected', () {
    for (final bad in [
      'kofi',
      'kofi@',
      '@example.com',
      'kofi@example',
      'a b@c.d',
    ]) {
      expect(emailValidator(bad), isNotNull, reason: '$bad should be rejected');
    }
  });

  test('a real email passes', () {
    expect(emailValidator('kofi@example.com'), isNull);
    expect(emailValidator('  grocerystoregh@gmail.com '), isNull);
  });

  testWidgets('the field shows the error rather than submitting', (t) async {
    final key = GlobalKey<FormState>();
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            key: key,
            child: TextFormField(
              decoration: const InputDecoration(labelText: 'Email'),
              validator: emailValidator,
            ),
          ),
        ),
      ),
    );

    expect(key.currentState!.validate(), isFalse);
    await t.pump();
    expect(find.text('Required'), findsOneWidget);
    // And the label no longer claims it is optional.
    expect(find.text('Email (optional)'), findsNothing);
  });
}
