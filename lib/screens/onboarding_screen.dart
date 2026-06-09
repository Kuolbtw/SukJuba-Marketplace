import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'auth_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(color: AppColors.background),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: AspectRatio(
                  aspectRatio: .64,
                  child: Image.asset(
                    'assets/images/suk_juba_onboarding_flag.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const BrandMark(size: 58, showName: true, alignStart: true),
              const SizedBox(height: 12),
              Text(
                'Buy, sell, find work, rent property, and book services around South Sudan.',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w900,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 14),
              const _OnboardingPoint(
                icon: Icons.storefront_outlined,
                title: 'Local marketplace',
                text:
                    'Post items with photos, browse nearby listings, and chat with sellers before you meet.',
              ),
              const _OnboardingPoint(
                icon: Icons.verified_user_outlined,
                title: 'Trade carefully',
                text:
                    'Do not trust strangers blindly. Check the item, verify the person, and keep chats clear.',
              ),
              const _OnboardingPoint(
                icon: Icons.place_outlined,
                title: 'Meet safely',
                text:
                    'Use a public place, bring someone you trust, and only pay after you view and confirm the item.',
              ),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Get Started',
                onPressed: () => _finish(context),
              ),
              const SizedBox(height: 12),
              OutlinedActionButton(
                label: 'I already have an account',
                onPressed: () => _finish(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _finish(BuildContext context) async {
    await AppScope.of(context).completeOnboarding();
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const AuthScreen()));
  }
}

class _OnboardingPoint extends StatelessWidget {
  const _OnboardingPoint({
    required this.icon,
    required this.title,
    required this.text,
  });

  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: const TextStyle(color: AppColors.muted, height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
