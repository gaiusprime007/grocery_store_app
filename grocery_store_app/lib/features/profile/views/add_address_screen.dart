import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../models/orders/address_model.dart';
import '../../../views/widgets/button.dart';
import '../cubit/address_cubit.dart';

/// Create a delivery address. Pops `true` when saved.
class AddAddressScreen extends StatelessWidget {
  const AddAddressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddressCubit(repo: sl()),
      child: const _AddAddressView(),
    );
  }
}

class _AddAddressView extends StatefulWidget {
  const _AddAddressView();
  @override
  State<_AddAddressView> createState() => _AddAddressViewState();
}

class _AddAddressViewState extends State<_AddAddressView> {
  final _formKey = GlobalKey<FormState>();
  final _street = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _postal = TextEditingController();
  final _country = TextEditingController(text: 'Ghana');
  bool _isDefault = true;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_street, _city, _state, _postal, _country]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final address = AddressModel(
      street: _street.text.trim(),
      city: _city.text.trim(),
      state: _state.text.trim(),
      postalCode: _postal.text.trim().isEmpty ? null : _postal.text.trim(),
      country: _country.text.trim(),
      isDefault: _isDefault,
    );
    await context.read<AddressCubit>().add(address);
    if (mounted) {
      final state = context.read<AddressCubit>().state;
      if (state is AddressError) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.message)));
      } else {
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add address')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _field(_street, 'Street', validator: _required),
              _field(_city, 'City', validator: _required),
              _field(_state, 'State / Region', validator: _required),
              _field(_postal, 'Postal code (optional)'),
              _field(_country, 'Country', validator: _required),
              SwitchListTile(
                value: _isDefault,
                onChanged: (v) => setState(() => _isDefault = v),
                title: const Text('Set as default address'),
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 16),
              CustomButton(
                onPressed: _saving ? null : _save,
                isLoading: _saving,
                child: const Text(
                  'Save address',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: c,
        validator: validator,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
