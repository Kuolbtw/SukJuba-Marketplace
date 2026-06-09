import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../models/listing.dart';
import '../services/phone_service.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'chat_screen.dart';

class SellerProfileScreen extends StatelessWidget {
  const SellerProfileScreen({super.key, required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final isCurrentUser = listing.sellerEmail == state.profile.emailOrPhone;
    final trusted = isCurrentUser && state.profile.isTrustedSeller;
    final photoBytes = isCurrentUser ? state.profilePhotoBytes : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Seller Info')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: AppColors.primary,
                  foregroundImage: photoBytes != null
                      ? MemoryImage(photoBytes)
                      : null,
                  child: photoBytes == null
                      ? const Icon(Icons.person, color: Colors.white, size: 42)
                      : null,
                ),
                const SizedBox(height: 12),
                Text(
                  listing.sellerName,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                Text(
                  listing.sellerCity,
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 14),
                _InfoRow(
                  icon: Icons.call_outlined,
                  label: 'Phone',
                  value: listing.sellerPhone,
                ),
                _InfoRow(
                  icon: Icons.email_outlined,
                  label: 'Signed up as',
                  value: listing.sellerEmail,
                ),
                _InfoRow(
                  icon: Icons.location_city_outlined,
                  label: 'City',
                  value: listing.sellerCity,
                ),
                _InfoRow(
                  icon: trusted
                      ? Icons.verified_outlined
                      : Icons.shield_outlined,
                  label: 'Trust',
                  value: trusted
                      ? 'Trusted seller approved by SukJuba'
                      : 'Not trusted yet',
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Message Seller',
            icon: Icons.chat_bubble_outline_rounded,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ChatScreen(listing: listing)),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedActionButton(
            label: 'Call Seller',
            icon: Icons.call_rounded,
            onPressed: () => callPhoneNumber(context, listing.sellerPhone),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(value.isEmpty ? 'Not provided' : value),
    );
  }
}
