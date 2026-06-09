import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../models/listing.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    // Only show chats that are already loaded in `state.chats` (i.e. chats
    // the user has opened or that were explicitly loaded). This prevents
    // preloading messages for all listings and keeps new users' chat list empty.
    final active = state.chats.entries
        .where((entry) => entry.value.isNotEmpty)
        .map(
          (entry) => state.listings.firstWhere(
            (l) => l.id == entry.key,
            orElse: () => Listing(
              id: entry.key,
              title: 'Unknown',
              category: 'More',
              price: '',
              location: '',
              imageUrl: '',
              sellerName: 'Seller',
              sellerPhone: '',
              sellerEmail: '',
              sellerCity: '',
              time: '',
              description: '',
            ),
          ),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Chats'),
        actions: [
          IconButton(
            tooltip: 'Search chats',
            onPressed: () => showMessage(context, 'Chat search coming soon.'),
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: active.isEmpty
          ? const EmptyState(
              message: 'No chats yet. Message a seller to begin.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
              itemCount: active.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = active[index];
                final last = state.messagesFor(item.id).last;
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(listing: item),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.line),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .04),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: 60,
                            height: 60,
                            child: RemoteOrMemoryImage(
                              url: item.imageUrl,
                              bytes: item.localImageBytes,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.sellerName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    item.time,
                                    style: const TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                last.hasImage ? 'Image attachment' : last.body,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.muted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
