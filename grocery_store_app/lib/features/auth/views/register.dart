import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/phone.dart';
import '../../../core/widgets/phone_field.dart';
import '../../../models/auth_model/user_model.dart';
import '../../../views/widgets/button.dart';
import '../../../views/widgets/header.dart';
import '../cubit/login_cubit.dart';
import '../cubit/otp_cubit.dart';
import 'verify_otp.dart';

/// Registration — collects the customer's name + email, then verifies their
/// phone via OTP (the same unified auth flow). The profile is persisted after
/// verification (local-first until the backend ships a register/profile API).
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(repo: sl()),
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();
  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();

  /// Account type: customer = shopper, admin = farm/seller. Drives routing
  /// and which backend endpoints apply.
  UserRole _role = UserRole.customer;

  @override
  void dispose() {
    for (final c in [_first, _last, _email, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  String? _emailV(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return null; // email optional
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    return ok ? null : 'Enter a valid email';
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<LoginCubit>().requestOtp(Phone.toE164(_phone.text));
  }

  ProfileDraft get _draft => ProfileDraft(
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        email: _email.text.trim().isEmpty ? null : _email.text.trim(),
        role: _role,
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: BlocConsumer<LoginCubit, LoginState>(
          listenWhen: (p, c) => c is LoginOtpSent || c is LoginFailure,
          listener: (context, state) {
            if (state is LoginOtpSent) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => VerifyOtpScreen(
                    phoneNumber: state.phoneNumber,
                    devOtp: state.devOtp,
                    draft: _draft,
                  ),
                ),
              );
            } else if (state is LoginFailure) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            final loading = state is LoginSubmitting;
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.pagePadding(context),
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const HeaderWidget(
                          label: 'Welcome to GroceryStore',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tell us a bit about you to get started.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 20),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text('I want to…',
                              style: TextStyle(fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _accountCard(
                              role: UserRole.customer,
                              icon: Icons.shopping_basket_outlined,
                              title: 'Shop',
                              subtitle: 'Buy fresh produce',
                            ),
                            const SizedBox(width: 12),
                            _accountCard(
                              role: UserRole.admin,
                              icon: Icons.agriculture_outlined,
                              title: 'Sell',
                              subtitle: 'Run a farm store',
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _field(_first, 'First name', validator: _req),
                        _field(_last, 'Last name', validator: _req),
                        _field(_email, 'Email (optional)',
                            keyboard: TextInputType.emailAddress,
                            validator: _emailV),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: PhoneField(controller: _phone),
                        ),
                        const SizedBox(height: 16),
                        CustomButton(
                          onPressed: loading ? null : _submit,
                          isLoading: loading,
                          child: const Text('Continue',
                              style: TextStyle(color: Colors.white, fontSize: 16)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _accountCard({
    required UserRole role,
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final selected = _role == role;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _role = role),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.08)
                : Colors.white,
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.6 : 1,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon,
                  color: selected ? AppColors.primary : AppColors.textSecondary),
              const SizedBox(height: 8),
              Text(title,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textPrimary)),
              Text(subtitle,
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c,
        keyboardType: keyboard,
        validator: validator,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
