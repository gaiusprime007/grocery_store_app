import 'package:flutter/material.dart';
import 'package:flutter_api_services/flutter_api_services.dart';
import '../../../models/payments/payout_bank.dart';
import '../../profile/views/settings_screen.dart';
import 'delivery_areas_screen.dart';
import 'transaction_history_screen.dart';
import '../../../core/widgets/skeleton.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/logout_dialog.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../constants/app_colors.dart';
import '../../../core/di/locator.dart';
import '../../../models/payments/payout_method_model.dart';
import '../../auth/bloc/bloc/auth_bloc.dart';
import '../../auth/bloc/event/auth_events.dart';
import '../../auth/bloc/state/auth_state.dart';
import '../../profile/views/edit_profile_screen.dart';
import '../../profile/views/help_support_screen.dart';
import '../cubit/admin_categories_cubit.dart';
import '../cubit/payout_cubit.dart';
import 'admin_categories_screen.dart';
import '../../profile/views/add_email_banner.dart';

/// Farm profile — mirrors the customer profile layout (green header, floating
/// info card, nav rows) so both sides of the app feel like one product.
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
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;

    return Scaffold(
      backgroundColor: context.bg,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Header(
            name: user?.farmDisplayName ?? 'Your farm',
            phone: user?.phoneNumber ?? '',
            user: user,
          ),
          Transform.translate(
            offset: const Offset(0, -36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _InfoCard(
                owner: user?.fullName ?? '—',
                phone: user?.phoneNumber ?? '—',
                email: user?.email,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            child: Column(
              children: [
                // A farm with no email misses its paid-order and payout
                // notices entirely.
                AddEmailBanner(user: user, isFarm: true),
                _NavRow(
                  icon: Icons.person_outline,
                  label: 'Edit profile',
                  subtitle: 'Farm name, owner, phone and email',
                  onTap: () {
                    if (user != null) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EditProfileScreen(user: user),
                        ),
                      );
                    }
                  },
                ),
                _NavRow(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Payout methods',
                  subtitle: 'Where your sales money is sent',
                  onTap: () {
                    final cubit = context.read<PayoutCubit>();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: cubit,
                          child: const PayoutMethodsScreen(),
                        ),
                      ),
                    );
                  },
                ),
                _NavRow(
                  icon: Icons.local_shipping_outlined,
                  label: 'Delivery areas',
                  subtitle: 'Where you deliver and what you charge',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const DeliveryAreasScreen(),
                    ),
                  ),
                ),
                _NavRow(
                  icon: Icons.category_outlined,
                  label: 'Categories',
                  subtitle: 'Group the produce you sell',
                  onTap: () {
                    // Navigator.push resolves to the ROOT navigator, so the
                    // pushed route sits outside AdminShell's providers —
                    // re-provide the existing cubit explicitly.
                    final categories = context.read<AdminCategoriesCubit>();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: categories,
                          child: Scaffold(
                            appBar: AppBar(title: const Text('Categories')),
                            body: const AdminCategoriesScreen(),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                _NavRow(
                  icon: Icons.receipt_long_outlined,
                  label: 'Transaction history',
                  subtitle: 'Every settlement, with a report on top',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TransactionHistoryScreen(),
                    ),
                  ),
                ),
                _NavRow(
                  icon: Icons.settings_outlined,
                  label: 'App Settings',
                  subtitle: 'Appearance and notifications',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
                _NavRow(
                  icon: Icons.help_outline,
                  label: 'Help & Support',
                  subtitle: 'Get in touch if something goes wrong',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const HelpSupportScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.error,
                    ),
                    onPressed: () async {
                      final bloc = context.read<AuthBloc>();
                      if (await confirmLogout(context)) {
                        bloc.add(const UserLoggedOut());
                      }
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Log out'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.phone, this.user});
  final String name;
  final String phone;
  final dynamic user;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 12,
        20,
        64,
      ),
      decoration: const BoxDecoration(color: AppColors.primary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Builder(
                builder: (ctx) => InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: () {
                    final s = ctx.read<AuthBloc>().state;
                    if (s is Authenticated) {
                      Navigator.of(ctx).push(
                        MaterialPageRoute(
                          builder: (_) => EditProfileScreen(user: s.user),
                        ),
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.storefront,
                  color: Colors.white,
                  size: 34,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      phone,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 14.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.owner, required this.phone, this.email});
  final String owner;
  final String phone;
  final String? email;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          _row(context, Icons.person_outline, 'Owner', owner),
          const Divider(height: 1),
          _row(context, Icons.call_outlined, 'Phone', phone),
          if (email != null && email!.isNotEmpty) ...[
            const Divider(height: 1),
            _row(context, Icons.mail_outline, 'Email', email!),
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primary, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: context.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: context.icon),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            color: context.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: context.textDisabled),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dedicated payout-methods screen (moved off the main profile page).
class PayoutMethodsScreen extends StatelessWidget {
  const PayoutMethodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(title: const Text('Payout methods')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addPayout(context),
        icon: const Icon(Icons.add),
        label: const Text('Add method'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
          children: [
            Text(
              'Where your sales proceeds are settled. Customer cards are '
              'handled securely by Paystack and are never stored here.',
              style: TextStyle(color: context.textSecondary, fontSize: 13),
            ),
            SizedBox(height: 16),
            _PayoutList(),
          ],
        ),
      ),
    );
  }

  void _addPayout(BuildContext context) {
    final cubit = context.read<PayoutCubit>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const _PayoutForm()),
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
          return const SkeletonList(
            itemCount: 2,
            leadingSize: 44,
            padding: EdgeInsets.symmetric(vertical: 8),
          );
        }
        if (state is PayoutError) {
          return Text(
            state.message,
            style: const TextStyle(color: AppColors.error),
          );
        }
        final methods = (state as PayoutLoaded).methods;
        if (methods.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: context.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  color: context.textDisabled,
                  size: 30,
                ),
                SizedBox(height: 8),
                Text(
                  'No payout method added yet.',
                  style: TextStyle(color: context.textSecondary),
                ),
              ],
            ),
          );
        }
        // One account is active at a time, so the list is a choice, not a
        // pile: tapping a row selects it. The old popup menu hid that
        // decision behind "Set as default".
        return Column(
          children: [
            for (final m in methods)
              _PayoutTile(
                method: m,
                onSelect: m.isDefault
                    ? null
                    : () => context.read<PayoutCubit>().setDefault(m.id!),
                onDelete: () => _confirmDelete(context, m),
              ),
          ],
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, PayoutMethodModel m) async {
    final cubit = context.read<PayoutCubit>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: const Text('Remove this account?'),
        content: Text(
          m.isDefault
              // Removing the active one isn't fatal — the server promotes
              // another — but the farm should know its money moves.
              ? 'This is the account your earnings are paid into. Another '
                    'account will take over if you have one.'
              : 'You can add it again later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok == true) cubit.remove(m.id!);
  }
}

