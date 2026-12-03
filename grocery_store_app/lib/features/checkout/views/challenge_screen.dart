import 'package:flutter/material.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/payment_cubit.dart';
import 'payment_result_listener.dart';

/// A card-charge challenge step Paystack asked for next: PIN, OTP, phone, or
/// birthday. Submits back through the same [PaymentCubit], which may return
/// another challenge, a success, or a failure.
class ChallengeScreen extends StatefulWidget {
  const ChallengeScreen({super.key, required this.challenge});
  final PaymentNeedsChallenge challenge;

  @override
  State<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends State<ChallengeScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  (String title, String hint, TextInputType type, int? maxLength) get _config =>
      switch (widget.challenge.kind) {
        'pin' => ('Enter your card PIN', 'PIN', TextInputType.number, 4),
        'otp' => ('Enter the OTP sent to you', 'OTP', TextInputType.number, 8),
        'phone' => (
          'Confirm your phone number',
          'Phone number',
          TextInputType.phone,
          null,
        ),
        'birthday' => (
          'Confirm your date of birth',
          'YYYY-MM-DD',
          TextInputType.datetime,
          null,
        ),
        _ => ('Confirm', 'Value', TextInputType.text, null),
      };

  void _submit(BuildContext context) {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    final cubit = context.read<PaymentCubit>();
    final ref = widget.challenge.reference;
    switch (widget.challenge.kind) {
      case 'pin':
        cubit.submitPin(ref, value);
      case 'otp':
        cubit.submitOtp(ref, value);
      case 'phone':
        cubit.submitPhone(ref, value);
      case 'birthday':
        cubit.submitBirthday(ref, value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (title, hint, type, maxLength) = _config;
    return PaymentResultListener(
      child: Scaffold(
        appBar: AppBar(title: const Text('Verify payment')),
        body: SafeArea(
          child: BlocBuilder<PaymentCubit, PaymentState>(
            builder: (context, state) {
              final busy = state is PaymentProcessing;
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (widget.challenge.displayText != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        widget.challenge.displayText!,
                        style: TextStyle(color: context.textSecondary),
                      ),
                    ],
                    const SizedBox(height: 20),
                    TextField(
                      controller: _controller,
                      keyboardType: type,
                      obscureText: widget.challenge.kind == 'pin',
                      maxLength: maxLength,
                      inputFormatters: maxLength != null
                          ? [FilteringTextInputFormatter.digitsOnly]
                          : null,
                      decoration: InputDecoration(hintText: hint),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: busy ? null : () => _submit(context),
                      child: busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Confirm'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
