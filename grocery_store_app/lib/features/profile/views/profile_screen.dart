import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../auth/bloc/bloc/auth_bloc.dart';
import '../../auth/bloc/event/auth_events.dart';
import '../../auth/bloc/state/auth_state.dart';
import '../cubit/address_cubit.dart';
import 'add_address_screen.dart';
import 'edit_profile_screen.dart';

/// Customer profile — identity, saved addresses, and sign-out.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddressCubit(repo: sl())..load(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          actions: [
            Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.edit_outlined),
                tooltip: 'Edit profile',
                onPressed: () {
                  final s = ctx.read<AuthBloc>().state;
                  if (s is Authenticated) {
                    Navigator.of(ctx).push(MaterialPageRoute(
                      builder: (_) => EditProfileScreen(user: s.user),
                    ));
                  }
                },
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _header(context),
              const SizedBox(height: 24),
              const Text('Delivery addresses',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 8),
              const _AddressList(),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final added = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(
                        builder: (_) => const AddAddressScreen()),
                  );
                  if (added == true && context.mounted) {
                    context.read<AddressCubit>().load();
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('Add address'),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error),
                onPressed: () =>
                    context.read<AuthBloc>().add(const UserLoggedOut()),
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final state = context.watch<AuthBloc>().state;
    final user = state is Authenticated ? state.user : null;
    return Row(
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: AppColors.primary.withValues(alpha: 0.15),
          child: const Icon(Icons.person, color: AppColors.primary, size: 32),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user?.fullName ?? 'Guest',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(user?.phoneNumber ?? '',
                  style: const TextStyle(color: AppColors.textSecondary)),
              if (user?.email != null)
                Text(user!.email!,
                    style: const TextStyle(color: AppColors.textSecondary)),
            ],
          ),
        ),
      ],
    );
  }
}

class _AddressList extends StatelessWidget {
  const _AddressList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddressCubit, AddressState>(
      builder: (context, state) {
        if (state is AddressLoading) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is AddressError) {
          return Text(state.message,
              style: const TextStyle(color: AppColors.error));
        }
        final addresses = (state as AddressLoaded).addresses;
        if (addresses.isEmpty) {
          return const Text('No saved addresses yet.',
              style: TextStyle(color: AppColors.textSecondary));
        }
        return Column(
          children: addresses
              .map((a) => Card(
                    child: ListTile(
                      leading: Icon(
                        a.isDefault
                            ? Icons.home
                            : Icons.location_on_outlined,
                        color: AppColors.primary,
                      ),
                      title: Text(a.oneLine),
                      subtitle: a.isDefault ? const Text('Default') : null,
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'default') {
                            context.read<AddressCubit>().setDefault(a.id!);
                          } else if (v == 'delete') {
                            context.read<AddressCubit>().remove(a.id!);
                          }
                        },
                        itemBuilder: (_) => [
                          if (!a.isDefault)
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
