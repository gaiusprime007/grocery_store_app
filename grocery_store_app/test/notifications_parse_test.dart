import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/models/notifications/notification_model.dart';

/// Captures live API payloads are read from. They live in /tmp because that
/// is where they were recorded; the OS clears it, so a run without them skips
/// instead of failing — the fixture is missing, not the parser.
bool fixtureMissing(String path) => !File(path).existsSync();

void main() {
  test('parses the real /notifications payload', () {
    if (fixtureMissing('/tmp/notifs.json')) {
      markTestSkipped('/tmp/notifs.json not captured on this machine');
      return;
    }

    final raw =
        jsonDecode(File('/tmp/notifs.json').readAsStringSync())
            as Map<String, dynamic>;
    final list = (raw['notifications'] as List).cast<Map<String, dynamic>>();

    final items = list.map(NotificationModel.fromJson).toList();

    expect(items, isNotEmpty);
    expect(items.every((n) => n.title.isNotEmpty), isTrue);
    expect(items.every((n) => n.kind != NotificationKind.unknown), isTrue);
    // Payment rows must carry a parsed amount (NUMERIC arrives as a String).
    final payments = items.where((n) => n.isPayment);
    expect(payments.every((n) => n.amount != null), isTrue);
  });
}
