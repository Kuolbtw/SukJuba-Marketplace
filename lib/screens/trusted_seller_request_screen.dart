import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';

class TrustedSellerRequestScreen extends StatefulWidget {
  const TrustedSellerRequestScreen({super.key});

  @override
  State<TrustedSellerRequestScreen> createState() =>
      _TrustedSellerRequestScreenState();
}

class _TrustedSellerRequestScreenState
    extends State<TrustedSellerRequestScreen> {
  final idNumber = TextEditingController();
  final businessName = TextEditingController();
  final marketLocation = TextEditingController();
  final reason = TextEditingController();
  String idType = 'National ID';
  bool submitting = false;

  @override
  void dispose() {
    idNumber.dispose();
    businessName.dispose();
    marketLocation.dispose();
    reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = AppScope.of(context).profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Become Trusted')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const PolicyNotice(
            icon: Icons.verified_user_outlined,
            text:
                'Trusted seller requests are reviewed by SukJuba before the badge appears. Submit real details only.',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.line),
            ),
            child: Text(
              '${profile.fullName}\n${profile.emailOrPhone}\n${profile.phone}',
              style: const TextStyle(fontWeight: FontWeight.w800, height: 1.5),
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: idType,
            decoration: fieldDecoration('ID type'),
            items: const [
              DropdownMenuItem(
                value: 'National ID',
                child: Text('National ID'),
              ),
              DropdownMenuItem(value: 'Passport', child: Text('Passport')),
              DropdownMenuItem(
                value: 'Business license',
                child: Text('Business license'),
              ),
              DropdownMenuItem(value: 'Other', child: Text('Other')),
            ],
            onChanged: (value) => setState(() => idType = value ?? idType),
          ),
          const SizedBox(height: 12),
          AppTextField(label: 'ID or document number', controller: idNumber),
          const SizedBox(height: 12),
          AppTextField(label: 'Business / shop name', controller: businessName),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Market or business location',
            controller: marketLocation,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Why should buyers trust you?',
            controller: reason,
            maxLines: 4,
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: submitting ? 'Submitting...' : 'Submit for Approval',
            icon: Icons.send_rounded,
            onPressed: submitting ? () {} : _submit,
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (idNumber.text.trim().isEmpty ||
        marketLocation.text.trim().isEmpty ||
        reason.text.trim().isEmpty) {
      showMessage(context, 'Add ID number, location, and reason.');
      return;
    }
    setState(() => submitting = true);
    try {
      await AppScope.of(context).submitTrustedSellerRequest(
        idType: idType,
        idNumber: idNumber.text.trim(),
        businessName: businessName.text.trim(),
        marketLocation: marketLocation.text.trim(),
        reason: reason.text.trim(),
      );
      if (!mounted) return;
      showMessage(context, 'Request sent. SukJuba will review it.');
      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }
}
