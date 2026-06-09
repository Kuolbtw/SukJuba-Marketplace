import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'auth_screen.dart';
import 'forgot_password_screen.dart';
import 'marketplace_shell.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (started) return;
    started = true;
    _boot();
  }

  Future<void> _boot() async {
    // Intentionally using the surrounding BuildContext to obtain AppState
    // before calling initialize. We check `mounted` immediately after
    // the async call to avoid acting on a disposed context.
    // ignore: use_build_context_synchronously
    final state = AppScope.of(context);
    await state.initialize();
    if (!mounted) return;
    // If running on web and Supabase redirected back with an OAuth code
    // (for example after Google sign-in), hydrate the session again so
    // the app picks up the authenticated state before routing.
    final params = Uri.base.queryParameters;
    if (kIsWeb &&
        (params.containsKey('code') || params.containsKey('access_token'))) {
      await state.hydrateSession();
      if (!mounted) return;
    }

    final recovery = kIsWeb && params['type'] == 'recovery';
    final next = recovery
        ? const ForgotPasswordScreen()
        : !state.onboardingSeen
        ? const OnboardingScreen()
        : state.isAuthenticated
        ? const MarketplaceShell()
        : const AuthScreen();

    // ignore: use_build_context_synchronously
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BrandMark(size: 64, showName: true),
              const SizedBox(height: 32),
              const _SkeletonLine(width: 210, height: 28),
              const SizedBox(height: 10),
              const _SkeletonLine(width: double.infinity, height: 18),
              const SizedBox(height: 28),
              const _SkeletonLine(width: double.infinity, height: 54),
              const SizedBox(height: 22),
              Container(
                height: 150,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.line, width: 2),
                ),
              ),
              const SizedBox(height: 24),
              const Row(
                children: [
                  Expanded(child: _SkeletonBox()),
                  SizedBox(width: 12),
                  Expanded(child: _SkeletonBox()),
                  SizedBox(width: 12),
                  Expanded(child: _SkeletonBox()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  const _SkeletonBox();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line),
        ),
      ),
    );
  }
}
