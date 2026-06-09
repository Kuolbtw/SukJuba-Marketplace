import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'admin_panel_screen.dart';
import 'auth_screen.dart';
import 'category_screen.dart';
import 'chat_list_screen.dart';
import 'home_screen.dart';
import 'info_screen.dart';
import 'post_item_screen.dart';
import 'profile_screen.dart';
import 'saved_items_screen.dart';
import 'wanted_screen.dart';
import 'web_home_screen.dart';

class MarketplaceShell extends StatefulWidget {
  const MarketplaceShell({super.key});

  @override
  State<MarketplaceShell> createState() => _MarketplaceShellState();
}

class _MarketplaceShellState extends State<MarketplaceShell>
    with WidgetsBindingObserver {
  int index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      final appState = AppScope.of(context);
      appState.syncFromSupabase();
      appState.loadChatSummaries();
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final useWebHome = wide;
    final pages = [
      useWebHome
          ? WebHomeScreen(
              openCategory: _openCategory,
              goToSell: () => setState(() => index = 2),
            )
          : HomeScreen(
              openCategory: _openCategory,
              goToSell: () => setState(() => index = 2),
              goToWanted: _openWanted,
            ),
      const ChatListScreen(),
      PostItemScreen(onPublished: (_) => setState(() => index = 0)),
      const SavedItemsScreen(),
      const ProfileScreen(),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        if (wide) {
          return Scaffold(
            body: Column(
              children: [
                _WebsiteHeader(
                  selectedIndex: index,
                  onSelected: (value) => setState(() => index = value),
                ),
                if (appState.offlineMode) const _OfflineNotice(),
                Expanded(
                  child: ColoredBox(
                    color: AppColors.background,
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1240),
                        child: IndexedStack(index: index, children: pages),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return Scaffold(
          drawer: _SukJubaDrawer(
            onSelect: (value) => setState(() => index = value),
          ),
          body: Column(
            children: [
              if (appState.offlineMode) const _OfflineNotice(),
              Expanded(
                child: IndexedStack(index: index, children: pages),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: (value) => setState(() => index = value),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.chat_bubble_outline),
                selectedIcon: Icon(Icons.chat_bubble),
                label: 'Chat',
              ),
              NavigationDestination(
                icon: Icon(Icons.add_circle_outline),
                selectedIcon: Icon(Icons.add_circle),
                label: 'Sell',
              ),
              NavigationDestination(
                icon: Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite),
                label: 'Saved',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }

  void _openCategory(String category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CategoryScreen(initialCategory: category),
      ),
    );
  }

  void _openWanted() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const WantedScreen()));
  }
}

class _OfflineNotice extends StatelessWidget {
  const _OfflineNotice();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.danger,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.wifi_off_rounded, color: Colors.white),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Network error. Showing saved/local content until the connection returns.',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => AppScope.of(context).syncFromSupabase(),
                child: const Text(
                  'Retry',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebsiteHeader extends StatelessWidget {
  const _WebsiteHeader({required this.selectedIndex, required this.onSelected});

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const BrandMark(size: 42, alignStart: true),
                const SizedBox(width: 28),
                _WebsiteNavButton(
                  icon: Icons.home_outlined,
                  label: 'Home',
                  selected: selectedIndex == 0,
                  onTap: () => onSelected(0),
                ),
                _WebsiteNavButton(
                  icon: Icons.chat_bubble_outline,
                  label: 'Chat',
                  selected: selectedIndex == 1,
                  onTap: () => onSelected(1),
                ),
                _WebsiteNavButton(
                  icon: Icons.favorite_border,
                  label: 'Saved',
                  selected: selectedIndex == 3,
                  onTap: () => onSelected(3),
                ),
                _WebsiteNavButton(
                  icon: Icons.person_outline,
                  label: 'Profile',
                  selected: selectedIndex == 4,
                  onTap: () => onSelected(4),
                ),
                if (state.canOpenAdminPanel)
                  _WebsiteNavButton(
                    icon: Icons.admin_panel_settings_outlined,
                    label: 'Control Panel',
                    selected: false,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AdminPanelScreen(),
                      ),
                    ),
                  ),
                const SizedBox(width: 10),
                FilledButton.icon(
                  onPressed: () => onSelected(2),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Post item'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.outlined(
                  tooltip: 'Logout',
                  onPressed: () async {
                    await state.signOut();
                    if (!context.mounted) return;
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const AuthScreen()),
                      (_) => false,
                    );
                  },
                  icon: const Icon(Icons.logout_rounded),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WebsiteNavButton extends StatelessWidget {
  const _WebsiteNavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: TextButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 19),
        label: Text(label),
        style: TextButton.styleFrom(
          foregroundColor: selected ? AppColors.primary : AppColors.ink,
          backgroundColor: selected ? AppColors.primarySoft : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _SukJubaDrawer extends StatelessWidget {
  const _SukJubaDrawer({required this.onSelect});

  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 58, 22, 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primaryDark, AppColors.primary],
              ),
            ),
            child: const BrandMark(
              size: 54,
              showName: true,
              light: true,
              alignStart: true,
            ),
          ),
          MenuTile(
            icon: Icons.home_outlined,
            title: 'Home',
            onTap: () => _go(context, 0),
          ),
          MenuTile(
            icon: Icons.grid_view_outlined,
            title: 'Categories',
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CategoryScreen(initialCategory: 'All'),
                ),
              );
            },
          ),
          MenuTile(
            icon: Icons.inventory_2_outlined,
            title: 'Post Item',
            onTap: () => _go(context, 2),
          ),
          MenuTile(
            icon: Icons.chat_bubble_outline,
            title: 'My Chats',
            onTap: () => _go(context, 1),
          ),
          MenuTile(
            icon: Icons.favorite_border,
            title: 'Saved Items',
            onTap: () => _go(context, 3),
          ),
          MenuTile(
            icon: Icons.person_outline,
            title: 'Profile',
            onTap: () => _go(context, 4),
          ),
          if (AppScope.of(context).canOpenAdminPanel)
            MenuTile(
              icon: Icons.admin_panel_settings_outlined,
              title: 'Control Panel',
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdminPanelScreen()),
                );
              },
            ),
          MenuTile(
            icon: Icons.shield_outlined,
            title: 'Safety Policy',
            onTap: () {
              Navigator.pop(context);
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => InfoScreen.safety()));
            },
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(18),
            child: OutlinedActionButton(
              label: 'Logout',
              icon: Icons.logout_rounded,
              onPressed: () async {
                await AppScope.of(context).signOut();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (_) => false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _go(BuildContext context, int value) {
    Navigator.pop(context);
    onSelect(value);
  }
}
