import 'package:flutter/material.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/theme_x.dart';
import '../../../models/auth_model/user_model.dart';
import '../../auth/bloc/bloc/auth_bloc.dart';
import '../../auth/bloc/event/auth_events.dart';
import '../../auth/data/auth_repository.dart';

/// Asks for an email address when the account hasn't got one.
///
/// An email is now required at sign-up, but the accounts that existed before
/// that rule have none — and without one they get no payment receipt, no
/// refund notice, and no way to receive a sign-in code when SMS doesn't
/// arrive. So the ask is made where they'll see it, with the reason attached,
/// rather than left to a settings screen nobody opens.
///
/// Shows nothing once there is an address, so it disappears the moment it is
/// answered and never nags an account that is already set up.
class AddEmailBanner extends StatefulWidget {
  const AddEmailBanner({super.key, required this.user, this.isFarm = false});

  final UserModel? user;
  final bool isFarm;

  @override
  State<AddEmailBanner> createState() => _AddEmailBannerState();
}

class _AddEmailBannerState extends State<AddEmailBanner> {
  bool _saving = false;

  bool get _needed {
    final email = widget.user?.email?.trim() ?? '';
    return widget.user != null && email.isEmpty;
  }

  Future<void> _collect() async {
    final controller = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final email = await showDialog<String>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: const Text('Add your email'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isFarm
                    ? 'We use it to send you order and payout notices, and to '
                          'get you a sign-in code if a text never arrives.'
                    : 'We use it to send your receipts, and to get you a '
                          'sign-in code if a text never arrives.',
                style: TextStyle(fontSize: 13, color: context.textSecondary),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) {
                  final value = (v ?? '').trim();
                  if (value.isEmpty) return 'Required';
                  final ok = RegExp(
                    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                  ).hasMatch(value);
                  return ok ? null : 'Enter a valid email';
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dctx, controller.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (email == null || email.isEmpty) return;

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final bloc = context.read<AuthBloc>();
    try {
      final updated = await sl<AuthRepository>().updateProfile(email: email);
      // Refreshing the session is what makes this banner disappear — it reads
      // the user straight off AuthBloc.
      bloc.add(UserLoggedIn(updated.copyWith(role: widget.user!.role)));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Email saved.')));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_needed) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.45)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: _saving ? null : _collect,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.alternate_email,
                  color: AppColors.warning,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add your email address',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        widget.isFarm
                            ? 'So we can send order and payout notices — and '
                                  'reach you with a sign-in code if a text '
                                  'never arrives.'
                            : 'So we can send your receipts — and reach you '
                                  'with a sign-in code if a text never '
                                  'arrives.',
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.35,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_saving)
                  const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Icon(
                    Icons.chevron_right,
                    color: context.textSecondary,
                    size: 20,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
