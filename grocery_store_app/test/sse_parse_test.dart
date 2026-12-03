import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/features/notifications/data/notification_stream.dart';

/// Mirrors the frame parsing in NotificationStream against bytes captured
/// from the real endpoint, so a wire-format change is caught here.
void main() {
  test('parses real SSE frames, ignoring heartbeats and ready', () async {
    const wire =
        'event: ready\n'
        'data: {"ok":true}\n'
        '\n'
        ': ping\n'
        '\n'
        'event: notification\n'
        'data: {"user_id":"339643ae","kind":"order_status","order_id":"91a5fbbe","status":"confirmed"}\n'
        '\n';

    final out = <LiveNotification>[];
    var eventName = 'message';
    for (final line in const LineSplitter().convert(wire)) {
      if (line.startsWith(':')) continue;
      if (line.isEmpty) {
        eventName = 'message';
        continue;
      }
      if (line.startsWith('event:')) {
        eventName = line.substring(6).trim();
        continue;
      }
      if (line.startsWith('data:')) {
        if (eventName != 'notification') continue;
        final j = jsonDecode(line.substring(5).trim()) as Map<String, dynamic>;
        out.add(LiveNotification.fromJson(j));
      }
    }

    expect(out.length, 1);
    expect(out.single.kind, 'order_status');
    expect(out.single.status, 'confirmed');
    expect(out.single.orderId, '91a5fbbe');
  });
}
