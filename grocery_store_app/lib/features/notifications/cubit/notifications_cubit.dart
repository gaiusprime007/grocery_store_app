import 'package:equatable/equatable.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'dart:async';

import '../../../models/notifications/notification_model.dart';
import '../data/notification_repository.dart';
import '../data/notification_stream.dart';

sealed class NotificationsState extends Equatable {
  const NotificationsState();
  @override
  List<Object?> get props => [];
}

class NotificationsLoading extends NotificationsState {
  const NotificationsLoading();
}

class NotificationsLoaded extends NotificationsState {
  final List<NotificationModel> items;
  const NotificationsLoaded(this.items);

  int get unreadCount => items.where((n) => !n.read).length;
  bool get isEmpty => items.isEmpty;

  @override
  List<Object?> get props => [items];
}

class NotificationsError extends NotificationsState {
  final String message;
  const NotificationsError(this.message);
  @override
  List<Object?> get props => [message];
}

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit({required this.repo, this.liveStream})
    : super(const NotificationsLoading()) {
    // Live updates: the event is only a pointer, so refetch to keep the list
    // derived from the real records rather than patching it locally.
    // `silent` avoids flashing the spinner over a list that's already on screen.
    if (liveStream != null) {
      liveStream!.connect();
      _live = liveStream!.events.listen((_) => load(silent: true));
    }
  }

  final NotificationRepository repo;

  /// Named `liveStream`, not `stream` — `BlocBase` already defines `stream`.
  /// Optional so tests can construct the cubit without a socket.
  final NotificationStream? liveStream;

  StreamSubscription<LiveNotification>? _live;

  @override
  Future<void> close() {
    _live?.cancel();
    return super.close();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) emit(const NotificationsLoading());
    try {
      emit(NotificationsLoaded(await repo.fetch()));
    } on ApiException catch (e) {
      emit(NotificationsError(e.message));
    } catch (e) {
      // Surface the real reason rather than a blanket message — a silent
      // catch-all here is what made "could not load orders" so hard to place.
      emit(NotificationsError('Could not load notifications. ($e)'));
    }
  }

  /// Dismisses one notification: it is marked read and drops out of the
  /// panel. Removed locally first so the tap feels immediate.
  Future<void> dismiss(String id) async {
    final current = state;
    if (current is! NotificationsLoaded) return;

    final before = current.items;
    emit(NotificationsLoaded(
      [for (final n in before) if (n.id != id) n],
    ));

    try {
      await repo.markRead(id);
    } on ApiException {
      // Put it back rather than silently losing it.
      emit(NotificationsLoaded(before));
    }
  }

  /// Marks everything read on the server, then reflects it locally without
  /// a refetch so the list doesn't flash.
  Future<void> markAllRead() async {
    final current = state;
    if (current is! NotificationsLoaded || current.unreadCount == 0) return;
    try {
      await repo.markAllRead();
      emit(
        NotificationsLoaded([
          for (final n in current.items)
            if (n.read)
              n
            else
              NotificationModel(
                id: n.id,
                kind: n.kind,
                title: n.title,
                body: n.body,
                note: n.note,
                orderId: n.orderId,
                orderCode: n.orderCode,
                status: n.status,
                reference: n.reference,
                amount: n.amount,
                method: n.method,
                createdAt: n.createdAt,
                read: true,
              ),
        ]),
      );
    } on ApiException {
      // Leave the list as-is; the badge will correct itself on next load.
    }
  }
}
