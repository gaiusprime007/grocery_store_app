import 'package:flutter/material.dart';
import '../../notifications/data/notification_stream.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../cubit/admin_categories_cubit.dart';
import '../cubit/admin_inventory_cubit.dart';
import '../cubit/admin_orders_cubit.dart';
import '../cubit/admin_products_cubit.dart';
import 'admin_dashboard.dart';
import 'admin_orders_screen.dart';
import 'admin_products_screen.dart';
import 'admin_profile_screen.dart';

/// Farm home. Provides every farm cubit above the tab views so state survives
/// tab switches (an IndexedStack keeps each screen alive).
///
/// Replaces the old dark sidebar/drawer with a flat bottom tab bar matching
/// the customer shell — same interaction model, same spacing, on every screen
/// size. Categories moved off the tab bar into the Profile/settings area since
/// it's a rarely-used, platform-level concern.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AdminProductsCubit(repo: sl())..load()),
        BlocProvider(
          create: (_) => AdminOrdersCubit(
            repo: sl(),
            liveStream: sl.isRegistered<NotificationStream>()
                ? sl<NotificationStream>()
                : null,
          )..load(),
        ),
        BlocProvider(create: (_) => AdminInventoryCubit(repo: sl())..load()),
        BlocProvider(create: (_) => AdminCategoriesCubit(repo: sl())..load()),
      ],
      child: const _AdminView(),
    );
  }
}

class _AdminView extends StatefulWidget {
  const _AdminView();
  @override
  State<_AdminView> createState() => _AdminViewState();
}

/// Lets a tab ask the shell to switch tabs.
///
/// The dashboard's summaries are shortcuts into the other tabs — tapping
/// "3 products out of stock" should land on Products — but a tab has no way
/// to reach the shell's state on its own.
class AdminShellScope extends InheritedWidget {
  const AdminShellScope({
    super.key,
    required this.goToTab,
    required super.child,
  });

  final void Function(int index) goToTab;

  /// Tab indexes, so callers don't pass bare numbers around.
  static const dashboard = 0;
  static const products = 1;
  static const orders = 2;
  static const profile = 3;

  static AdminShellScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AdminShellScope>();

  @override
  bool updateShouldNotify(AdminShellScope old) => false;
}

class _AdminViewState extends State<_AdminView> {
  int _index = 0;

  static const _tabs = <Widget>[
    AdminDashboard(),
    AdminProductsScreen(),
    AdminOrdersScreen(),
    // Stock is no longer its own tab — the counter lives on the product it
    // belongs to (AdminProductDetailsScreen).
    //   AdminInventoryScreen(),
    AdminProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.overlayStyle,
      child: AdminShellScope(
        goToTab: (i) => setState(() => _index = i),
        child: Scaffold(
          backgroundColor: context.bg,
          body: IndexedStack(index: _index, children: _tabs),
          bottomNavigationBar: _FarmNavBar(
            index: _index,
            onChanged: (i) => setState(() => _index = i),
          ),
        ),
      ),
    );
  }
}

class _FarmNavBar extends StatelessWidget {
  const _FarmNavBar({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const _items = <({IconData icon, IconData active, String label})>[
    (
      icon: Icons.grid_view_outlined,
      active: Icons.grid_view_rounded,
      label: 'Overview',
    ),
    (
      icon: Icons.inventory_2_outlined,
      active: Icons.inventory_2,
      label: 'Products',
    ),
    (
      icon: Icons.receipt_long_outlined,
      active: Icons.receipt_long,
      label: 'Orders',
    ),
    (icon: Icons.person_outline, active: Icons.person, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.surface,
        border: Border(top: BorderSide(color: context.divider)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 58,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                _NavItem(
                  item: _items[i],
                  selected: i == index,
                  onTap: () => onChanged(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ({IconData icon, IconData active, String label}) item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : context.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? item.active : item.icon, color: color, size: 23),
            const SizedBox(height: 4),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
