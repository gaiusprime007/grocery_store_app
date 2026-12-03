import 'package:flutter/material.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/theme/theme_x.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../cubit/address_cubit.dart';
import 'add_address_screen.dart';

/// Manage saved delivery addresses — reached from the Profile screen's
/// Address row.
class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AddressCubit(repo: sl())..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Delivery addresses')),
        body: SafeArea(
          child: BlocBuilder<AddressCubit, AddressState>(
            builder: (context, state) {
              if (state is AddressLoading) {
                return const SkeletonList(itemCount: 3, leadingSize: 44);
              }
              if (state is AddressError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      state.message,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                );
              }
              final addresses = (state as AddressLoaded).addresses;
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (addresses.isEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'No saved addresses yet.',
                        style: TextStyle(color: context.textSecondary),
                      ),
                    )
                  else
                    ...addresses.map(
                      (a) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: context.surface,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ListTile(
                          leading: Icon(
                            a.isDefault
                                ? Icons.home
                                : Icons.location_on_outlined,
                            color: AppColors.primary,
                          ),
                          title: Text(
                            a.label?.isNotEmpty == true ? a.label! : a.oneLine,
                            style: const TextStyle(fontWeight: FontWeight.w400),
                          ),
                          subtitle: Text(
                            a.oneLine,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          isThreeLine: a.label?.isNotEmpty == true,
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
                                  child: Text('Set as default'),
                                ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final added = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) => const AddAddressScreen(),
                        ),
                      );
                      if (added == true && context.mounted) {
                        context.read<AddressCubit>().load();
                      }
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Add address'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
