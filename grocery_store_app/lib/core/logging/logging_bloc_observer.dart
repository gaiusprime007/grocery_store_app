import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_logger.dart';

/// Logs the lifecycle of every Bloc/Cubit in the app — creation, events,
/// state changes and errors — so you can see what's happening at each point.
///
/// Wired in `main.dart` via `Bloc.observer = LoggingBlocObserver()`.
class LoggingBlocObserver extends BlocObserver {
  const LoggingBlocObserver();

  @override
  void onCreate(BlocBase bloc) {
    super.onCreate(bloc);
    log.t('⊕ ${bloc.runtimeType} created');
  }

  @override
  void onEvent(Bloc bloc, Object? event) {
    super.onEvent(bloc, event);
    log.d('▷ ${bloc.runtimeType} · event: ${event.runtimeType}');
  }

  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    log.d(
      '↻ ${bloc.runtimeType}: ${change.currentState.runtimeType} → '
      '${change.nextState.runtimeType}',
    );
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    log.e('✕ ${bloc.runtimeType} error', error: error, stackTrace: stackTrace);
    super.onError(bloc, error, stackTrace);
  }

  @override
  void onClose(BlocBase bloc) {
    super.onClose(bloc);
    log.t('⊗ ${bloc.runtimeType} closed');
  }
}
