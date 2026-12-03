import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/locator.dart';
import '../../../models/auth_model/user_model.dart';
import '../../../views/widgets/button.dart';
import '../../auth/bloc/bloc/auth_bloc.dart';
import '../../auth/bloc/event/auth_events.dart';
import '../../auth/data/auth_repository.dart';

/// Edit the signed-in user's profile. Shared by customers and farmers.
/// Persists via [AuthRepository.updateProfile] (local-first) and refreshes the
/// session by dispatching [UserLoggedIn].
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.user});
  final UserModel user;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _first;
  late final TextEditingController _last;
  late final TextEditingController _email;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _first = TextEditingController(text: widget.user.firstName ?? '');
    _last = TextEditingController(text: widget.user.lastName ?? '');
    _email = TextEditingController(text: widget.user.email ?? '');
  }

  @override
  void dispose() {
    for (final c in [_first, _last, _email]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _req(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  String? _emailV(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return null;
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    return ok ? null : 'Enter a valid email';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final repo = sl<AuthRepository>();
      final updated = await repo.updateProfile(
        firstName: _first.text.trim(),
        lastName: _last.text.trim(),
        email: _email.text.trim().isEmpty ? null : _email.text.trim(),
      );
      if (!mounted) return;
      // Preserve the role from the active session.
      context.read<AuthBloc>().add(
        UserLoggedIn(updated.copyWith(role: widget.user.role)),
      );
      Navigator.of(context).pop();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile updated')));
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update profile')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _field(_first, 'First name', validator: _req),
              _field(_last, 'Last name', validator: _req),
              _field(
                _email,
                'Email',
                keyboard: TextInputType.emailAddress,
                validator: _emailV,
              ),
              const SizedBox(height: 8),
              TextField(
                enabled: false,
                controller: TextEditingController(
                  text: widget.user.phoneNumber ?? '',
                ),
                decoration: const InputDecoration(
                  labelText: 'Phone (cannot be changed)',
                ),
              ),
              const SizedBox(height: 24),
              CustomButton(
                onPressed: _saving ? null : _save,
                isLoading: _saving,
                child: const Text(
                  'Save changes',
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
