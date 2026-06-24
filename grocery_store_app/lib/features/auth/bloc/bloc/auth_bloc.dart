import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/session/session_bus.dart';
import '../../data/auth_repository.dart';
import '../event/auth_events.dart';
import '../state/auth_state.dart';

/// The app's single source of truth for "who (if anyone) is signed in".
///
/// A Bloc (not a Cubit) because multiple unrelated triggers feed it: app boot,
/// successful login, manual logout, and an automatic session-expiry signal from
/// the network layer (`SessionBus`).
class AuthBloc extends Bloc<AuthEvents, AuthState> {
  AuthBloc({required this.repo}) : super(const AuthUnknown()) {
    on<AppStarted>(_onAppStarted);
    on<UserLoggedIn>(_onLoggedIn);
    on<UserLoggedOut>(_onLoggedOut);
    on<SessionExpired>(_onSessionExpired);

    // Bridge the below-BLoC network layer into events (no BuildContext needed).
    _sessionSub = SessionBus.instance.stream.listen(
      (signal) => add(SessionExpired(signal.message)),
    );
  }

  final AuthRepository repo;
  late final StreamSubscription _sessionSub;

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    if (!await repo.hasSession()) {
      emit(const Unauthenticated());
      return;
    }
    try {
      final user = await repo.getCurrentUser();
      emit(Authenticated(user));
    } catch (_) {
      // Token present but profile fetch failed irrecoverably → sign out.
      await repo.logout();
      emit(const Unauthenticated());
    }
  }

  void _onLoggedIn(UserLoggedIn event, Emitter<AuthState> emit) {
    emit(Authenticated(event.user));
  }

  Future<void> _onLoggedOut(
    UserLoggedOut event,
    Emitter<AuthState> emit,
  ) async {
    await repo.logout();
    emit(const Unauthenticated());
  }

  Future<void> _onSessionExpired(
    SessionExpired event,
    Emitter<AuthState> emit,
  ) async {
    await repo.logout();
    emit(Unauthenticated(event.message));
  }

  @override
  Future<void> close() {
    _sessionSub.cancel();
    return super.close();
  }
}
