import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'item_details_screen.dart';
import 'post_item_screen.dart';

class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final mine = state.myListings();
    return Scaffold(
      appBar: AppBar(title: const Text('My Listings')),
      body: mine.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'You have no listings yet. Tap Sell to add your first item.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(18),
              itemCount: mine.length,
              separatorBuilder: (_, index) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final listing = mine[index];
                return Column(
                  children: [
                    ListingRow(
                      listing: listing,
                      saved: state.isSaved(listing.id),
                      onSave: () => state.toggleSaved(listing.id),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ItemDetailsScreen(listing: listing),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedActionButton(
                            label: 'Edit',
                            icon: Icons.edit_outlined,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    PostItemScreen(editingListing: listing),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedActionButton(
                            label: listing.promoted ? 'Promoted' : 'Promote',
                            icon: Icons.campaign_outlined,
                            onPressed: listing.promoted
                                ? () {}
                                : () async {
                                    await state.promoteListing(listing.id);
                                    if (context.mounted) {
                                      showMessage(
                                        context,
                                        'Listing promoted in Find Great Deals.',
                                      );
                                    }
                                  },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedActionButton(
                            label: 'Delete',
                            icon: Icons.delete_outline,
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (dialogContext) => AlertDialog(
                                  title: const Text('Delete listing?'),
                                  content: Text(
                                    'Remove "${listing.title}" from SukJuba.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(dialogContext, false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.pop(dialogContext, true),
                                      child: const Text('Delete'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm != true) return;
                              await state.deleteListing(listing.id);
                              if (context.mounted) {
                                showMessage(context, 'Listing deleted.');
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
    );
  }
}
