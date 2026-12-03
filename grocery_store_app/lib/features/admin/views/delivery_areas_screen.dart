import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../models/delivery/delivery_zone.dart';
import '../cubit/delivery_zones_cubit.dart';

/// Where this farm delivers, and what it charges in each area.
///
/// Zones are coverage, not just pricing: once the farm adds one, anywhere it
/// hasn't listed is somewhere it doesn't deliver — customers there can't order
/// its items and are charged no delivery. The screen says that plainly,
/// because adding the first area is what switches the behaviour on.
class DeliveryAreasScreen extends StatelessWidget {
  const DeliveryAreasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DeliveryZonesCubit(repo: sl())..load(),
      child: const _DeliveryAreasView(),
    );
  }
}

class _DeliveryAreasView extends StatelessWidget {
  const _DeliveryAreasView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(title: const Text('Delivery areas')),
      floatingActionButton: BlocBuilder<DeliveryZonesCubit, DeliveryZonesState>(
        builder: (context, state) {
          if (state is! DeliveryZonesLoaded) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            onPressed: () => _openEditor(context, state.regions),
            icon: const Icon(Icons.add),
            label: const Text('Add area'),
          );
        },
      ),
      body: SafeArea(
        child: BlocBuilder<DeliveryZonesCubit, DeliveryZonesState>(
          builder: (context, state) {
            return switch (state) {
              DeliveryZonesLoading() => const SkeletonList(
                itemCount: 4,
                leadingSize: 44,
              ),
              DeliveryZonesError(:final message) => EmptyState(
                icon: Icons.wifi_off_rounded,
                title: 'Could not load delivery areas',
                message: message,
                onRetry: () => context.read<DeliveryZonesCubit>().load(),
              ),
              DeliveryZonesLoaded(:final zones, :final regions) =>
                RefreshIndicator(
                  onRefresh: () => context.read<DeliveryZonesCubit>().load(),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                    children: [
                      _Explainer(hasZones: zones.isNotEmpty),
                      const SizedBox(height: 16),
                      if (zones.isEmpty)
                        _Empty(onAdd: () => _openEditor(context, regions))
                      else
                        ...zones.map(
                          (z) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _ZoneTile(
                              zone: z,
                              onEdit: () =>
                                  _openEditor(context, regions, existing: z),
                              onDelete: () => _confirmDelete(context, z),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            };
          },
        ),
      ),
    );
  }

  Future<void> _openEditor(
    BuildContext context,
    List<Region> regions, {
    DeliveryZone? existing,
  }) async {
    final cubit = context.read<DeliveryZonesCubit>();
    final error = await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _ZoneEditor(regions: regions, existing: existing),
      ),
    );
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }

  Future<void> _confirmDelete(BuildContext context, DeliveryZone z) async {
    final cubit = context.read<DeliveryZonesCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove delivery area?'),
        content: Text(
          'You will no longer deliver to ${z.label}. '
          'Customers there won\'t be able to order your items.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true) await cubit.remove(z.id);
  }
}

/// States plainly what having (or not having) zones means.
class _Explainer extends StatelessWidget {
  const _Explainer({required this.hasZones});
  final bool hasZones;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: hasZones
            ? context.mint
            : AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            hasZones ? Icons.local_shipping_outlined : Icons.info_outline,
            size: 20,
            color: hasZones ? AppColors.primaryDark : AppColors.warning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              hasZones
                  ? 'You deliver only to the areas listed here. Customers '
                        'anywhere else can\'t order your items, and are '
                        'charged no delivery.'
                  : 'You have no delivery areas yet, so you deliver '
                        'everywhere at your flat rate. Adding your first area '
                        'limits you to the areas you list.',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.35,
                color: context.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.map_outlined,
      title: 'No delivery areas',
      message: 'Add the regions you deliver to and what you charge there.',
      onRetry: onAdd,
      retryLabel: 'Add area',
    );
  }
}

class _ZoneTile extends StatelessWidget {
  const _ZoneTile({
    required this.zone,
    required this.onEdit,
    required this.onDelete,
  });

  final DeliveryZone zone;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onEdit,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    zone.city == null
                        ? Icons.public_outlined
                        : Icons.location_city_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        zone.city ?? zone.region,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        zone.city == null ? 'Whole region' : zone.region,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  Format.money(zone.fee),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: AppColors.primaryDark,
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: AppColors.error,
                  tooltip: 'Remove',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Add or re-price an area. Saving an area the farm already covers updates its
/// price — the backend upserts on (farm, region, city).
class _ZoneEditor extends StatefulWidget {
  const _ZoneEditor({required this.regions, this.existing});
  final List<Region> regions;
  final DeliveryZone? existing;

  @override
  State<_ZoneEditor> createState() => _ZoneEditorState();
}

class _ZoneEditorState extends State<_ZoneEditor> {
  final _formKey = GlobalKey<FormState>();
  late final _city = TextEditingController(text: widget.existing?.city ?? '');
  late final _fee = TextEditingController(
    text: widget.existing == null
        ? ''
        : widget.existing!.fee.toStringAsFixed(2),
  );
  late String? _region = widget.existing?.region;
  bool _saving = false;

  @override
  void dispose() {
    _city.dispose();
    _fee.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final error = await context.read<DeliveryZonesCubit>().save(
      region: _region!,
      city: _city.text,
      fee: double.parse(_fee.text.trim()),
    );
    if (mounted) Navigator.pop(context, error);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.existing == null ? 'Add delivery area' : 'Edit area',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 16),

              // Region comes from the backend's canonical list — free text on
              // both sides is what made addresses unmatchable.
              DropdownButtonFormField<String>(
                initialValue: _region,
                decoration: const InputDecoration(labelText: 'Region'),
                items: [
                  for (final r in widget.regions)
                    DropdownMenuItem(value: r.name, child: Text(r.name)),
                ],
                onChanged: (v) => setState(() => _region = v),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Choose a region' : null,
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _city,
                decoration: const InputDecoration(
                  labelText: 'City or area (optional)',
                  helperText: 'Leave blank to price the whole region',
                ),
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _fee,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Delivery fee',
                  prefixText: 'GH₵ ',
                ),
                validator: (v) {
                  final n = double.tryParse((v ?? '').trim());
                  if (n == null) return 'Enter an amount';
                  if (n < 0) return 'Cannot be negative';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save area'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
