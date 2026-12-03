import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../cubit/payment_cubit.dart';
import '../data/charge_repository.dart';
import 'payment_result_listener.dart';

/// Paystack's Ghana test mobile-money number — auto-approves in test mode.
/// Verified live against Paystack's sandbox for all three networks (MTN,
/// Vodafone, AirtelTigo) — same number works regardless of provider selected.
const _kTestMomoNumber = '0551234987';

/// Mobile money: pick the network Paystack offers (MTN / Vodafone /
/// AirtelTigo) and the wallet phone number, then charge — this completes
/// offline via a USSD/app prompt on the customer's phone.
class MomoPaymentScreen extends StatefulWidget {
  const MomoPaymentScreen({super.key});

  @override
  State<MomoPaymentScreen> createState() => _MomoPaymentScreenState();
}

class _MomoPaymentScreenState extends State<MomoPaymentScreen> {
  MomoProvider _provider = MomoProvider.mtn;
  late final _phone = TextEditingController(
    text: kDebugMode ? _kTestMomoNumber : '',
  );

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  bool get _valid => _phone.text.trim().length >= 9;

  @override
  Widget build(BuildContext context) {
    return PaymentResultListener(
      onAwaitingOffline: (context, state) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<PaymentCubit>(),
              child: _MomoAwaitingScreen(state: state),
            ),
          ),
        );
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Mobile Money')),
        body: SafeArea(
          child: BlocBuilder<PaymentCubit, PaymentState>(
            builder: (context, state) {
              final busy = state is PaymentProcessing;
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Network provider',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    for (final p in MomoProvider.values)
                      RadioListTile<MomoProvider>(
                        value: p,
                        groupValue: _provider,
                        onChanged: (v) => setState(() => _provider = v!),
                        title: Text(p.label),
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.primary,
                      ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: 'Mobile money number',
                        prefixIcon: const Icon(Icons.phone_iphone),
                        helperText: kDebugMode
                            ? 'Pre-filled with Paystack\'s test number ($_kTestMomoNumber) — auto-approves in test mode'
                            : null,
                        helperMaxLines: 2,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: (busy || !_valid)
                          ? null
                          : () => context.read<PaymentCubit>().payWithMomo(
                              phone: _phone.text.trim(),
                              provider: _provider,
                            ),
                      child: busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Pay now'),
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

/// Shown once the mobile money charge is pending — the customer approves via
/// a prompt on their phone. Polls status so the app can pick up completion.
class _MomoAwaitingScreen extends StatefulWidget {
  const _MomoAwaitingScreen({required this.state});
  final PaymentAwaitingOffline state;

  @override
  State<_MomoAwaitingScreen> createState() => _MomoAwaitingScreenState();
}

class _MomoAwaitingScreenState extends State<_MomoAwaitingScreen> {
  @override
  Widget build(BuildContext context) {
    return PaymentResultListener(
      child: Scaffold(
        appBar: AppBar(title: const Text('Approve payment')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.phone_iphone,
                  size: 64,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Check your phone for a prompt to approve this payment.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                ),
                const SizedBox(height: 24),
                OutlinedButton(
                  onPressed: () => context.read<PaymentCubit>().checkStatus(
                    widget.state.reference,
                    method: 'wallet',
                  ),
                  child: const Text("I've approved — check status"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
