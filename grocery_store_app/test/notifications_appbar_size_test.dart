import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:grocery_store_app/constants/app_theme.dart';
import 'package:grocery_store_app/features/notifications/data/notification_repository.dart';
import 'package:grocery_store_app/features/notifications/views/notifications_screen.dart';
import 'package:grocery_store_app/models/notifications/notification_model.dart';

class _Repo implements NotificationRepository {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
  @override
  get api => throw UnimplementedError();
  @override
  Future<List<NotificationModel>> fetch() async => const [
    NotificationModel(
      id: 'payment:1',
      kind: NotificationKind.payment,
      title: 'Payment successful',
      body: 'Your payment of GH₵ 73.28 went through.',
      status: 'success',
      createdAt: '2026-09-16T16:46:47.407Z',
    ),
  ];
  @override
  Future<int> unreadCount() async => 1;
  @override
  Future<void> markAllRead() async {}
}

void main() {
  testWidgets('no overflow at iPhone width', (tester) async {
    // iPhone 16 logical size.
    tester.view.physicalSize = const Size(393 * 3, 852 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await GetIt.I.reset();
    GetIt.I.registerSingleton<NotificationRepository>(_Repo());
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.dark, home: const NotificationsScreen()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
  });
}
