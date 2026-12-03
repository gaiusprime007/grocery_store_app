import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../constants/app_colors.dart';
import '../cart/cubit/cart_cubit.dart';
import '../cart/views/cart_screen.dart';
import '../orders/views/orders_screen.dart';
import '../profile/views/profile_screen.dart';
import '../store/views/store_screen.dart';

/// Home for customers. [CartCubit] is provided app-wide (in `app.dart`, above
/// the Navigator) so it stays reachable from screens pushed on top of this
/// shell too — e.g. "Add to Cart" on a product's details screen.
class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _index = 0;

  static const _tabs = [
    StoreScreen(),
    CartScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // The tab screens have no AppBar, so nothing else sets the status-bar
    // glyph brightness for them — without this it stays dark on the dark
    // theme's black.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.overlayStyle,
      child: Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
        buildWhen: (p, c) => c is CartLoaded || c is CartLoading,
        builder: (context, state) {
          final count = state is CartLoaded ? state.cart.itemCount : 0;
          return _BottomNavBar(
            index: _index,
            cartCount: count,
            onChanged: (i) => setState(() => _index = i),
          );
        },
      ),
      ),
    );
  }
}

/// Flat iOS-style tab bar — plain icon + label, tinted green when selected,
/// no Material pill indicator, thin top divider.
class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar({
    required this.index,
    required this.cartCount,
    required this.onChanged,
  });

  final int index;
  final int cartCount;
  final ValueChanged<int> onChanged;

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
              _NavItem(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: 'Home',
                selected: index == 0,
                onTap: () => onChanged(0),
              ),
              _NavItem(
                icon: Icons.shopping_cart_outlined,
                selectedIcon: Icons.shopping_cart,
                label: 'Cart',
                selected: index == 1,
                badgeCount: cartCount,
                onTap: () => onChanged(1),
              ),
              _NavItem(
                icon: Icons.receipt_long_outlined,
                selectedIcon: Icons.receipt_long,
                label: 'Orders',
                selected: index == 2,
                onTap: () => onChanged(2),
              ),
              _NavItem(
                icon: Icons.person_outline,
                selectedIcon: Icons.person,
                label: 'Profile',
                selected: index == 3,
                onTap: () => onChanged(3),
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
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : context.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(selected ? selectedIcon : icon, color: color, size: 24),
                if (badgeCount > 0)
                  Positioned(
                    right: -8,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      constraints: const BoxConstraints(minWidth: 16),
                      decoration: const BoxDecoration(
                        color: AppColors.error,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$badgeCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w400),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11.5,              ),
            ),
          ],
        ),
      ),
    );
  }
}
