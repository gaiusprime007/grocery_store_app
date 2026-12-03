import 'package:flutter/material.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/phone.dart';
import '../../../core/widgets/leaf_logo.dart';
import '../../../core/widgets/phone_field.dart';
import '../../../views/widgets/button.dart';
import '../../../views/widgets/text_links.dart';
import '../cubit/login_cubit.dart';
import 'register.dart';
import 'verify_otp.dart';

/// Phone-number entry → requests an OTP. (Migrated off GetX `AuthController`
/// to `LoginCubit`; navigation via `Navigator.push`.)
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(repo: sl()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _email = TextEditingController();

  /// Phone is the account's identity and the default way in. Email is the
  /// alternate route for someone who has changed SIM, is out of signal range,
  /// or simply remembers their email — it resolves to the same account.
  bool _useEmail = false;

  @override
  void dispose() {
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  String? _emailV(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'Required';
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    return ok ? null : 'Enter a valid email';
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    if (_useEmail) {
      context.read<LoginCubit>().requestOtp('', email: _email.text.trim());
      return;
    }
    context.read<LoginCubit>().requestOtp(Phone.toE164(_phone.text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.surface,
      body: SafeArea(
        child: BlocConsumer<LoginCubit, LoginState>(
          listenWhen: (p, c) => c is LoginOtpSent || c is LoginFailure,
          listener: (context, state) {
            if (state is LoginOtpSent) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => VerifyOtpScreen(
                    phoneNumber: state.phoneNumber,
                    emailLogin: state.emailLogin,
                    devOtp: state.devOtp,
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
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      const LeafLogo(size: 104),
                      const SizedBox(height: 20),
                      Text(
                        'Welcome to\nGrocery Store',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Fresh farm products delivered to your door',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: context.textSecondary,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 36),
                      Form(
                        key: _formKey,
                        child: _useEmail
                            ? TextFormField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [AutofillHints.email],
                                validator: _emailV,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                ),
                              )
                            : PhoneField(controller: _phone),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: loading
                            ? null
                            : () => setState(() => _useEmail = !_useEmail),
                        child: Text(
                          _useEmail
                              ? 'Use my phone number instead'
                              : 'Use my email instead',
                        ),
                      ),
                      const SizedBox(height: 28),
                      CustomButton(
                        onPressed: loading ? null : _submit,
                        isLoading: loading,
                        child: const Text(
                          'Send code',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        _useEmail
                            ? "We'll email you a one-time code to sign in."
                            : "We'll text you a one-time code to sign in.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: context.textDisabled,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 24),
                      HyperlinkWidget(
                        caption: 'New here?',
                        label: 'Create an account',
                        onTapped: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RegisterScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
