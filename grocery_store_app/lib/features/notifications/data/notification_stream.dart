import 'dart:async';
import 'dart:convert';

import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:http/http.dart' as http;

import '../../../constants/api_constants.dart';

/// A live event pushed by the backend. It's a pointer, not the notification
/// itself — listeners refetch `/notifications`, so what gets rendered stays
/// derived from the real order and payment records.
class LiveNotification {
  final String kind; // order_status | payment
  final String? orderId;
  final String? status;

  const LiveNotification({required this.kind, this.orderId, this.status});

  factory LiveNotification.fromJson(Map<String, dynamic> j) => LiveNotification(
    kind: j['kind']?.toString() ?? 'unknown',
    orderId: j['order_id']?.toString(),
    status: j['status']?.toString(),
  );
}

/// Server-Sent Events client for `/notifications/stream`.
///
/// Uses a streamed `http` request rather than the browser-style EventSource
/// API, because EventSource cannot send an `Authorization` header — the token
/// would have to go in the query string, where it leaks into server logs.
///
/// One connection per app: register this as a singleton and let both the feed
/// and the bell badge listen to [events].
class NotificationStream {
  NotificationStream({required this.api});

  final ApiClient api;

  final _controller = StreamController<LiveNotification>.broadcast();
  http.Client? _client;
  StreamSubscription<String>? _sub;
  Timer? _retry;
  bool _closed = false;
  int _attempt = 0;

  /// Broadcast so several widgets can listen without duplicating the socket.
  Stream<LiveNotification> get events => _controller.stream;

  bool get isConnected => _client != null;

  /// Opens the stream. Safe to call repeatedly — a second call while already
  /// connected is a no-op.
  Future<void> connect() async {
    if (_closed || _client != null) return;

    final token = await api.accessToken;
    if (token == null || token.isEmpty) return; // signed out: nothing to stream

    final client = http.Client();
    _client = client;

    try {
      final req = http.Request(
        'GET',
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.notificationsStream}'),
      )
        ..headers['Authorization'] = 'Bearer $token'
        ..headers['Accept'] = 'text/event-stream'
        ..headers['Cache-Control'] = 'no-cache';

      final res = await client.send(req);
      if (res.statusCode != 200) {
        _scheduleReconnect();
        return;
      }
      _attempt = 0; // a good connection resets the backoff

      String eventName = 'message';
      _sub = res.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(
            (line) {
              // Heartbeat comments (": ping") keep the link alive; ignore them.
              if (line.startsWith(':')) return;
              if (line.isEmpty) {
                eventName = 'message';
                return;
              }
              if (line.startsWith('event:')) {
                eventName = line.substring(6).trim();
                return;
              }
              if (line.startsWith('data:')) {
                final raw = line.substring(5).trim();
                if (eventName != 'notification') return;
                try {
                  final json = jsonDecode(raw);
                  if (json is Map<String, dynamic>) {
                    _controller.add(LiveNotification.fromJson(json));
                  }
                } catch (_) {
                  // A malformed frame shouldn't kill the stream.
                }
              }
            },
            onDone: _scheduleReconnect,
            onError: (_) => _scheduleReconnect(),
            cancelOnError: true,
          );
    } catch (_) {
      _scheduleReconnect();
    }
  }

  /// Reconnects with capped exponential backoff, so a backend restart or a
  /// dropped connection doesn't leave the app silently offline.
  void _scheduleReconnect() {
    _teardownSocket();
    if (_closed) return;
    _attempt = (_attempt + 1).clamp(1, 6);
    final delay = Duration(seconds: [1, 2, 4, 8, 15, 30][_attempt - 1]);
    _retry?.cancel();
    _retry = Timer(delay, connect);
  }

  void _teardownSocket() {
    _sub?.cancel();
    _sub = null;
    _client?.close();
    _client = null;
  }

  /// Drops the connection without closing the broadcast stream — used on
  /// logout, so a later sign-in can [connect] again.
  void disconnect() {
    _retry?.cancel();
    _teardownSocket();
  }

  Future<void> dispose() async {
    _closed = true;
    disconnect();
    await _controller.close();
  }
}
