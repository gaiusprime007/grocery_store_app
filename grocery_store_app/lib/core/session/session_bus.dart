import 'dart:async';

/// App-wide channel for "the session ended" signals that originate *below* the
/// BLoC layer — specifically the `flutter_api_services` `onAuthFailed` callback
/// fired when a 401 can't be recovered (this API has no refresh-token endpoint).
///
/// The `AuthBloc` listens to this and transitions to unauthenticated, so the
/// network layer never needs a `BuildContext` or `Navigator`.
class SessionBus {
  SessionBus._();
  static final SessionBus instance = SessionBus._();

  final _controller = StreamController<SessionSignal>.broadcast();
  Stream<SessionSignal> get stream => _controller.stream;

  void expired([String message = 'Your session has expired. Please sign in again.']) =>
      _controller.add(SessionSignal.expired(message));

  void dispose() => _controller.close();
}

class SessionSignal {
  const SessionSignal.expired(this.message);
  final String message;
}
