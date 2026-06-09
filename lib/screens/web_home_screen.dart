import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../data/seed_data.dart';
import '../models/listing.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'item_details_screen.dart';

class WebHomeScreen extends StatefulWidget {
  const WebHomeScreen({
    super.key,
    required this.openCategory,
    required this.goToSell,
  });

  final ValueChanged<String> openCategory;
  final VoidCallback goToSell;

  @override
  State<WebHomeScreen> createState() => _WebHomeScreenState();
}

class _WebHomeScreenState extends State<WebHomeScreen> {
  final search = TextEditingController();

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final listings = state.byCategory('All', query: search.text);
    final promoted = state.listings.where((item) => item.promoted).toList();
    final featured = promoted.isNotEmpty
        ? promoted
        : state.listings.take(3).toList();
    final latest = listings.take(8).toList();

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(28, 22, 28, 34),
        children: [
          _WebTopBar(
            search: search,
            onSearch: (_) => setState(() {}),
            onSell: widget.goToSell,
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final showSidebar = constraints.maxWidth >= 1040;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showSidebar) ...[
                    SizedBox(
                      width: 245,
                      child: _MarketplaceSidebar(
                        onCategory: widget.openCategory,
                        totalListings: state.listings.length,
                      ),
                    ),
                    const SizedBox(width: 18),
                  ],
                  Expanded(
                    child: Column(
                      children: [
                        _WebHero(featured: featured, onSell: widget.goToSell),
                        const SizedBox(height: 18),
                        if (!showSidebar)
                          _CategoryStrip(onCategory: widget.openCategory),
                        if (!showSidebar) const SizedBox(height: 18),
                        _FeaturedStrip(
                          listings: latest,
                          saved: state.isSaved,
                          onSave: state.toggleSaved,
                          onOpen: _openListing,
                        ),
                        const SizedBox(height: 22),
                        _SectionTitle(
                          title: search.text.isEmpty
                              ? 'Fresh from the market'
                              : '${listings.length} matching listings',
                          action: 'Browse all',
                          onTap: () => widget.openCategory('All'),
                        ),
                        const SizedBox(height: 10),
                        listings.isEmpty
                            ? const EmptyState(
                                message: 'No listings match your search.',
                              )
                            : GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: listings.length,
                                gridDelegate:
                                    const SliverGridDelegateWithMaxCrossAxisExtent(
                                      maxCrossAxisExtent: 250,
                                      mainAxisExtent: 316,
                                      mainAxisSpacing: 16,
                                      crossAxisSpacing: 16,
                                    ),
                                itemBuilder: (context, index) {
                                  final listing = listings[index];
                                  return ListingCard(
                                    listing: listing,
                                    saved: state.isSaved(listing.id),
                                    onSave: () => state.toggleSaved(listing.id),
                                    onTap: () => _openListing(listing),
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _openListing(Listing listing) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ItemDetailsScreen(listing: listing)),
    );
  }
}

class _WebTopBar extends StatelessWidget {
  const _WebTopBar({
    required this.search,
    required this.onSearch,
    required this.onSell,
  });

  final TextEditingController search;
  final ValueChanged<String> onSearch;
  final VoidCallback onSell;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const BrandMark(size: 46, alignStart: true),
            const SizedBox(width: 24),
            Expanded(
              child: SearchBox(controller: search, onChanged: onSearch),
            ),
            const SizedBox(width: 14),
            FilledButton.icon(
              onPressed: onSell,
              icon: const Icon(Icons.add_business_rounded),
              label: const Text('Sell something'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MarketplaceSidebar extends StatelessWidget {
  const _MarketplaceSidebar({
    required this.onCategory,
    required this.totalListings,
  });

  final ValueChanged<String> onCategory;
  final int totalListings;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _PanelTitle('Categories'),
              const SizedBox(height: 12),
              for (final item in categories)
                _SidebarCategory(
                  icon: item.icon,
                  color: item.color,
                  label: item.label,
                  onTap: () => onCategory(item.label),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _PanelTitle('Market Snapshot'),
              const SizedBox(height: 14),
              _MetricLine(label: 'Live listings', value: '$totalListings'),
              const _MetricLine(label: 'Main city', value: 'Juba'),
              const _MetricLine(label: 'Chat ready', value: 'Yes'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _PanelTitle('Shop Safely'),
              SizedBox(height: 10),
              _SafetyLine(text: 'Meet in a public place.'),
              _SafetyLine(text: 'Check items before paying.'),
              _SafetyLine(text: 'Use chat to confirm details.'),
            ],
          ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

class _PanelTitle extends StatelessWidget {
  const _PanelTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w900,
        color: AppColors.ink,
      ),
    );
  }
}

class _SidebarCategory extends StatelessWidget {
  const _SidebarCategory({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}

class _MetricLine extends StatelessWidget {
  const _MetricLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: AppColors.muted)),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

class _SafetyLine extends StatelessWidget {
  const _SafetyLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.verified_user_outlined, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(height: 1.25, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryStrip extends StatelessWidget {
  const _CategoryStrip({required this.onCategory});

  final ValueChanged<String> onCategory;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 94,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final item = categories[index];
          return SizedBox(
            width: 144,
            child: InkWell(
              onTap: () => onCategory(item.label),
              borderRadius: BorderRadius.circular(8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.line),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(item.icon, color: item.color),
                      const Spacer(),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WebHero extends StatelessWidget {
  const _WebHero({required this.featured, required this.onSell});

  final List<Listing> featured;
  final VoidCallback onSell;

  @override
  Widget build(BuildContext context) {
    final main = featured.isEmpty ? null : featured.first;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      child: Text(
                        'Juba deals today',
                        style: TextStyle(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    main == null
                        ? 'Find great deals in South Sudan'
                        : main.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    main == null
                        ? 'A marketplace for phones, cars, homes, jobs, services, and everyday deals.'
                        : '${main.price} - ${main.location}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      FilledButton.icon(
                        onPressed: onSell,
                        icon: const Icon(Icons.campaign_rounded),
                        label: const Text('Post a listing'),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.cream,
                          foregroundColor: AppColors.primaryDark,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const _HeroBadge(
                        icon: Icons.chat_bubble_outline,
                        label: 'Chat with sellers',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 22),
            Expanded(
              flex: 2,
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: main == null
                      ? const ColoredBox(
                          color: AppColors.primary,
                          child: Icon(
                            Icons.storefront_rounded,
                            color: AppColors.cream,
                            size: 72,
                          ),
                        )
                      : RemoteOrMemoryImage(
                          url: main.imageUrl,
                          bytes: main.localImageBytes,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedStrip extends StatelessWidget {
  const _FeaturedStrip({
    required this.listings,
    required this.saved,
    required this.onSave,
    required this.onOpen,
  });

  final List<Listing> listings;
  final bool Function(String id) saved;
  final ValueChanged<String> onSave;
  final ValueChanged<Listing> onOpen;

  @override
  Widget build(BuildContext context) {
    if (listings.isEmpty) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _SectionTitle(
              title: 'Featured picks',
              action: 'Open categories',
              onTap: () {},
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 154,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: listings.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final listing = listings[index];
                  return _FeaturedItem(
                    listing: listing,
                    saved: saved(listing.id),
                    onSave: () => onSave(listing.id),
                    onOpen: () => onOpen(listing),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedItem extends StatelessWidget {
  const _FeaturedItem({
    required this.listing,
    required this.saved,
    required this.onSave,
    required this.onOpen,
  });

  final Listing listing;
  final bool saved;
  final VoidCallback onSave;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(8),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(8),
                ),
                child: SizedBox(
                  width: 116,
                  height: double.infinity,
                  child: RemoteOrMemoryImage(
                    url: listing.imageUrl,
                    bytes: listing.localImageBytes,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        listing.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        listing.price,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              listing.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: saved ? 'Unsave' : 'Save',
                            onPressed: onSave,
                            icon: Icon(
                              saved
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.action,
    required this.onTap,
  });

  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        TextButton(onPressed: onTap, child: Text(action)),
      ],
    );
  }
}
