import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../app/app_colors.dart';
import '../models/listing.dart';
import '../services/phone_service.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'chat_screen.dart';
import 'seller_profile_screen.dart';

class ItemDetailsScreen extends StatefulWidget {
  const ItemDetailsScreen({super.key, required this.listing});

  final Listing listing;

  @override
  State<ItemDetailsScreen> createState() => _ItemDetailsScreenState();
}

class _ItemDetailsScreenState extends State<ItemDetailsScreen> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final state = AppScope.of(context);
    final saved = state.isSaved(listing.id);
    final gallery = <Widget>[
      for (final bytes in listing.galleryBytes)
        Image.memory(bytes, fit: BoxFit.cover),
      if (listing.galleryBytes.isEmpty && listing.localImageBytes != null)
        Image.memory(listing.localImageBytes!, fit: BoxFit.cover),
      for (final url in listing.imageUrls) RemoteOrMemoryImage(url: url),
      if (listing.galleryBytes.isEmpty &&
          listing.localImageBytes == null &&
          listing.imageUrls.isEmpty)
        RemoteOrMemoryImage(url: listing.imageUrl),
    ];
    final thumbnails = <Widget>[
      for (final bytes in listing.galleryBytes)
        Image.memory(bytes, fit: BoxFit.cover),
      if (listing.galleryBytes.isEmpty && listing.localImageBytes != null)
        Image.memory(listing.localImageBytes!, fit: BoxFit.cover),
      for (final url in listing.imageUrls) RemoteOrMemoryImage(url: url),
      if (listing.galleryBytes.isEmpty &&
          listing.localImageBytes == null &&
          listing.imageUrls.isEmpty)
        RemoteOrMemoryImage(url: listing.imageUrl),
    ];
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Share',
            onPressed: () => Share.share(
              'Check out this listing on SukJuba: ${listing.title} for ${listing.price} in ${listing.location}.',
            ),
            icon: const Icon(Icons.ios_share_rounded),
          ),
          IconButton(
            tooltip: saved ? 'Unsave' : 'Save',
            onPressed: () => state.toggleSaved(listing.id),
            icon: Icon(
              saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 1,
              child: gallery.length > 1
                  ? PageView.builder(
                      controller: _pageController,
                      itemCount: gallery.length,
                      itemBuilder: (context, index) => gallery[index],
                    )
                  : gallery.first,
            ),
          ),
          if (thumbnails.length > 1) ...[
            const SizedBox(height: 12),
            SizedBox(
              height: 78,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: thumbnails.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) => InkWell(
                  onTap: () => _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 78,
                      height: 78,
                      child: thumbnails[index],
                    ),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  listing.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                listing.price,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: AppColors.muted,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  listing.location,
                  style: const TextStyle(color: AppColors.muted),
                ),
              ),
              Text(
                listing.time,
                style: const TextStyle(color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            'Description',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(listing.description, style: const TextStyle(height: 1.45)),
          if (listing.details.isNotEmpty) ...[
            const SizedBox(height: 22),
            Text(
              'Details',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: listing.details.entries
                    .map(
                      (entry) => ListTile(
                        dense: true,
                        title: Text(
                          entry.key,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        trailing: Text(entry.value),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
          const SizedBox(height: 22),
          const PolicyNotice(
            icon: Icons.shield_outlined,
            text:
                'Do not trust anyone blindly. Meet in a busy public place, verify the seller, inspect the item before payment, and report anything suspicious.',
          ),
          const SizedBox(height: 14),
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SellerProfileScreen(listing: listing),
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: AppColors.primary,
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          listing.sellerName,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        Text(
                          '${listing.sellerCity} - tap to view seller info',
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: 'Chat with Seller',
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
