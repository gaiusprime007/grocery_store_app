import 'package:flutter/material.dart';
import '../../../core/theme/theme_x.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../constants/app_colors.dart';
import 'report_farm_screen.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faqs = [
    (
      'How do I track my order?',
      'Open Orders from your Profile or the bottom tab, then tap any order to see its status and details.',
    ),
    (
      'What payment methods are accepted?',
      'Card, Mobile Money, and Bank Transfer — all handled securely by Paystack.',
    ),
    (
      'Can I cancel an order?',
      'Orders can be cancelled while still Pending. Once an order starts processing, contact support below.',
    ),
    (
      'How do refunds work?',
      'Refunds for cancelled or disputed orders are issued back to your original payment method via Paystack.',
    ),
  ];

  Future<void> _call() async {
    final uri = Uri(scheme: 'tel', path: '+233241110000');
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }

  Future<void> _email() async {
    final uri = Uri(scheme: 'mailto', path: 'support@grocerystore.app');
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Expanded(
                  child: _contactTile(
                    context,
                    icon: Icons.call_outlined,
                    label: 'Call us',
                    onTap: _call,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _contactTile(
                    context,
                    icon: Icons.email_outlined,
                    label: 'Email us',
                    onTap: _email,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Reporting a farm is a support action, not a shopping one, so it
            // lives here rather than on the farm's own page.
            _ReportTile(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ReportFarmScreen()),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Frequently asked questions',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
            ),
            const SizedBox(height: 12),
            for (final f in _faqs)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: context.surface,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ExpansionTile(
                  shape: const RoundedRectangleBorder(side: BorderSide.none),
                  title: Text(
                    f.$1,
                    style: const TextStyle(
                      fontWeight: FontWeight.w400,
                      fontSize: 14.5,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      f.$2,
                      style: TextStyle(
                        color: context.textSecondary,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _contactTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: context.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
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
          child: Column(
            children: [
              Icon(icon, color: AppColors.primary, size: 26),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Entry point to reporting a farm the customer has bought from.
class _ReportTile extends StatelessWidget {
  const _ReportTile({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.flag_outlined,
                  size: 18,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Report a farm',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Something went wrong with an order you placed',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 20, color: context.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
