import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../data/seed_data.dart';
import '../models/listing.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'admin_panel_screen.dart';
import 'item_details_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.openCategory,
    required this.goToSell,
    required this.goToWanted,
  });

  final ValueChanged<String> openCategory;
  final VoidCallback goToSell;
  final VoidCallback goToWanted;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final search = TextEditingController();
  int _listingRefreshSeed = 0;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final allItems = state.byCategory('All', query: search.text);
    final nearbyItems = state.listings.where((item) {
      final city = state.profile.city.toLowerCase();
      return item.location.toLowerCase().contains(city) ||
          item.sellerCity.toLowerCase().contains(city);
    }).toList();
    final items = _rotatedListings(
      search.text.isEmpty && nearbyItems.isNotEmpty ? nearbyItems : allItems,
    );
    final sectionTitle = search.text.isEmpty
        ? 'Popular Near You'
        : '${allItems.length} Search Results';

    final width = MediaQuery.of(context).size.width;
    final categoryCols = (width ~/ 90).clamp(2, 4);
    final listingCols = (width ~/ 180).clamp(2, 4);
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _refreshListings,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            18,
            MediaQuery.of(context).padding.top + 14,
            18,
            MediaQuery.of(context).padding.bottom + 28,
          ),
          children: [
            _HomeHeader(
              name: state.profile.fullName,
              city: state.profile.city,
              notifications: state.notificationCount,
              showAdminButton: state.canOpenAdminPanel,
              onNotificationsTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              ),
              onAdminTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AdminPanelScreen()),
              ),
            ),
            const SizedBox(height: 16),
            SearchBox(controller: search, onChanged: (_) => setState(() {})),
            const SizedBox(height: 18),
            _DealBanner(
              onPost: widget.goToSell,
              onWanted: widget.goToWanted,
              promoted: state.listings.where((item) => item.promoted).toList(),
            ),
            const SizedBox(height: 22),
            _SectionHeader(
              title: 'Categories',
              action: 'See all',
              onTap: () => widget.openCategory('All'),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: categoryCols.toInt(),
                mainAxisExtent: 86,
                crossAxisSpacing: 10,
                mainAxisSpacing: 14,
              ),
              itemBuilder: (context, index) {
                final item = categories[index];
                return CategoryTile(
                  item: item,
                  onTap: () => widget.openCategory(item.label),
                );
              },
            ),
            const SizedBox(height: 22),
            _SectionHeader(
              title: sectionTitle,
              action: 'See all',
              extraAction: 'Refresh',
              onExtraTap: _refreshListings,
              onTap: () => widget.openCategory('All'),
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              const EmptyState(message: 'No listings match your search.')
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: listingCols.toInt(),
                  mainAxisExtent: 225,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
                itemBuilder: (context, index) {
                  final listing = items[index];
                  return ListingCard(
                    listing: listing,
                    saved: state.isSaved(listing.id),
                    onSave: () => state.toggleSaved(listing.id),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ItemDetailsScreen(listing: listing),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  List<Listing> _rotatedListings(List<Listing> source) {
    if (source.length < 2) return source;
    final items = [...source];
    items.shuffle(Random(_listingRefreshSeed));
    return items;
  }

  Future<void> _refreshListings() async {
    await AppScope.of(context).syncFromSupabase();
    if (!mounted) return;
    setState(() => _listingRefreshSeed++);
  }
}

class _DealBanner extends StatefulWidget {
  const _DealBanner({
    required this.onPost,
    required this.onWanted,
    required this.promoted,
  });

  final VoidCallback onPost;
  final VoidCallback onWanted;
  final List<Listing> promoted;

  @override
  State<_DealBanner> createState() => _DealBannerState();
}

class _DealBannerState extends State<_DealBanner> {
  final controller = PageController();
  Timer? timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted || !controller.hasClients) return;
      final slides = _slidesCount;
      final next = ((controller.page ?? 0).round() + 1) % slides;
      controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    controller.dispose();
    super.dispose();
  }

  int get _slidesCount => _slides.length;

  List<_DealSlide> get _slides {
    final slides = <_DealSlide>[
      _DealSlide(
        title: 'Find Great Deals',
        subtitle: 'Browse fresh items from sellers near you.',
        button: 'Post an Item',
        icon: Icons.storefront_rounded,
        colors: const [AppColors.primaryDark, AppColors.primary],
        onTap: widget.onPost,
      ),
      _DealSlide(
        title: 'Post a Wanted Request',
        subtitle: 'Tell sellers what you need and let offers come to you.',
        button: 'Post Wanted',
        icon: Icons.search_rounded,
        colors: const [Color(0xFF7A3E00), Color(0xFFE08A1E)],
        onTap: widget.onWanted,
      ),
      _DealSlide(
        title: 'Safer Local Trading',
        subtitle: 'Chat, inspect items, and meet in public before payment.',
        button: 'Start Selling',
        icon: Icons.verified_user_outlined,
        colors: const [Color(0xFF123C69), Color(0xFF2A78B8)],
        onTap: widget.onPost,
      ),
    ];
    for (final listing in widget.promoted.take(3)) {
      slides.add(
        _DealSlide(
          title: listing.title,
          subtitle: '${listing.price} in ${listing.location}',
          button: 'Post an Item',
          icon: Icons.campaign_rounded,
          colors: const [Color(0xFF4B2E83), Color(0xFF7C5CC4)],
          onTap: widget.onPost,
        ),
      );
    }
    return slides;
  }

  @override
  Widget build(BuildContext context) {
    final slides = _slides;
    return SizedBox(
      height: 182,
      child: PageView.builder(
        controller: controller,
        itemCount: slides.length,
        itemBuilder: (context, index) {
          final slide = slides[index];
          return Container(
            margin: const EdgeInsets.only(right: 10),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: LinearGradient(
                colors: slide.colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        slide.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        slide.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.tonal(
                          onPressed: slide.onTap,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.cream,
                            foregroundColor: AppColors.primaryDark,
                            visualDensity: VisualDensity.compact,
                            minimumSize: const Size(0, 36),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(slide.button),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(slide.icon, size: 40, color: AppColors.cream),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DealSlide {
  const _DealSlide({
    required this.title,
    required this.subtitle,
    required this.button,
    required this.icon,
    required this.colors,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String button;
  final IconData icon;
  final List<Color> colors;
  final VoidCallback onTap;
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.name,
    required this.city,
    required this.notifications,
    this.showAdminButton = false,
    this.onNotificationsTap,
    this.onAdminTap,
  });

  final String name;
  final String city;
  final int notifications;
  final bool showAdminButton;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onAdminTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const BrandMark(size: 44, showName: false),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hi, $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 2),
                  Flexible(
                    child: Text(
                      '$city, South Sudan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton.filledTonal(
              tooltip: 'Notifications',
              onPressed: onNotificationsTap,
              icon: const Icon(Icons.notifications_none_rounded),
            ),
            if (notifications > 0)
              Positioned(
                right: 4,
                top: 2,
                child: CircleAvatar(
                  radius: 8,
                  backgroundColor: AppColors.primary,
                  child: Text(
                    notifications > 9 ? '9+' : '$notifications',
                    style: const TextStyle(color: Colors.white, fontSize: 9),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 6),
        if (showAdminButton)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: IconButton.filledTonal(
              tooltip: 'Control Panel',
              onPressed: onAdminTap,
              icon: const Icon(Icons.admin_panel_settings_outlined),
            ),
          ),
        Builder(
          builder: (context) => IconButton.filled(
            tooltip: 'Menu',
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(Icons.menu_rounded),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onTap,
    this.extraAction,
    this.onExtraTap,
  });

  final String title;
  final String action;
  final VoidCallback onTap;
  final String? extraAction;
  final VoidCallback? onExtraTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
        ),
        if (extraAction != null)
          TextButton(onPressed: onExtraTap, child: Text(extraAction!)),
        TextButton(onPressed: onTap, child: Text(action)),
      ],
    );
  }
}