/// One payout account. The active one is marked and outlined; the rest are
/// tappable alternatives.
class _PayoutTile extends StatelessWidget {
  const _PayoutTile({
    required this.method,
    required this.onSelect,
    required this.onDelete,
  });

  final PayoutMethodModel method;

  /// Null when this account is already the active one.
  final VoidCallback? onSelect;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final m = method;
    final active = m.isDefault;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: active ? AppColors.primary : context.border,
          width: active ? 1.6 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onSelect,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
            child: Row(
              children: [
                Icon(
                  active
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: active ? AppColors.primary : context.textDisabled,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: context.mint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    m.type == PayoutType.bank
                        ? Icons.account_balance
                        : Icons.phone_iphone,
                    color: AppColors.primaryDark,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.accountName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: context.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${m.provider} · ${m.masked}',
                        style: TextStyle(
                          color: context.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (active) ...[
                            _Pill(
                              label: 'Receiving payouts',
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                          ],
                          if (m.verified)
                            _Pill(
                              label: 'Verified',
                              color: AppColors.primaryDark,
                              icon: Icons.verified_outlined,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove',
                  icon: Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: context.textSecondary,
                  ),
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color, this.icon});
  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _PayoutForm extends StatefulWidget {
  const _PayoutForm();
  @override
  State<_PayoutForm> createState() => _PayoutFormState();
}

/// Add a payout account.
///
/// The account name is no longer typed. The number is checked against
/// Paystack, which answers with the name on the account — so the farm sees
/// who it is about to be paid as, and a mistyped digit is caught here rather
/// than by a transfer to a stranger. Nothing saves until that check passes.
class _PayoutFormState extends State<_PayoutForm> {
  final _formKey = GlobalKey<FormState>();
  PayoutType _type = PayoutType.mobileMoney;
  final _number = TextEditingController();

  List<PayoutBank>? _banks;
  PayoutBank? _bank;
  String? _banksError;

  String? _resolvedName;
  bool _resolving = false;
  String? _resolveError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _number.addListener(_onNumberChanged);
    _loadBanks();
  }

  @override
  void dispose() {
    _number.removeListener(_onNumberChanged);
    _number.dispose();
    super.dispose();
  }

  Future<void> _loadBanks() async {
    setState(() {
      _banks = null;
      _banksError = null;
      _bank = null;
    });
    try {
      final list = await context.read<PayoutCubit>().banks(_type.api);
      if (mounted) setState(() => _banks = list);
    } on ApiException catch (e) {
      if (mounted) setState(() => _banksError = e.message);
    }
  }

  /// A changed number invalidates whatever name we resolved for the old one.
  void _onNumberChanged() {
    if (_resolvedName == null && _resolveError == null) return;
    setState(() {
      _resolvedName = null;
      _resolveError = null;
    });
  }

  bool get _canVerify =>
      _bank != null && _number.text.trim().length >= 8 && !_resolving;

  Future<void> _verify() async {
    if (!_canVerify) return;
    setState(() {
      _resolving = true;
      _resolveError = null;
      _resolvedName = null;
    });
    try {
      final name = await context.read<PayoutCubit>().resolveAccountName(
        accountNumber: _number.text.trim(),
        bankCode: _bank!.code,
        type: _type.api,
      );
      if (mounted) {
        setState(() {
          _resolvedName = name;
          _resolving = false;
        });
      }
    } on ApiException catch (e) {
      // Paystack's own wording ("Could not resolve account name…") is more
      // use to the farm than anything generic we'd write here.
      if (mounted) {
        setState(() {
          _resolveError = e.message;
          _resolving = false;
        });
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _resolvedName == null) return;
    setState(() => _saving = true);
    final cubit = context.read<PayoutCubit>();
    final navigator = Navigator.of(context);
    try {
      await cubit.add(
        PayoutMethodModel(
          type: _type,
          provider: _bank!.name,
          bankCode: _bank!.code,
          accountNumber: _number.text.trim(),
          accountName: _resolvedName!,
          // Every farm has exactly one account receiving money. A newly added
          // one only takes over when the farm says so — except the first,
          // which the server makes active because there is nothing else.
          isDefault: false,
        ),
      );
      navigator.pop();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Add payout account',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              "We'll check the number with Paystack and show you the name on "
              'the account before saving it.',
              style: TextStyle(color: context.textSecondary, fontSize: 12.5),
            ),
            const SizedBox(height: 16),
            SegmentedButton<PayoutType>(
              segments: const [
                ButtonSegment(
                  value: PayoutType.mobileMoney,
                  label: Text('Mobile money'),
                  icon: Icon(Icons.phone_iphone),
                ),
                ButtonSegment(
                  value: PayoutType.bank,
                  label: Text('Bank'),
                  icon: Icon(Icons.account_balance),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (sel) {
                setState(() {
                  _type = sel.first;
                  _resolvedName = null;
                  _resolveError = null;
                });
                // The two kinds come from different Paystack lists.
                _loadBanks();
              },
            ),
            const SizedBox(height: 16),

            if (_banksError != null)
              Text(
                _banksError!,
                style: const TextStyle(color: AppColors.error, fontSize: 12.5),
              )
            else if (_banks == null)
              const Skeleton(height: 56, radius: 8)
            else
              DropdownButtonFormField<PayoutBank>(
                initialValue: _bank,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: _type == PayoutType.bank ? 'Bank' : 'Network',
                ),
                items: _banks!
                    .map(
                      (b) => DropdownMenuItem(
                        value: b,
                        child: Text(b.name, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                validator: (v) => v == null ? 'Required' : null,
                onChanged: (v) => setState(() {
                  _bank = v;
                  _resolvedName = null;
                  _resolveError = null;
                }),
              ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _number,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: _type == PayoutType.bank
                    ? 'Account number'
                    : 'Mobile money number',
              ),
            ),
            const SizedBox(height: 12),

            if (_resolving)
              Row(
                children: [
                  const SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Checking with Paystack…',
                    style: TextStyle(
                      color: context.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              )
            else if (_resolveError != null)
              Text(
                _resolveError!,
                style: const TextStyle(color: AppColors.error, fontSize: 12.5),
              )
            else if (_resolvedName != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.mint,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_outlined,
                      size: 18,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Account name',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          Text(
                            _resolvedName!,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              OutlinedButton.icon(
                onPressed: _canVerify ? _verify : null,
                icon: const Icon(Icons.search, size: 18),
                label: const Text('Verify account'),
              ),

            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: (_resolvedName == null || _saving) ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save account'),
            ),
          ],
        ),
      ),
    );
  }
}
