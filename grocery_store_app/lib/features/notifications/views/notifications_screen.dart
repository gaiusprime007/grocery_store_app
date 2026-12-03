import 'package:flutter/material.dart';
import '../../../core/widgets/skeleton.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../models/notifications/notification_model.dart';
import '../../../models/orders/orders_model.dart';
import '../../auth/bloc/bloc/auth_bloc.dart';
import '../../auth/bloc/state/auth_state.dart';
import '../../orders/views/order_details_screen.dart';
import '../cubit/notifications_cubit.dart';
import '../data/notification_stream.dart';

/// Notifications — order status updates and payment results, newest first.
///
/// The feed comes straight from the backend, which derives it from the order
/// and payment records themselves, so what's shown here can't drift from the
/// order it describes.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsCubit(
        repo: sl(),
        // Resolved defensively: if the stream isn't registered the screen
        // still works by polling, rather than throwing inside `create` —
        // which surfaces as an opaque error on the first widget that reads
        // the cubit.
        liveStream: sl.isRegistered<NotificationStream>()
            ? sl<NotificationStream>()
            : null,
      )..load(),
      child: const _NotificationsView(),
    );
  }
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              final canMark =
                  state is NotificationsLoaded && state.unreadCount > 0;
              return TextButton(
                onPressed: canMark
                    ? () => context.read<NotificationsCubit>().markAllRead()
                    : null,
                child: const Text('Mark all read'),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, state) {
            return switch (state) {
              NotificationsLoading() => const SkeletonList(itemCount: 5),
              NotificationsError(:final message) => EmptyState(
                icon: Icons.wifi_off_rounded,
                title: 'Could not load notifications',
                message: message,
                onRetry: () => context.read<NotificationsCubit>().load(),
              ),
              NotificationsLoaded(:final items) when items.isEmpty =>
                const EmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'You\'re all caught up',
                  message:
                      'New updates about your orders and payments show up '
                      'here. Tapping one clears it.',
                ),
              NotificationsLoaded(:final items) => RefreshIndicator(
                onRefresh: () => context.read<NotificationsCubit>().load(),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _NotificationTile(items[i]),
                ),
              ),
            };
          },
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile(this.n);
  final NotificationModel n;

  /// Icon + tint by what happened, so a failure reads as a failure at a glance.
  (IconData, Color) get _visual {
    if (n.isFailure) {
      return (
        n.isPayment ? Icons.credit_card_off_outlined : Icons.cancel_outlined,
        AppColors.error,
      );
    }
    if (n.isPayment) return (Icons.payments_outlined, AppColors.primary);
    return switch (n.status) {
      'delivered' => (Icons.check_circle_outline, AppColors.primary),
      'en_route' || 'picked_up' => (
        Icons.local_shipping_outlined,
        AppColors.primary,
      ),
      'arrived' => (Icons.location_on_outlined, AppColors.primary),
      'packaged' => (Icons.inventory_2_outlined, AppColors.primary),
      'confirmed' => (Icons.thumb_up_outlined, AppColors.primary),
      _ => (Icons.receipt_long_outlined, AppColors.primary),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (icon, tint) = _visual;
    final openable = n.orderId != null;

    return Material(
      color: context.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        // Interacting with a notification is acknowledging it: it is marked
        // read and leaves the panel, whether or not it opens anything.
        onTap: () {
          context.read<NotificationsCubit>().dismiss(n.id);

          if (!openable) return;
          // The details screen refetches by id, so a stub carrying just the
          // id is enough. `asSeller` matters: the customer detail endpoint is
          // scoped to the buyer and 404s for a farm.
          final auth = context.read<AuthBloc>().state;
          final isFarm = auth is Authenticated && auth.user.isAdmin;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => OrderDetailsScreen(
                order: OrdersModel(id: n.orderId),
                asSeller: isFarm,
              ),
            ),
          );
        },
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            // No coloured edge: the green dot is the unread signal, and a
            // border on every row made the list look like a grid of alerts.
            border: Border.all(color: context.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: tint.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: tint, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              n.title,
                              style: TextStyle(
                                fontWeight: n.read
                                    ? FontWeight.w500
                                    : FontWeight.w700,
                                fontSize: 15,
                                color: context.textPrimary,
                              ),
                            ),
                          ),
                          if (!n.read)
                            Container(
                              width: 9,
                              height: 9,
                              margin: const EdgeInsets.only(left: 8, top: 4),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        n.body,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.35,
                          color: context.textSecondary,
                        ),
                      ),
                      if (n.note != null && n.note!.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          n.note!,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontStyle: FontStyle.italic,
                            color: context.textDisabled,
                          ),
                        ),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        Format.relativeTime(n.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: context.textDisabled,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
