import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  factory InfoScreen.privacy() {
    return const InfoScreen(
      title: 'Privacy Policy',
      icon: Icons.privacy_tip_outlined,
      children: [
        _InfoText(
          'Suk Juba uses your profile name, city, phone, email, listings, photos, reviews, support requests, and chats to run the marketplace.',
        ),
        _InfoText(
          'Your public listing shows seller contact details so buyers can reach you. Do not post passwords, codes, bank PINs, or private documents.',
        ),
        _InfoText(
          'Support and reviews are stored so the Suk Juba team can improve safety, reply to issues, and moderate abuse.',
        ),
      ],
    );
  }

  factory InfoScreen.about() {
    return const InfoScreen(
      title: 'About Suk Juba',
      icon: Icons.shopping_bag_rounded,
      children: [
        _InfoText(
          'Suk Juba is a buy, sell, jobs, property, and services marketplace made for South Sudan.',
        ),
        _InfoText(
          'The goal is simple: help people find local deals, trusted sellers, work opportunities, and useful services around them.',
        ),
        _InfoText(
          'Always inspect items before payment, meet safely, and report suspicious listings or messages.',
        ),
      ],
    );
  }

  factory InfoScreen.safety() {
    return const InfoScreen(
      title: 'Safety Policy',
      icon: Icons.shield_outlined,
      children: [
        _InfoText(
          'Do not trust anyone just because they are on SukJuba. Verify the person, the item, and the price before you agree.',
        ),
        _InfoText(
          'Meet in a busy public place during the day. Good options are a mall, market area, office reception, bank area, or any place with security and people nearby.',
        ),
        _InfoText(
          'View and test the item before you pay. For phones, check IMEI, battery, screen, camera, network, and ownership. For property, visit the place and confirm documents.',
        ),
        _InfoText(
          'Never share passwords, OTP codes, reset links, bank PINs, mobile money PINs, or private documents in chat.',
        ),
        _InfoText(
          'Avoid deposits before viewing. If a seller rushes you, changes location suddenly, refuses inspection, or asks for secret codes, stop and report it.',
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 34),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class MarketAreaScreen extends StatelessWidget {
  const MarketAreaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final city = TextEditingController(text: state.profile.city);
    return Scaffold(
      appBar: AppBar(title: const Text('Marketplace Area')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const PolicyNotice(
            icon: Icons.place_outlined,
            text:
                'Your market area controls which nearby listings are shown first.',
          ),
          const SizedBox(height: 18),
          AppTextField(label: 'City or area', controller: city),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Update Area',
            icon: Icons.check_rounded,
            onPressed: () async {
              await state.updateProfile(
                state.profile.copyWith(city: city.text.trim()),
              );
              if (context.mounted) {
                showMessage(context, 'Marketplace area updated.');
              }
            },
          ),
        ],
      ),
    );
  }
}

class _InfoText extends StatelessWidget {
  const _InfoText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(text, style: const TextStyle(height: 1.45)),
    );
  }
}
