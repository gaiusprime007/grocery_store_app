import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import 'package:file_picker/file_picker.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../models/reports/farm_report.dart';
import '../data/report_repository.dart';

/// Report a farm.
///
/// The farm list is the customer's own purchase history and nothing else — a
/// report is about a transaction that happened, and scoping it that way is
/// what keeps the feature from being pointed at a farm someone has never
/// dealt with. The server enforces the same rule; this screen just can't
/// offer anything outside it.
class ReportFarmScreen extends StatefulWidget {
  const ReportFarmScreen({super.key});

  @override
  State<ReportFarmScreen> createState() => _ReportFarmScreenState();
}

class _ReportFarmScreenState extends State<ReportFarmScreen> {
  static const _reasons = [
    'Item never arrived',
    'Wrong or missing items',
    'Poor quality produce',
    'Charged the wrong amount',
    'Rude or unprofessional conduct',
    'Something else',
  ];

  final _details = TextEditingController();

  List<ReportableFarm>? _farms;
  String? _loadError;

  ReportableFarm? _farm;
  List<ReportableOrder>? _orders;
  ReportableOrder? _order;

  String? _reason;
  File? _evidence;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadFarms();
  }

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  Future<void> _loadFarms() async {
    setState(() {
      _farms = null;
      _loadError = null;
    });
    try {
      final list = await sl<ReportRepository>().farms();
      if (mounted) setState(() => _farms = list);
    } on ApiException catch (e) {
      if (mounted) setState(() => _loadError = e.message);
    }
  }

  Future<void> _selectFarm(ReportableFarm farm) async {
    setState(() {
      _farm = farm;
      _order = null;
      _orders = null;
    });
    try {
      final orders = await sl<ReportRepository>().ordersWith(farm.sellerId);
      if (mounted) setState(() => _orders = orders);
    } on ApiException {
      // The order list is a convenience — a report can be filed without it.
      if (mounted) setState(() => _orders = const []);
    }
  }

  Future<void> _attach() async {
    // A receipt is usually a PDF — this app generates one for every order —
    // so restricting the picker to the photo library would have excluded the
    // most obvious piece of proof a customer has.
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Attach proof of transaction',
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'webp', 'heic'],
    );
    final path = picked?.path;
    if (path != null && mounted) {
      setState(() => _evidence = File(path));
    }
  }

  bool get _canSend => _farm != null && _reason != null && !_sending;

  Future<void> _send() async {
    if (!_canSend) return;
    setState(() => _sending = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await sl<ReportRepository>().submit(
        sellerId: _farm!.sellerId,
        reason: _reason!,
        details: _details.text.trim(),
        orderId: _order?.id,
        evidence: _evidence,
      );
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Report sent. Our team will look into it.'),
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(title: const Text('Report a farm')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Text(
              'Tell us what went wrong. You can only report a farm you have '
              'ordered from, and anything you send here goes to our team, '
              'not to the farm.',
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: context.textSecondary,
              ),
            ),
            const SizedBox(height: 20),

            _label('Which farm?'),
            const SizedBox(height: 8),
            if (_loadError != null)
              _Retry(message: _loadError!, onRetry: _loadFarms)
            else if (_farms == null)
              const SkeletonList(itemCount: 2, leadingSize: 40)
            else if (_farms!.isEmpty)
              _Empty(
                text:
                    "You haven't ordered from any farm yet, so there's "
                    'nothing to report.',
              )
            else
              ..._farms!.map(
                (f) => _FarmOption(
                  farm: f,
                  selected: _farm?.sellerId == f.sellerId,
                  onTap: () => _selectFarm(f),
                ),
              ),

            if (_farm != null) ...[
              const SizedBox(height: 20),
              _label('What happened?'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final r in _reasons)
                    ChoiceChip(
                      label: Text(r),
                      selected: _reason == r,
                      onSelected: (_) => setState(() => _reason = r),
                      labelStyle: TextStyle(
                        fontSize: 12.5,
                        color: _reason == r
                            ? AppColors.primaryDark
                            : context.textSecondary,
                      ),
                      selectedColor: context.mint,
                      backgroundColor: context.surface,
                      side: BorderSide(
                        color: _reason == r
                            ? AppColors.primary
                            : context.border,
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 20),
              _label('Anything else we should know?'),
              const SizedBox(height: 8),
              TextField(
                controller: _details,
                maxLines: 4,
                maxLength: 2000,
                decoration: const InputDecoration(
                  hintText: 'Describe what happened in your own words',
                ),
              ),

              const SizedBox(height: 8),
              _label('Which order?'),
              const SizedBox(height: 4),
              Text(
                'Optional — but naming the order makes a report much quicker '
                'to act on.',
                style: TextStyle(fontSize: 12, color: context.textSecondary),
              ),
              const SizedBox(height: 8),
              if (_orders == null)
                const Skeleton(height: 48, radius: 12)
              else if (_orders!.isEmpty)
                Text(
                  'No orders found for this farm.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: context.textSecondary,
                  ),
                )
              else
                DropdownButtonFormField<ReportableOrder>(
                  initialValue: _order,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Order'),
                  items: _orders!
                      .map(
                        (o) => DropdownMenuItem(
                          value: o,
                          child: Text(
                            '${o.code} · ${Format.shortDate(o.createdAt)} · '
                            '${Format.money(o.total)}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _order = v),
                ),

              const SizedBox(height: 20),
              _label('Proof of transaction'),
              const SizedBox(height: 4),
              Text(
                'A PDF receipt, a photo or a screenshot — whatever you have. '
                'You can download a receipt for any order from its details '
                'screen.',
                style: TextStyle(fontSize: 12, color: context.textSecondary),
              ),
              const SizedBox(height: 8),
              _EvidenceField(
                file: _evidence,
                onPick: _attach,
                onClear: () => setState(() => _evidence = null),
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _canSend ? _send : null,
                  child: _sending
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Send report'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
    text,
    style: TextStyle(
      fontWeight: FontWeight.w700,
      fontSize: 14.5,
      color: context.textPrimary,
    ),
  );
}

class _FarmOption extends StatelessWidget {
  const _FarmOption({
    required this.farm,
    required this.selected,
    required this.onTap,
  });

  final ReportableFarm farm;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? AppColors.primary : context.border,
          width: selected ? 1.6 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  size: 20,
                  color: selected ? AppColors.primary : context.textDisabled,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        farm.farmName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${farm.orderCount} order'
                        '${farm.orderCount == 1 ? '' : 's'}'
                        '${farm.lastOrderAt != null ? ' · last ${Format.shortDate(farm.lastOrderAt)}' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          color: context.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EvidenceField extends StatelessWidget {
  const _EvidenceField({
    required this.file,
    required this.onPick,
    required this.onClear,
  });

  final File? file;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    if (file == null) {
      return OutlinedButton.icon(
        onPressed: onPick,
        icon: const Icon(Icons.attach_file, size: 18),
        label: const Text('Attach a receipt (PDF) or screenshot'),
      );
    }

    final name = file!.path.split('/').last;
    final isPdf = name.toLowerCase().endsWith('.pdf');

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: isPdf
                // Nothing to preview for a PDF, so name the format instead of
                // showing a broken thumbnail.
                ? Container(
                    width: 46,
                    height: 46,
                    color: AppColors.error.withValues(alpha: 0.10),
                    alignment: Alignment.center,
                    child: const Text(
                      'PDF',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.error,
                      ),
                    ),
                  )
                : Image.file(
                    file!,
                    width: 46,
                    height: 46,
                    fit: BoxFit.cover,
                    // A file the picker handed us can still fail to decode.
                    errorBuilder: (_, _, _) => Icon(
                      Icons.description_outlined,
                      color: context.textSecondary,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, color: context.textPrimary),
            ),
          ),
          IconButton(
            tooltip: 'Remove',
            icon: Icon(Icons.close, size: 18, color: context.textSecondary),
            onPressed: onClear,
          ),
        ],
      ),
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message,
          style: const TextStyle(color: AppColors.error, fontSize: 12.5),
        ),
        TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.border),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 13, color: context.textSecondary),
      ),
    );
  }
}
