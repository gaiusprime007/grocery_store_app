import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'constants/app_theme.dart';
import 'core/di/locator.dart';
import 'core/theme/theme_cubit.dart';
import 'features/notifications/data/notification_stream.dart';
import 'features/admin/views/admin_shell.dart';
import 'features/auth/bloc/bloc/auth_bloc.dart';
import 'features/auth/bloc/event/auth_events.dart';
import 'features/auth/bloc/state/auth_state.dart';
import 'features/auth/views/login.dart';
import 'features/auth/views/splash_screen.dart';
import 'features/cart/cubit/cart_cubit.dart';
import 'features/shell/customer_shell.dart';

/// Root. (Migrated off `GetMaterialApp`; routing is now plain `Navigator` and
/// a role-based [AuthGate].)
///
/// [CartCubit] is provided here — **above the app's Navigator** — rather than
/// inside [CustomerShell]. `Navigator.push` (used throughout, e.g. opening a
/// product's details from the store list) resolves to this single root
/// Navigator, so a pushed route is a *sibling* of CustomerShell in the tree,
/// not a descendant of any provider scoped inside it. Any cubit a pushed
/// screen needs (like Add to Cart on the details screen) has to live above
/// this Navigator to be reachable.
class MyApp extends StatelessWidget {
  const MyApp({super.key});
  

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthBloc(repo: sl())..add(const AppStarted()),
        ),
        BlocProvider(create: (_) => CartCubit(repo: sl())),
        // Appearance (Light / Dark / System), persisted across launches.
        BlocProvider(create: (_) => ThemeCubit(store: sl())),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'GroceryStore',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}

/// Decides what the user sees based on session + role.
///   AuthUnknown      → splash
///   Unauthenticated  → login (with a one-time session-expiry message)
///   Authenticated    → admin dashboard OR customer storefront
///
/// The splash always shows for at least [_minSplash] on launch, then routing
/// continues — even if the session resolves instantly.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  static const _minSplash = Duration(milliseconds: 2000);
  bool _splashDone = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(_minSplash, () {
      if (mounted) setState(() => _splashDone = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (prev, curr) =>
          curr is Authenticated ||
          (curr is Unauthenticated && prev is! Unauthenticated),
      listener: (context, state) {
        // Keep the app-wide cart in sync with the session: load it for a
        // signed-in customer, clear it on logout so the next login starts fresh.
        if (state is Authenticated) {
          // Live updates matter to both roles — a farm needs new orders to
          // arrive without a manual refresh just as much as a customer needs
          // status changes. (This used to be inside the customer-only branch,
          // so a signed-in farm never opened the socket at all.)
          sl<NotificationStream>().connect();
        }
        if (state is Authenticated && !state.user.isAdmin) {
          context.read<CartCubit>().load();
        } else if (state is Unauthenticated) {
          context.read<CartCubit>().reset();
          // Drop the live socket — its token is gone, and reconnect attempts
          // with a stale token would just loop.
          sl<NotificationStream>().disconnect();
          if (state.message != null) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message!)));
          }
        }
      },
      builder: (context, state) {
        // Hold the splash until the minimum time has elapsed AND the session
        // has resolved.
        if (!_splashDone || state is AuthUnknown) {
          return const SplashScreen();
        }
        return switch (state) {
          Unauthenticated() => const LoginScreen(),
          Authenticated(:final user) =>
            user.isAdmin ? const AdminShell() : const CustomerShell(),
          AuthUnknown() => const SplashScreen(),
        };
      },
    );
  }
}
