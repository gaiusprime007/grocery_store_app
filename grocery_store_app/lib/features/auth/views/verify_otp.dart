import 'package:flutter/material.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/responsive/responsive.dart';
import '../../../views/widgets/button.dart';
import '../../../views/widgets/header.dart';
import '../../../views/widgets/text_links.dart';
import '../bloc/bloc/auth_bloc.dart';
import '../bloc/event/auth_events.dart';
import '../cubit/otp_cubit.dart';

/// 6-digit OTP entry → verify. On success it notifies [AuthBloc] and pops back
/// to the root (the AuthGate then routes to the role-appropriate home).
/// (Migrated off GetX `OtpController`.)
class VerifyOtpScreen extends StatelessWidget {
  const VerifyOtpScreen({
    super.key,
    required this.phoneNumber,
    this.emailLogin,
    this.devOtp,
    this.draft,
  });

  final String phoneNumber;

  /// Set when the code was requested by email — carried through so verify and
  /// resend use the same identifier the code was issued against.
  final String? emailLogin;

  final String? devOtp;

  /// Set when arriving from the registration screen.
  final ProfileDraft? draft;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OtpCubit(
        repo: sl(),
        phoneNumber: phoneNumber,
        emailLogin: emailLogin,
        draft: draft,
      ),
      child: _OtpView(phoneNumber: emailLogin ?? phoneNumber, devOtp: devOtp),
    );
  }
}

class _OtpView extends StatefulWidget {
  const _OtpView({required this.phoneNumber, this.devOtp});
  final String phoneNumber;
  final String? devOtp;

  @override
  State<_OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<_OtpView> {
  final _otp = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Convenience for the demo backend that echoes the OTP.
    if (widget.devOtp != null && widget.devOtp!.isNotEmpty) {
      _otp.text = widget.devOtp!;
    }
  }

  @override
  void dispose() {
    _otp.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: BlocConsumer<OtpCubit, OtpState>(
          listener: (context, state) {
            if (state is OtpVerified) {
              context.read<AuthBloc>().add(UserLoggedIn(state.user));
              Navigator.of(context).popUntil((r) => r.isFirst);
            } else if (state is OtpFailure) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(content: Text(state.message)));
            } else if (state is OtpResent) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('A new code has been sent.')),
              );
            }
          },
          builder: (context, state) {
            final loading = state is OtpVerifying;
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.pagePadding(context),
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const HeaderWidget(
                        label: 'Verify your number',
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Enter the code we sent to ${widget.phoneNumber}',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: context.textSecondary),
                      ),
                      const SizedBox(height: 36),
                      PinCodeTextField(
                        appContext: context,
                        length: 6,
                        controller: _otp,
                        // We own _otp's lifecycle (disposed in our State).
                        // Without this, pin_code_fields disposes it too →
                        // "used after being disposed".
                        autoDisposeControllers: false,
                        keyboardType: TextInputType.number,
                        animationType: AnimationType.fade,
                        enableActiveFill: true,
                        onChanged: (_) {},
                        onCompleted: (code) =>
                            context.read<OtpCubit>().verify(code),
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          borderRadius: BorderRadius.circular(12),
                          fieldHeight: 52,
                          fieldWidth: 46,
                          activeColor: AppColors.primary,
                          selectedColor: AppColors.primary,
                          inactiveColor: context.border,
                          activeFillColor: context.surface,
                          selectedFillColor: context.surface,
                          inactiveFillColor: context.surface,
                        ),
                      ),
                      const SizedBox(height: 24),
                      CustomButton(
                        onPressed: loading
                            ? null
                            : () => context.read<OtpCubit>().verify(_otp.text),
                        isLoading: loading,
                        child: const Text(
                          'Verify & Continue',
                          style: TextStyle(color: Colors.white, fontSize: 16),
                        ),
                      ),
                      const SizedBox(height: 20),
                      HyperlinkWidget(
                        caption: "Didn't get it?",
                        label: 'Resend code',
                        onTapped: () => context.read<OtpCubit>().resend(),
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
