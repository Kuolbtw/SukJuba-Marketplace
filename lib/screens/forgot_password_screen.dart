import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final email = TextEditingController();
  final newPassword = TextEditingController();
  bool sending = false;
  bool updating = false;

  @override
  void dispose() {
    email.dispose();
    newPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_reset_rounded, color: AppColors.primary),
                SizedBox(height: 10),
                Text(
                  'Enter your email and SukJuba will send a secure reset link through Supabase Auth.',
                  style: TextStyle(fontWeight: FontWeight.w800, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AppTextField(
            label: 'Email',
            controller: email,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: sending ? 'Sending...' : 'Send Reset Link',
            icon: Icons.mail_outline_rounded,
            onPressed: sending ? () {} : _sendReset,
          ),
          const SizedBox(height: 24),
          const PolicyNotice(
            icon: Icons.info_outline,
            text:
                'After you open the reset link, return here and set your new password. Never share reset links or verification codes with anyone.',
          ),
          const SizedBox(height: 14),
          PasswordTextField(label: 'New password', controller: newPassword),
          const SizedBox(height: 14),
          OutlinedActionButton(
            label: updating ? 'Updating...' : 'Update Password',
            icon: Icons.check_rounded,
            onPressed: updating ? () {} : _updatePassword,
          ),
        ],
      ),
    );
  }

  Future<void> _sendReset() async {
    final clean = email.text.trim();
    if (!clean.contains('@')) {
      showMessage(context, 'Enter the email address on your account.');
      return;
    }
    setState(() => sending = true);
    try {
      await AppScope.of(context).sendPasswordReset(clean);
      if (mounted) {
        showMessage(context, 'Reset link sent. Check your email.');
      }
    } catch (error) {
      if (mounted) showMessage(context, _friendlyAuthMessage(error));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> _updatePassword() async {
    if (newPassword.text.trim().length < 6) {
      showMessage(context, 'Use at least 6 characters for the new password.');
      return;
    }
    setState(() => updating = true);
    try {
      await AppScope.of(context).updatePassword(newPassword.text.trim());
      if (mounted) {
        showMessage(context, 'Password updated. You can login now.');
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        showMessage(
          context,
          'Open the reset link first, then set the new password here.',
        );
      }
    } finally {
      if (mounted) setState(() => updating = false);
    }
  }
}

String _friendlyAuthMessage(Object error) {
  final text = error.toString();
  if (text.contains('Supabase could not send')) return text;
  return 'Reset failed. Check the email and Supabase Auth email settings.';
}
