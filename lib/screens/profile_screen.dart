import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app/app_colors.dart';
import '../models/user_profile.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'admin_panel_screen.dart';
import 'chat_list_screen.dart';
import 'app_review_screen.dart';
import 'info_screen.dart';
import 'my_listings_screen.dart';
import 'settings_screen.dart';
import 'support_screen.dart';
import 'trusted_seller_request_screen.dart';
import 'wanted_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final mine = state.myListings();
    final photoBytes = state.profilePhotoBytes;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppColors.primary,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                padding: const EdgeInsets.fromLTRB(22, 70, 22, 20),
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryDark,
                      AppColors.primary,
                      AppColors.cream,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 38,
                      backgroundColor: Colors.white,
                      foregroundImage: photoBytes != null
                          ? MemoryImage(photoBytes)
                          : (state.profile.avatarUrl.isNotEmpty
                                    ? NetworkImage(state.profile.avatarUrl)
                                    : null)
                                as ImageProvider?,
                      child:
                          (photoBytes == null &&
                              state.profile.avatarUrl.isEmpty)
                          ? const Icon(Icons.person, size: 36)
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            state.profile.fullName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            state.profile.emailOrPhone,
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${state.profile.city} - ${state.profile.phone}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).padding.bottom + 18,
            ),
            sliver: SliverList.list(
              children: [
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: AppColors.cream.withValues(alpha: .58),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: .12),
                      ),
                    ),
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'About you',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          state.profile.bio,
                          style: const TextStyle(height: 1.5),
                        ),
                        const SizedBox(height: 12),
                        _AccountInfoRow(
                          label: 'Signed up as',
                          value: state.profile.emailOrPhone,
                        ),
                        _AccountInfoRow(
                          label: 'Phone',
                          value: state.profile.phone,
                        ),
                        _AccountInfoRow(
                          label: 'City',
                          value: state.profile.city,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _ProfileStats(
                  listings: mine.length,
                  chats: state.activeChatCount,
                ),
                const SizedBox(height: 14),
                _TrustedSellerCard(
                  status: state.profile.trustedSellerStatus,
                  onApply: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TrustedSellerRequestScreen(),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                MenuTile(
                  icon: Icons.edit_outlined,
                  title: 'Edit Profile',
                  onTap: () => _editProfile(context, state.profile),
                ),
                MenuTile(
                  icon: Icons.inventory_2_outlined,
                  title: 'My Listings',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const MyListingsScreen()),
                  ),
                ),
                if (state.canOpenAdminPanel)
                  MenuTile(
                    icon: Icons.admin_panel_settings_outlined,
                    title: 'Control Panel',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AdminPanelScreen(),
                      ),
                    ),
                  ),
                MenuTile(
                  icon: Icons.chat_bubble_outline,
                  title: 'My Chats',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ChatListScreen()),
                  ),
                ),
                MenuTile(
                  icon: Icons.help_outline,
                  title: 'Help & Support',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SupportScreen()),
                  ),
                ),
                MenuTile(
                  icon: Icons.rate_review_outlined,
                  title: 'App Review',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AppReviewScreen()),
                  ),
                ),
                MenuTile(
                  icon: Icons.favorite_border,
                  title: 'Wanted',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const WantedScreen()),
                  ),
                ),
                MenuTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => InfoScreen.privacy()),
                  ),
                ),
                MenuTile(
                  icon: Icons.shield_outlined,
                  title: 'Safety Policy',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => InfoScreen.safety()),
                  ),
                ),
                MenuTile(
                  icon: Icons.storefront_outlined,
                  title: 'Marketplace Settings',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _editProfile(BuildContext context, UserProfile profile) {
    final state = AppScope.of(context);
    final name = TextEditingController(text: profile.fullName);
    final email = TextEditingController(text: profile.emailOrPhone);
    final phone = TextEditingController(text: profile.phone);
    final city = TextEditingController(text: profile.city);
    final bio = TextEditingController(text: profile.bio);
    final picker = ImagePicker();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: 18,
          right: 18,
          top: 18,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 18,
        ),
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              'Edit Profile',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 14),
            PrimaryButton(
              label: 'Pick Profile Photo',
              icon: Icons.photo_camera_outlined,
              onPressed: () async {
                final image = await picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 70,
                );
                if (image == null) return;
                final bytes = await image.readAsBytes();
                state.updateProfile(
                  profile.copyWith(bio: bio.text.trim()),
                  photoBytes: bytes,
                );
                if (sheetContext.mounted) Navigator.pop(sheetContext);
              },
            ),
            const SizedBox(height: 14),
            AppTextField(label: 'Full name', controller: name),
            const SizedBox(height: 10),
            AppTextField(label: 'Email or phone', controller: email),
            const SizedBox(height: 10),
            AppTextField(label: 'Phone for buyers', controller: phone),
            const SizedBox(height: 10),
            AppTextField(label: 'City', controller: city),
            const SizedBox(height: 10),
            AppTextField(label: 'Bio', controller: bio, maxLines: 3),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Save Profile',
              onPressed: () {
                state.updateProfile(
                  UserProfile(
                    fullName: name.text.trim(),
                    emailOrPhone: email.text.trim(),
                    phone: phone.text.trim(),
                    city: city.text.trim(),
                    bio: bio.text.trim(),
                  ),
                );
                Navigator.pop(sheetContext);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TrustedSellerCard extends StatelessWidget {
  const _TrustedSellerCard({required this.status, required this.onApply});

  final String status;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final approved = status == 'approved';
    final pending = status == 'pending';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  approved
                      ? Icons.verified_rounded
                      : Icons.verified_user_outlined,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    approved
                        ? 'Trusted seller'
                        : pending
                        ? 'Trusted seller pending'
                        : 'Become a trusted seller',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              approved
                  ? 'Your trusted badge is active.'
                  : pending
                  ? 'Your request is waiting for SukJuba approval.'
                  : 'Submit your seller details so SukJuba can review and approve your trusted badge.',
              style: const TextStyle(color: AppColors.muted, height: 1.35),
            ),
            if (!approved && !pending) ...[
              const SizedBox(height: 12),
              OutlinedActionButton(
                label: 'Become Trusted',
                icon: Icons.edit_document,
                onPressed: onApply,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileStats extends StatelessWidget {
  const _ProfileStats({required this.listings, required this.chats});

  final int listings;
  final int chats;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Expanded(
            child: _Stat(label: 'Listings', value: listings.toString()),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _Stat(label: 'Chats', value: chats.toString()),
          ),
        ],
      ),
    );
  }
}

class _AccountInfoRow extends StatelessWidget {
  const _AccountInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.muted,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value.isEmpty ? 'Not provided' : value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(label, style: const TextStyle(color: AppColors.muted)),
        ],
      ),
    );
  }
}
