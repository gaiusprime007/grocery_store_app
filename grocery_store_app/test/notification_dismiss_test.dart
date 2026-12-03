import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grocery_store_app/features/notifications/cubit/notifications_cubit.dart';
import 'package:grocery_store_app/features/notifications/data/notification_repository.dart';
import 'package:grocery_store_app/models/notifications/notification_model.dart';

class _Repo implements NotificationRepository {
  _Repo({this.fail = false});
  final bool fail;
  final marked = <String>[];

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
  @override
  get api => throw UnimplementedError();

  @override
  Future<List<NotificationModel>> fetch() async => const [
    NotificationModel(
      id: 'order_status:1',
      kind: NotificationKind.orderStatus,
      title: 'New order',
      body: 'Order ORD-1 is waiting.',
    ),
    NotificationModel(
      id: 'order_status:2',
      kind: NotificationKind.orderStatus,
      title: 'Confirmed',
      body: 'Order ORD-2 is now confirmed.',
    ),
  ];

  @override
  Future<int> unreadCount() async => 2;

  @override
  Future<void> markAllRead() async {}

  @override
  Future<void> markRead(String id) async {
    if (fail) {
      throw ApiException(
        message: 'nope',
        type: ApiErrorType.unknown,
        statusCode: 500,
      );
    }
    marked.add(id);
  }
}

void main() {
  test('dismissing removes it from the panel and marks it read', () async {
    final repo = _Repo();
    final c = NotificationsCubit(repo: repo);
    await c.load();

    await c.dismiss('order_status:1');

    final s = c.state as NotificationsLoaded;
    expect(s.items.map((n) => n.id), ['order_status:2']);
    expect(repo.marked, ['order_status:1']);
  });

  test('a failed dismiss puts it back rather than losing it', () async {
    final c = NotificationsCubit(repo: _Repo(fail: true));
    await c.load();

    await c.dismiss('order_status:1');

    final s = c.state as NotificationsLoaded;
    expect(s.items, hasLength(2));
  });
}
