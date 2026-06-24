import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/responsive/responsive.dart';
import '../../auth/bloc/bloc/auth_bloc.dart';
import '../../auth/bloc/event/auth_events.dart';
import '../../auth/bloc/state/auth_state.dart';
import '../cubit/admin_categories_cubit.dart';
import '../cubit/admin_inventory_cubit.dart';
import '../cubit/admin_orders_cubit.dart';
import '../cubit/admin_products_cubit.dart';
import 'admin_categories_screen.dart';
import 'admin_dashboard.dart';
import 'admin_inventory_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_products_screen.dart';
import 'admin_profile_screen.dart';

/// Admin home — a sidebar dashboard (Farm House design). Provides all admin
/// cubits to the section screens. Responsive: persistent rail on wide screens,
/// a drawer on phones.
class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AdminProductsCubit(repo: sl())..load()),
        BlocProvider(create: (_) => AdminOrdersCubit(repo: sl())..load()),
        BlocProvider(create: (_) => AdminInventoryCubit(repo: sl())..load()),
        BlocProvider(create: (_) => AdminCategoriesCubit(repo: sl())..load()),
      ],
      child: const _AdminView(),
    );
  }
}

class _AdminNavItem {
  const _AdminNavItem(this.label, this.icon, this.screen);
  final String label;
  final IconData icon;
  final Widget screen;
}

const _navItems = <_AdminNavItem>[
  _AdminNavItem('Dashboard', Icons.dashboard_outlined, AdminDashboard()),
  _AdminNavItem('Products', Icons.inventory_2_outlined, AdminProductsScreen()),
  _AdminNavItem('Inventory', Icons.warehouse_outlined, AdminInventoryScreen()),
  _AdminNavItem('Orders', Icons.receipt_long_outlined, AdminOrdersScreen()),
  _AdminNavItem('Categories', Icons.category_outlined, AdminCategoriesScreen()),
  _AdminNavItem('Settings', Icons.settings_outlined, AdminProfileScreen()),
];

class _AdminView extends StatefulWidget {
  const _AdminView();
  @override
  State<_AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<_AdminView> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final wide = !Responsive.isMobile(context);
    final body = IndexedStack(
      index: _index,
      children: _navItems.map((e) => e.screen).toList(),
    );

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            _Sidebar(
              index: _index,
              onSelect: (i) => setState(() => _index = i),
              extended: Responsive.isDesktop(context),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_navItems[_index].label),
        backgroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: SafeArea(
          child: _Sidebar(
            index: _index,
            extended: true,
            onSelect: (i) {
              setState(() => _index = i);
              Navigator.of(context).pop();
            },
          ),
        ),
      ),
      body: body,
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.index,
    required this.onSelect,
    required this.extended,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final bool extended;

  @override
  Widget build(BuildContext context) {
    final user = switch (context.watch<AuthBloc>().state) {
      Authenticated a => a.user,
      _ => null,
    };

    return Container(
      width: extended ? 240 : 80,
      color: const Color(0xFF0E2A1B),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.eco, color: Colors.white),
                ),
                if (extended) ...[
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('GroceryStore',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (var i = 0; i < _navItems.length; i++)
                  _tile(_navItems[i], i == index, () => onSelect(i)),
              ],
            ),
          ),
          const Divider(color: Colors.white24, height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.white70),
            title: extended
                ? const Text('Log out',
                    style: TextStyle(color: Colors.white70))
                : null,
            onTap: () => context.read<AuthBloc>().add(const UserLoggedOut()),
          ),
          if (extended && user != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                user.fullName,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _tile(_AdminNavItem item, bool selected, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(item.icon,
            color: selected ? Colors.white : Colors.white70),
        title: extended
            ? Text(item.label,
                style: TextStyle(
                    color: selected ? Colors.white : Colors.white70,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400))
            : null,
        onTap: onTap,
      ),
    );
  }
}
