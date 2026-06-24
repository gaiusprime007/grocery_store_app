import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/responsive/responsive.dart';
import '../../../core/utils/phone.dart';
import '../../../core/widgets/phone_field.dart';
import '../../../views/widgets/button.dart';
import '../../../views/widgets/header.dart';
import '../../../views/widgets/logo.dart';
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

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<LoginCubit>().requestOtp(Phone.toE164(_phone.text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
                      const Logo(
                        imageUrl: 'assets/images/logo_main.png',
                        radius: 64,
                      ),
                      const SizedBox(height: 16),
                      const HeaderWidget(
                        label: 'GroceryStore',
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Fresh farm products delivered to your door',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 40),
                      Form(
                        key: _formKey,
                        child: PhoneField(controller: _phone),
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
                      const Text(
                        "We'll text you a one-time code to sign in.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textDisabled,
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
