import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'auth_screen.dart';
import 'info_screen.dart';
import 'wanted_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notifications = true;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Marketplace Settings')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SwitchListTile(
            value: notifications,
            onChanged: (value) => setState(() => notifications = value),
            title: const Text('Notifications'),
            subtitle: const Text('Receive chat and listing alerts'),
          ),
          SwitchListTile(
            value: state.themeMode == ThemeMode.dark,
            onChanged: (value) {
              state.setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
              showMessage(
                context,
                value ? 'Dark mode activated.' : 'Light mode activated.',
              );
            },
            title: const Text('Dark Mode'),
            subtitle: const Text('Use dark theme for app screens'),
          ),
          const Divider(height: 32),
          ListTile(
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const Text('Privacy'),
            subtitle: const Text(
              'Show only the contact details on your profile',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => InfoScreen.privacy())),
          ),
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: const Text('Marketplace Area'),
            subtitle: Text(state.profile.city),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const MarketAreaScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.favorite_border),
            title: const Text('Wanted Requests'),
            subtitle: const Text('Post what you want to buy'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const WantedScreen())),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About SukJuba'),
            subtitle: const Text(
              'A secure buy and sell marketplace for South Sudan.',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => InfoScreen.about())),
          ),
          const Divider(height: 32),
          OutlinedActionButton(
            label: 'Logout',
            icon: Icons.logout_rounded,
            onPressed: () async {
              await state.signOut();
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const AuthScreen()),
                (_) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
