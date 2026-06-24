import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'constants/app_theme.dart';
import 'core/di/locator.dart';
import 'features/admin/views/admin_shell.dart';
import 'features/auth/bloc/bloc/auth_bloc.dart';
import 'features/auth/bloc/event/auth_events.dart';
import 'features/auth/bloc/state/auth_state.dart';
import 'features/auth/views/login.dart';
import 'features/auth/views/splash_screen.dart';
import 'features/shell/customer_shell.dart';

/// Root. (Migrated off `GetMaterialApp`; routing is now plain `Navigator` and
/// a role-based [AuthGate].)
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(repo: sl())..add(const AppStarted()),
      child: MaterialApp(
        title: 'GroceryStore',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const AuthGate(),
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
          curr is Unauthenticated && curr.message != null,
      listener: (context, state) {
        if (state is Unauthenticated && state.message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message!)));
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
