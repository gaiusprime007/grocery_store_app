import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/responsive/responsive.dart';
import '../../../models/payments/payout_method_model.dart';
import '../../auth/bloc/bloc/auth_bloc.dart';
import '../../auth/bloc/event/auth_events.dart';
import '../../auth/bloc/state/auth_state.dart';
import '../../profile/views/edit_profile_screen.dart';
import '../cubit/payout_cubit.dart';

/// Farmer/admin profile + settings: identity, payout methods, sign-out.
class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PayoutCubit(repo: sl())..load(),
      child: const _AdminProfileView(),
    );
  }
}

class _AdminProfileView extends StatelessWidget {
  const _AdminProfileView();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: EdgeInsets.all(Responsive.pagePadding(context)),
        children: [
          const Text('Settings',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
          const SizedBox(height: 20),
          _profileCard(context),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Payout methods',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              TextButton.icon(
                onPressed: () => _addPayout(context),
                icon: const Icon(Icons.add),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Where your sales proceeds are settled. Customer cards are handled '
            'securely by Paystack and never stored here.',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 12),
          const _PayoutList(),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () =>
                context.read<AuthBloc>().add(const UserLoggedOut()),
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
  }

  Widget _profileCard(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    final user = state is Authenticated ? state.user : null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.primary,
            child: Icon(Icons.storefront, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user?.fullName ?? 'Farm owner',
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
                if (user?.phoneNumber != null)
                  Text(user!.phoneNumber!,
                      style: const TextStyle(color: AppColors.textSecondary)),
                if (user?.email != null)
                  Text(user!.email!,
                      style: const TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          ),
          if (user != null)
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => EditProfileScreen(user: user),
              )),
            ),
        ],
      ),
    );
  }

  void _addPayout(BuildContext context) {
    final cubit = context.read<PayoutCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const _PayoutForm(),
      ),
    );
  }
}

class _PayoutList extends StatelessWidget {
  const _PayoutList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PayoutCubit, PayoutState>(
      builder: (context, state) {
        if (state is PayoutLoading) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is PayoutError) {
          return Text(state.message,
              style: const TextStyle(color: AppColors.error));
        }
        final methods = (state as PayoutLoaded).methods;
        if (methods.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.border),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text('No payout method added yet.',
                style: TextStyle(color: AppColors.textSecondary)),
          );
        }
        return Column(
          children: methods
              .map((m) => Card(
                    child: ListTile(
                      leading: Icon(
                        m.type == PayoutType.bank
                            ? Icons.account_balance
                            : Icons.phone_iphone,
                        color: AppColors.primary,
                      ),
                      title: Text('${m.provider} · ${m.masked}'),
                      subtitle: Text(
                        '${m.accountName} · ${m.type.label}'
                        '${m.isDefault ? ' · Default' : ''}',
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'default') {
                            context.read<PayoutCubit>().setDefault(m.id!);
                          } else if (v == 'delete') {
                            context.read<PayoutCubit>().remove(m.id!);
                          }
                        },
                        itemBuilder: (_) => [
                          if (!m.isDefault)
                            const PopupMenuItem(
                                value: 'default',
                                child: Text('Set as default')),
                          const PopupMenuItem(
                              value: 'delete', child: Text('Delete')),
                        ],
                      ),
                    ),
                  ))
              .toList(),
        );
      },
    );
  }
}

class _PayoutForm extends StatefulWidget {
  const _PayoutForm();
  @override
  State<_PayoutForm> createState() => _PayoutFormState();
}

class _PayoutFormState extends State<_PayoutForm> {
  final _formKey = GlobalKey<FormState>();
  PayoutType _type = PayoutType.bank;
  final _provider = TextEditingController();
  final _number = TextEditingController();
  final _name = TextEditingController();
  bool _default = true;

  // Common Ghana options.
  static const _banks = [
    'GCB Bank', 'Ecobank', 'Absa', 'Stanbic', 'Fidelity', 'CalBank', 'Other'
  ];
  static const _momo = ['MTN MoMo', 'Vodafone Cash', 'AirtelTigo Money'];

  @override
  void dispose() {
    for (final c in [_provider, _number, _name]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<PayoutCubit>().add(PayoutMethodModel(
          type: _type,
          provider: _provider.text.trim(),
          accountNumber: _number.text.trim(),
          accountName: _name.text.trim(),
          isDefault: _default,
        ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final options = _type == PayoutType.bank ? _banks : _momo;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Add payout method',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            SegmentedButton<PayoutType>(
              segments: const [
                ButtonSegment(
                    value: PayoutType.bank,
                    label: Text('Bank'),
                    icon: Icon(Icons.account_balance)),
                ButtonSegment(
                    value: PayoutType.mobileMoney,
                    label: Text('Mobile money'),
                    icon: Icon(Icons.phone_iphone)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _provider.clear();
              }),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue:
                  options.contains(_provider.text) ? _provider.text : null,
              decoration: InputDecoration(
                  labelText: _type == PayoutType.bank ? 'Bank' : 'Provider'),
              items: options
                  .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                  .toList(),
              validator: (v) => v == null ? 'Required' : null,
              onChanged: (v) => _provider.text = v ?? '',
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _number,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: _req,
              decoration: InputDecoration(
                labelText: _type == PayoutType.bank
                    ? 'Account number'
                    : 'Mobile money number',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _name,
              validator: _req,
              decoration: const InputDecoration(labelText: 'Account name'),
            ),
            SwitchListTile(
              value: _default,
              onChanged: (v) => setState(() => _default = v),
              title: const Text('Set as default payout'),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 8),
            ElevatedButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
