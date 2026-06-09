import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../services/supabase_service.dart';
import '../widgets/app_widgets.dart';
import 'forgot_password_screen.dart';
import 'marketplace_shell.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final name = TextEditingController();
  final emailOrPhone = TextEditingController();
  final phone = TextEditingController();
  final city = TextEditingController(text: 'Juba');
  final password = TextEditingController();
  bool login = true;
  bool loading = false;

  @override
  void dispose() {
    name.dispose();
    emailOrPhone.dispose();
    phone.dispose();
    city.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          children: [
            const BrandMark(size: 74, showName: false),
            const SizedBox(height: 18),
            Text(
              login ? 'Welcome Back' : 'Create Account',
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
            Text(
              login
                  ? 'Login to continue'
                  : 'Your information goes to your profile',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 28),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Login')),
                ButtonSegment(value: false, label: Text('Sign Up')),
              ],
              selected: {login},
              onSelectionChanged: (value) =>
                  setState(() => login = value.first),
            ),
            const SizedBox(height: 22),
            if (!login) ...[
              AppTextField(label: 'Full name', controller: name),
              const SizedBox(height: 12),
            ],
            AppTextField(
              label: 'Email or Phone',
              controller: emailOrPhone,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),
            if (!login) ...[
              AppTextField(
                label: 'Phone for buyers',
                controller: phone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              AppTextField(label: 'City / Area', controller: city),
              const SizedBox(height: 12),
            ],
            PasswordTextField(label: 'Password', controller: password),
            if (login)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ForgotPasswordScreen(),
                    ),
                  ),
                  child: const Text('Forgot password?'),
                ),
              ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: loading
                  ? 'Please wait...'
                  : (login ? 'Login' : 'Create Account'),
              onPressed: loading ? () {} : _submit,
            ),
            const SizedBox(height: 18),
            const Text(
              'Or continue with',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: loading
                  ? null
                  : () async {
                      final state = AppScope.of(context);
                      setState(() => loading = true);
                      try {
                        await state.signInWithGoogle();
                      } catch (e) {
                        if (!context.mounted) return;
                        showMessage(context, 'Google login failed: $e');
                      } finally {
                        if (mounted) setState(() => loading = false);
                      }
                    },
              icon: const Icon(Icons.g_mobiledata, color: Color(0xFFDB4437)),
              label: const Text('Google'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (emailOrPhone.text.trim().isEmpty || password.text.trim().length < 6) {
      showMessage(
        context,
        'Enter email/phone and at least 6 password characters.',
      );
      return;
    }
    if (!login && name.text.trim().isEmpty) {
      showMessage(context, 'Enter your full name for your profile.');
      return;
    }
    setState(() => loading = true);
    final state = AppScope.of(context);
    try {
      if (login) {
        await state.signIn(
          emailOrPhone: emailOrPhone.text,
          password: password.text,
        );
      } else {
        await state.signUp(
          fullName: name.text,
          emailOrPhone: emailOrPhone.text,
          phone: phone.text,
          city: city.text,
          password: password.text,
        );
        if (!state.isAuthenticated) {
          if (!mounted) return;
          final continueAnyway = await showDialog<bool>(
            context: context,
            builder: (d) => AlertDialog(
              title: const Text('Account created'),
              content: const Text(
                'Account created but email confirmation is required. Continue into the app now?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(d, false),
                  child: const Text('No'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(d, true),
                  child: const Text('Yes'),
                ),
              ],
            ),
          );
          if (continueAnyway ?? false) {
            if (!mounted) return;
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const MarketplaceShell()),
            );
          } else {
            if (mounted) {
              showMessage(
                context,
                'Account created. Check your email to confirm it, then login.',
              );
              setState(() => login = true);
            }
          }
          return;
        }
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MarketplaceShell()),
      );
    } catch (error) {
      if (mounted) {
        if (error is SupabaseEmailDeliveryException) {
          await _showEmailSetupDialog();
        } else {
          showMessage(context, _friendlyAuthMessage(error));
        }
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String _friendlyAuthMessage(Object error) {
    final text = error.toString();
    final lower = text.toLowerCase();
    if (error is SupabaseEmailDeliveryException ||
        lower.contains('error sending confirmation email') ||
        lower.contains('unexpected_failure')) {
      return 'Supabase email is not configured yet.';
    }
    if (lower.contains('invalid login credentials')) {
      return 'Wrong email/phone or password.';
    }
    if (lower.contains('email not confirmed') ||
        lower.contains('email_not_confirmed')) {
      return 'Please confirm this email in Supabase Auth, then login again.';
    }
    if (lower.contains('network') ||
        lower.contains('socket') ||
        lower.contains('failed host lookup') ||
        lower.contains('connection')) {
      return 'Network problem. Check internet and try again.';
    }
    if (lower.contains('provider is not enabled') ||
        lower.contains('unsupported provider')) {
      return 'Google sign-in is not enabled in Supabase Auth Providers.';
    }
    return 'Login failed: $text';
  }

  Future<void> _showEmailSetupDialog() {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Fix Supabase Email'),
        content: const Text(
          'Your Supabase project is trying to send a confirmation email but email sending is not configured.\n\nFor testing: Supabase Dashboard > Authentication > Providers > Email > turn off Confirm email.\n\nFor production: configure SMTP in Authentication > SMTP Settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
