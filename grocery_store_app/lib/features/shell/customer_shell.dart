import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../constants/app_colors.dart';
import '../../core/di/locator.dart';
import '../cart/cubit/cart_cubit.dart';
import '../cart/views/cart_screen.dart';
import '../orders/views/orders_screen.dart';
import '../profile/views/profile_screen.dart';
import '../store/views/store_screen.dart';

/// Home for customers. Owns the app-wide [CartCubit] so the badge and the
/// store/cart screens stay in sync across tabs.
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
    return BlocProvider(
      create: (_) => CartCubit(repo: sl())..load(),
      child: Scaffold(
        body: IndexedStack(index: _index, children: _tabs),
        bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
          buildWhen: (p, c) => c is CartLoaded || c is CartLoading,
          builder: (context, state) {
            final count =
                state is CartLoaded ? state.cart.itemCount : 0;
            return NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                const NavigationDestination(
                    icon: Icon(Icons.storefront_outlined),
                    selectedIcon: Icon(Icons.storefront),
                    label: 'Store'),
                NavigationDestination(
                    icon: Badge(
                      isLabelVisible: count > 0,
                      label: Text('$count'),
                      child: const Icon(Icons.shopping_cart_outlined),
                    ),
                    selectedIcon: Badge(
                      isLabelVisible: count > 0,
                      label: Text('$count'),
                      child: const Icon(Icons.shopping_cart),
                    ),
                    label: 'Cart'),
                const NavigationDestination(
                    icon: Icon(Icons.receipt_long_outlined),
                    selectedIcon: Icon(Icons.receipt_long),
                    label: 'Orders'),
                const NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    selectedIcon: Icon(Icons.person),
                    label: 'Profile'),
              ],
              indicatorColor: AppColors.primary.withValues(alpha: 0.15),
            );
          },
        ),
      ),
    );
  }
}
