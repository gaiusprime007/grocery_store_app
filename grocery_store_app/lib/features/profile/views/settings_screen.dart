import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/theme/theme_cubit.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // In-session only — no dedicated backend/local-store field for this yet.
  bool _pushNotifications = true;
  bool _orderUpdates = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'Appearance',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
            ),
            const SizedBox(height: 8),
            _card(
              child: BlocBuilder<ThemeCubit, ThemeMode>(
                builder: (context, mode) {
                  return Column(
                    children: [
                      for (final m in ThemeMode.values) ...[
                        if (m != ThemeMode.values.first)
                          const Divider(height: 1),
                        RadioListTile<ThemeMode>(
                          value: m,
                          groupValue: mode,
                          onChanged: (v) {
                            if (v != null) {
                              context.read<ThemeCubit>().setMode(v);
                            }
                          },
                          contentPadding: EdgeInsets.zero,
                          activeColor: AppColors.primary,
                          secondary: Icon(m.icon, color: AppColors.primary),
                          title: Text(m.label),
                          subtitle: Text(
                            m.description,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Notifications',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
            ),
            const SizedBox(height: 8),
            _card(
              child: Column(
                children: [
                  SwitchListTile(
                    value: _pushNotifications,
                    onChanged: (v) => setState(() => _pushNotifications = v),
                    title: const Text('Push notifications'),
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: AppColors.primary,
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: _orderUpdates,
                    onChanged: (v) => setState(() => _orderUpdates = v),
                    title: const Text('Order status updates'),
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: AppColors.primary,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'About',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
            ),
            const SizedBox(height: 8),
            _card(
              child: const ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('App version'),
                trailing: Text('1.0.0'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        // Was hardcoded white — follow the theme so it turns black in dark.
        //   color: context.surface,
        color:
            Theme.of(context).cardTheme.color ??
            Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}
