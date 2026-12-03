import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/features/auth/cubit/login_cubit.dart';

/// Email is an alternate route into the same account, so whichever identifier
/// the code was requested with has to be the one carried to the verify step —
/// the client never learns the phone number behind an email sign-in.
void main() {
  test('an email request carries the email forward', () {
    const sent = LoginOtpSent('', emailLogin: 'kofi@example.com');
    expect(sent.emailLogin, 'kofi@example.com');
    expect(sent.phoneNumber, isEmpty);
  });

  test('a phone request carries no email', () {
    const sent = LoginOtpSent('+233551234567');
    expect(sent.emailLogin, isNull);
    expect(sent.phoneNumber, '+233551234567');
  });

  test('the two states are distinguishable', () {
    expect(
      const LoginOtpSent('', emailLogin: 'a@b.com'),
      isNot(const LoginOtpSent('', emailLogin: 'c@d.com')),
    );
  });
}
