import 'package:flutter/services.dart';

/// Ghana phone-number handling. The API expects E.164: `+233XXXXXXXXX`
/// (country code + 9-digit local number, no leading 0).
///
/// Users habitually type `024 123 4567` (leading 0) — we normalise that for
/// them so they only ever deal with the 9 significant digits.
class Phone {
  Phone._();

  static const String dialCode = '+233';
  static const int localLength = 9; // digits after the country code

  /// Reduce any input to the 9-digit local part:
  ///   `0241234567` → `241234567`
  ///   `+233241234567` / `233241234567` → `241234567`
  ///   `241234567` → `241234567`
  static String localPart(String input) {
    var d = input.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('233')) d = d.substring(3);
    if (d.startsWith('0')) d = d.substring(1);
    if (d.length > localLength) d = d.substring(0, localLength);
    return d;
  }

  /// Full E.164 number for the API, e.g. `+233241234567`.
  static String toE164(String input) => '$dialCode${localPart(input)}';

  static bool isValid(String input) => localPart(input).length == localLength;

  /// Form validator for a [PhoneField] (operates on the local part).
  static String? validate(String? input) {
    final local = localPart(input ?? '');
    if (local.isEmpty) return 'Enter your phone number';
    if (local.length != localLength) return 'Enter a 9-digit number';
    return null;
  }
}

/// Live-normalises Ghana input as the user types: strips a leading `0` or a
/// `233`/`+233` prefix and caps the local part at 9 digits.
class GhanaPhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final normalised = Phone.localPart(newValue.text);
    return TextEditingValue(
      text: normalised,
      selection: TextSelection.collapsed(offset: normalised.length),
    );
  }
}
