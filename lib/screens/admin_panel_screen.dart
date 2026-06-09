import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  late Future<void> load;
  List<Map<String, dynamic>> profiles = [];
  List<Map<String, dynamic>> requests = [];
  List<Map<String, dynamic>> supportIssues = [];
  List<Map<String, dynamic>> wantedPosts = [];
  final notificationTitle = TextEditingController();
  final notificationBody = TextEditingController();

  @override
  void initState() {
    super.initState();
    load = _load();
  }

  @override
  void dispose() {
    notificationTitle.dispose();
    notificationBody.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final state = AppScope.of(context);
    final results = await Future.wait([
      state.fetchAdminProfiles(),
      state.fetchAdminTrustedRequests(),
      state.fetchAdminSupportIssues(),
      state.fetchAdminWantedPosts(),
    ]);
    profiles = results[0];
    requests = results[1];
    supportIssues = results[2];
    wantedPosts = results[3];
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Control Panel')),
      body: !state.canOpenAdminPanel
          ? const EmptyState(message: 'Admin access is for SukJuba support.')
          : FutureBuilder<void>(
              future: load,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      EmptyState(
                        message:
                            'Could not load the control panel. ${snapshot.error}',
                      ),
                    ],
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    final nextLoad = _load();
                    setState(() => load = nextLoad);
                    await nextLoad;
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _AdminStat(
                              label: 'Users',
                              value: profiles.length.toString(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _AdminStat(
                              label: 'Trust requests',
                              value: requests.length.toString(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _AdminStat(
                              label: 'Support',
                              value: supportIssues.length.toString(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _AdminStat(
                              label: 'Wanted',
                              value: wantedPosts.length.toString(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _AdminNotificationComposer(
                        title: notificationTitle,
                        body: notificationBody,
                        onSend: () async {
                          if (notificationTitle.text.trim().isEmpty ||
                              notificationBody.text.trim().isEmpty) {
                            showMessage(
                              context,
                              'Add a notification title and message.',
                            );
                            return;
                          }
                          await state.createAdminNotification(
                            title: notificationTitle.text.trim(),
                            body: notificationBody.text.trim(),
                          );
                          if (!context.mounted) return;
                          notificationTitle.clear();
                          notificationBody.clear();
                          setState(() {});
                          showMessage(context, 'Notification created.');
                        },
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Trusted seller approvals',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 8),
                      if (requests.isEmpty)
                        const EmptyState(message: 'No trusted requests found.')
                      else
                        for (final request in requests) ...[
                          _TrustedRequestTile(
                            request: request,
                            onReview: (status) async {
                              await state.reviewTrustedRequest(
                                requestId: request['id'].toString(),
                                userId: request['user_id'].toString(),
                                status: status,
                              );
                              if (!context.mounted) return;
                              showMessage(context, 'Request $status.');
                              setState(() => load = _load());
                            },
                          ),
                          const SizedBox(height: 10),
                        ],
                      const SizedBox(height: 18),
                      Text(
                        'Help & support',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 8),
                      if (supportIssues.isEmpty)
                        const EmptyState(message: 'No support issues found.')
                      else
                        for (final issue in supportIssues)
                          _AdminInfoTile(
                            icon: Icons.support_agent_rounded,
                            title: issue['subject']?.toString() ?? 'Issue',
                            subtitle:
                                '${issue['topic'] ?? ''}\n${issue['message'] ?? ''}\n${issue['user_email'] ?? ''} - ${issue['created_at'] ?? ''}',
                          ),
                      const SizedBox(height: 18),
                      Text(
                        'Wanted posts',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 8),
                      if (wantedPosts.isEmpty)
                        const EmptyState(message: 'No wanted posts found.')
                      else
                        for (final post in wantedPosts)
                          _AdminInfoTile(
                            icon: Icons.campaign_outlined,
                            title: post['title']?.toString() ?? 'Wanted post',
                            subtitle:
                                '${post['category'] ?? ''} - ${post['budget'] ?? ''}\n${post['description'] ?? ''}\n${post['user_email'] ?? ''} - ${post['created_at'] ?? ''}',
                          ),
                      const SizedBox(height: 18),
                      Text(
                        'Recent users',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 8),
                      if (profiles.isEmpty)
                        const EmptyState(message: 'No users found.')
                      else
                        for (final profile in profiles)
                          ListTile(
                            leading: const Icon(Icons.person_outline),
                            title: Text(profile['full_name']?.toString() ?? ''),
                            subtitle: Text(
                              '${profile['email_or_phone'] ?? ''}\n${profile['city'] ?? ''} - ${profile['trusted_seller_status'] ?? 'none'}\nJoined: ${profile['created_at'] ?? 'unknown'}',
                            ),
                            isThreeLine: true,
                          ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _AdminStat extends StatelessWidget {
  const _AdminStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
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

class _AdminNotificationComposer extends StatelessWidget {
  const _AdminNotificationComposer({
    required this.title,
    required this.body,
    required this.onSend,
  });

  final TextEditingController title;
  final TextEditingController body;
  final Future<void> Function() onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create notification',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          AppTextField(label: 'Title', controller: title),
          const SizedBox(height: 10),
          AppTextField(label: 'Message', controller: body, maxLines: 3),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'Send Notification',
            icon: Icons.notifications_active_outlined,
            onPressed: () => onSend(),
          ),
        ],
      ),
    );
  }
}

class _AdminInfoTile extends StatelessWidget {
  const _AdminInfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      isThreeLine: true,
    );
  }
}

class _TrustedRequestTile extends StatelessWidget {
  const _TrustedRequestTile({required this.request, required this.onReview});

  final Map<String, dynamic> request;
  final ValueChanged<String> onReview;

  @override
  Widget build(BuildContext context) {
    final status = request['status']?.toString() ?? 'pending';
    final pending = status == 'pending';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            request['full_name']?.toString() ?? 'Seller',
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            '${request['market_location'] ?? ''} - $status',
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 6),
          Text(
            '${request['business_name'] ?? 'Business'}\n${request['reason'] ?? ''}\n${request['email_or_phone'] ?? ''}',
            style: const TextStyle(height: 1.35),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedActionButton(
                  label: 'Reject',
                  icon: Icons.close_rounded,
                  onPressed: pending ? () => onReview('rejected') : () {},
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  label: 'Approve',
                  icon: Icons.check_rounded,
                  onPressed: pending ? () => onReview('approved') : () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
