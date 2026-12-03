import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:grocery_store_app/constants/app_theme.dart';
import 'package:grocery_store_app/features/notifications/data/notification_repository.dart';
import 'package:grocery_store_app/features/notifications/views/notifications_screen.dart';
import 'package:grocery_store_app/models/notifications/notification_model.dart';

class _ThrowingRepo implements NotificationRepository {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
  @override
  get api => throw UnimplementedError();
  @override
  Future<List<NotificationModel>> fetch() async => throw StateError('boom');
  @override
  Future<int> unreadCount() async => 0;
  @override
  Future<void> markAllRead() async {}
}

class _EmptyRepo implements NotificationRepository {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
  @override
  get api => throw UnimplementedError();
  @override
  Future<List<NotificationModel>> fetch() async => const [];
  @override
  Future<int> unreadCount() async => 0;
  @override
  Future<void> markAllRead() async {}
}

class _FakeRepo implements NotificationRepository {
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

Future<void> _pump(
  WidgetTester tester,
  NotificationRepository repo, {
  required ThemeData theme,
}) async {
  await GetIt.I.reset();
  GetIt.I.registerSingleton<NotificationRepository>(repo);
  await tester.pumpWidget(
    MaterialApp(theme: theme, home: const NotificationsScreen()),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renders (light, loaded)', (tester) async {
    await _pump(tester, _FakeRepo(), theme: AppTheme.light);
    expect(find.text('Notifications'), findsOneWidget);
  });

  testWidgets('renders (dark, loaded)', (tester) async {
    await _pump(tester, _FakeRepo(), theme: AppTheme.dark);
    expect(find.text('Notifications'), findsOneWidget);
  });

  testWidgets('renders (dark, empty)', (tester) async {
    await _pump(tester, _EmptyRepo(), theme: AppTheme.dark);
    expect(find.textContaining('caught up'), findsOneWidget);
  });

  testWidgets('renders (dark, error)', (tester) async {
    await _pump(tester, _ThrowingRepo(), theme: AppTheme.dark);
    expect(find.textContaining('Could not load'), findsWidgets);
  });
}
