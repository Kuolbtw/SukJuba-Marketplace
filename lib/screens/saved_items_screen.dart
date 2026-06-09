import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'item_details_screen.dart';

class SavedItemsScreen extends StatelessWidget {
  const SavedItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final saved = state.savedListings();
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Items')),
      body: saved.isEmpty
          ? const EmptyState(
              message: 'Tap the heart on any item to save it here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(18),
              itemCount: saved.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, index) => ListingRow(
                listing: saved[index],
                saved: true,
                onSave: () => state.toggleSaved(saved[index].id),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ItemDetailsScreen(listing: saved[index]),
                  ),
                ),
              ),
            ),
    );
  }
}
