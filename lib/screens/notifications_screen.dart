import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../models/app_notification.dart';
import '../models/listing.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'chat_screen.dart';
import 'item_details_screen.dart';
import 'wanted_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final items = state.notifications;
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: items.isEmpty
          ? const EmptyState(message: 'No notifications yet.')
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                return _NotificationTile(
                  notification: item,
                  onTap: () => _openNotification(context, item),
                );
              },
            ),
    );
  }

  void _openNotification(BuildContext context, AppNotification notification) {
    final state = AppScope.of(context);
    state.markNotificationRead(notification.id);
    final targetId = notification.targetId;
    if (notification.type == 'chat' && targetId != null) {
      final listing = _findListing(state.listings, targetId);
      if (listing != null) {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => ChatScreen(listing: listing)));
        return;
      }
    }
    if (notification.type == 'listing' && targetId != null) {
      final listing = _findListing(state.listings, targetId);
      if (listing != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ItemDetailsScreen(listing: listing),
          ),
        );
        return;
      }
    }
    if (notification.type == 'wanted') {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const WantedScreen()));
    }
  }

  Listing? _findListing(List<Listing> listings, String id) {
    for (final listing in listings) {
      if (listing.id == id) return listing;
    }
    return null;
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = notification.createdAt;
    final stamp =
        '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: notification.read
              ? Theme.of(context).cardColor
              : AppColors.primarySoft,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Icon(
              notification.type == 'wanted'
                  ? Icons.campaign_outlined
                  : notification.type == 'chat'
                  ? Icons.chat_bubble_outline
                  : Icons.notifications_none_rounded,
              color: AppColors.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    notification.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    stamp,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
