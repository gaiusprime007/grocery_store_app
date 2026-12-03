import 'package:flutter/material.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/payment_cubit.dart';
import 'payment_result_listener.dart';

/// Card entry — collected in our own UI and sent straight to Paystack's
/// Charge API via our backend. Card fields are never persisted or logged
/// (see ApiLogInterceptor's redaction).
class CardPaymentScreen extends StatefulWidget {
  const CardPaymentScreen({super.key});

  @override
  State<CardPaymentScreen> createState() => _CardPaymentScreenState();
}

class _CardPaymentScreenState extends State<CardPaymentScreen> {
  final _number = TextEditingController();
  final _cvv = TextEditingController();
  final _month = TextEditingController();
  final _year = TextEditingController();

  @override
  void dispose() {
    _number.dispose();
    _cvv.dispose();
    _month.dispose();
    _year.dispose();
    super.dispose();
  }

  bool get _valid =>
      _number.text.replaceAll(' ', '').length >= 12 &&
      _cvv.text.length >= 3 &&
      _month.text.length == 2 &&
      _year.text.length >= 2;

  void _pay(BuildContext context) {
    if (!_valid) return;
    context.read<PaymentCubit>().payWithCard(
      number: _number.text.replaceAll(' ', ''),
      cvv: _cvv.text,
      expiryMonth: _month.text,
      expiryYear: _year.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PaymentResultListener(
      child: Scaffold(
        appBar: AppBar(title: const Text('Card details')),
        body: SafeArea(
          child: BlocBuilder<PaymentCubit, PaymentState>(
            builder: (context, state) {
              final busy = state is PaymentProcessing;
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _number,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      maxLength: 19,
                      decoration: const InputDecoration(
                        labelText: 'Card number',
                        prefixIcon: Icon(Icons.credit_card),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _month,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            maxLength: 2,
                            decoration: const InputDecoration(
                              labelText: 'MM',
                              counterText: '',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _year,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            maxLength: 4,
                            decoration: const InputDecoration(
                              labelText: 'YY',
                              counterText: '',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _cvv,
                            keyboardType: TextInputType.number,
                            obscureText: true,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            maxLength: 4,
                            decoration: const InputDecoration(
                              labelText: 'CVV',
                              counterText: '',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your card details are sent directly and securely to Paystack. '
                      'We never store your card number or CVV.',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: (busy || !_valid) ? null : () => _pay(context),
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
