import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../auth/bloc/bloc/auth_bloc.dart';
import '../../auth/bloc/event/auth_events.dart';
import '../../auth/bloc/state/auth_state.dart';
import '../cubit/address_cubit.dart';
import 'addresses_screen.dart';
import 'edit_profile_screen.dart';
import 'help_support_screen.dart';
import 'payment_methods_screen.dart';
import 'settings_screen.dart';
import '../../orders/views/orders_screen.dart';
import '../../../core/widgets/logout_dialog.dart';
import 'add_email_banner.dart';

/// Customer profile — matches the Figma "Profile" screen: a green header
/// (avatar + name + phone + edit), a white info card (Name/Phone/Address),
/// then a list of navigation rows to the sub-screens.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddressCubit(repo: sl())..load(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;

    // The green header runs up behind the status bar, so the bar is painted
    // green rather than the page background. This overrides the shell's
    // theme-based overlay style for this tab only, and forces light glyphs —
    // they'd otherwise be dark and invisible on the green in light mode.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: AppColors.primary, // Android paints this
        statusBarIconBrightness: Brightness.light, // Android
        statusBarBrightness: Brightness.dark, // iOS
      ),
      child: Scaffold(
        backgroundColor: context.bg,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Header(
              name: user?.fullName ?? 'Guest',
              phone: user?.phoneNumber ?? '',
            ),
            Transform.translate(
              offset: const Offset(0, -36),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _InfoCard(
                  name: user?.fullName ?? 'Guest',
                  phone: user?.phoneNumber ?? '—',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                children: [
                  // Accounts created before email was required have none, and
                  // without one they get no receipts and no sign-in fallback.
                  AddEmailBanner(user: user),
                  _NavRow(
                    icon: Icons.person_outline,
                    label: 'Edit Profile',
                    subtitle: 'Your name, phone number and email',
                    onTap: () {
                      if (user != null) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => EditProfileScreen(user: user),
                          ),
                        );
                      }
                    },
                  ),
                  _NavRow(
                    icon: Icons.receipt_long_outlined,
                    label: 'Order History',
                    subtitle: 'Track deliveries and past orders',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const OrdersScreen()),
                    ),
                  ),
                  _NavRow(
                    icon: Icons.payments_outlined,
                    label: 'Payment Methods',
                    subtitle: 'Cards and mobile money you pay with',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const PaymentMethodsScreen(),
                      ),
                    ),
                  ),
                  _NavRow(
                    icon: Icons.help_outline,
                    label: 'Help & Support',
                    subtitle: 'Get in touch if something goes wrong',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const HelpSupportScreen(),
                      ),
                    ),
                  ),
                  _NavRow(
                    icon: Icons.settings_outlined,
                    label: 'App Settings',
                    subtitle: 'Appearance and notifications',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                    isLast: true,
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                      ),
                      onPressed: () async {
                        final bloc = context.read<AuthBloc>();
                        if (await confirmLogout(context)) {
                          bloc.add(const UserLoggedOut());
                        }
                      },
                      icon: const Icon(Icons.logout),
                      label: const Text('Log out'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.phone});
  final String name;
  final String phone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      // Pads by the status-bar inset so the green fills the bar behind it.
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 12,
        20,
        64,
      ),
      decoration: const BoxDecoration(color: AppColors.primary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Builder(
                builder: (ctx) => InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {
                    final s = ctx.read<AuthBloc>().state;
                    if (s is Authenticated) {
                      Navigator.of(ctx).push(
                        MaterialPageRoute(
                          builder: (_) => EditProfileScreen(user: s.user),
                        ),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 36),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    phone,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 14.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.name, required this.phone});
  final String name;
  final String phone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          _row(context, Icons.person_outline, 'Name', name),
          const Divider(height: 1),
          _row(context, Icons.call_outlined, 'Phone', phone),
          const Divider(height: 1),
          BlocBuilder<AddressCubit, AddressState>(
            builder: (context, state) {
              final address = state is AddressLoaded
                  ? state.defaultAddress
                  : null;
              return InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AddressesScreen()),
                ),
                child: _row(
                  context,
                  Icons.location_on_outlined,
                  'Address',
                  address?.oneLine.isNotEmpty == true
                      ? address!.oneLine
                      : 'No address added',
                  trailing: Icon(
                    Icons.chevron_right,
                    color: context.textDisabled,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    IconData icon,
    String label,
    String value, {
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: context.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
    this.isLast = false,
  });

  final IconData icon;
  final String label;

  /// One line saying what sits behind the row. Every row carries one — a
  /// label alone makes the reader open a screen to find out whether it was
  /// the one they wanted.
  final String? subtitle;

  final VoidCallback onTap;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Material(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: context.icon),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: 12,
                            color: context.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: context.textDisabled),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
