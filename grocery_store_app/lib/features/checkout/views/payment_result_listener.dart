import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/payment_cubit.dart';
import 'challenge_screen.dart';

/// Shared listener used by every payment-method screen: routes
/// [PaymentNeedsChallenge] to [ChallengeScreen], [PaymentAwaitingOffline] to
/// the given [onAwaitingOffline] builder, pops the whole payment flow with
/// the reference on [PaymentSuccess], and surfaces [PaymentFailure] as a snackbar.
class PaymentResultListener extends StatelessWidget {
  const PaymentResultListener({
    super.key,
    required this.child,
    this.onAwaitingOffline,
  });

  final Widget child;
  final void Function(BuildContext context, PaymentAwaitingOffline state)?
  onAwaitingOffline;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PaymentCubit, PaymentState>(
      listener: (context, state) {
        if (state is PaymentNeedsChallenge) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<PaymentCubit>(),
                child: ChallengeScreen(challenge: state),
              ),
            ),
          );
        } else if (state is PaymentSuccess) {
          // Collapse any pushed challenge screens back down to the method
          // screen (tagged 'payment_flow_root'), then pop it with the
          // reference — this is what PaymentMethodScreen's push awaits.
          Navigator.of(
            context,
          ).popUntil((r) => r.settings.name == 'payment_flow_root');
          Navigator.of(
            context,
          ).pop((reference: state.reference, method: state.method));
        } else if (state is PaymentFailure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.message)));
        } else if (state is PaymentAwaitingOffline &&
            onAwaitingOffline != null) {
          onAwaitingOffline!(context, state);
        }
      },
      child: child,
    );
  }
}
