import 'package:flutter_api_services/flutter_api_services.dart';

import '../../../constants/api_constants.dart';
import '../../../models/notifications/notification_model.dart';

/// Notifications feed — `/notifications`.
///
/// The backend derives this from order status events and payment records, so
/// the app only renders; there is nothing to compute or cache locally.
class NotificationRepository {
  NotificationRepository({required this.api});

  final ApiClient api;

  List<dynamic> _asList(ApiResponse res) {
    final data = res.data;
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      final inner = data['notifications'] ?? data['data'] ?? data['items'];
      if (inner is List) return inner;
    }
    return const [];
  }

  Future<List<NotificationModel>> fetch() async {
    final res = await api.get(path: ApiConstants.notifications);
    return _asList(res)
        .whereType<Map<String, dynamic>>()
        .map(NotificationModel.fromJson)
        .toList();
  }

  /// Badge count. Returns 0 rather than throwing — a failed badge fetch
  /// should never break the screen it sits on.
  Future<int> unreadCount() async {
    try {
      final res = await api.get(path: ApiConstants.notificationsUnreadCount);
      final data = res.asMap;
      final raw = data['unread_count'] ?? (data['data'] as Map?)?['unread_count'];
      if (raw is num) return raw.toInt();
      return int.tryParse(raw?.toString() ?? '') ?? 0;
    } on ApiException {
      return 0;
    }
  }

  Future<void> markAllRead() =>
      api.patch(path: ApiConstants.notificationsReadAll, body: const {});

  /// Marks one notification read. The feed only returns unread items, so this
  /// is what removes it from the panel.
  Future<void> markRead(String id) => api.patch(
    path: ApiConstants.notificationRead(Uri.encodeComponent(id)),
    body: const {},
  );
}
