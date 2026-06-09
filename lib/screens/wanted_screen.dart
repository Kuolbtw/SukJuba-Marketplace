import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../data/seed_data.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';

class WantedScreen extends StatefulWidget {
  const WantedScreen({super.key});

  @override
  State<WantedScreen> createState() => _WantedScreenState();
}

class _WantedScreenState extends State<WantedScreen> {
  final title = TextEditingController();
  final budget = TextEditingController();
  final location = TextEditingController(text: 'Juba, South Sudan');
  final description = TextEditingController();
  final search = TextEditingController();
  String category = 'Electronics';
  bool sending = false;

  @override
  void dispose() {
    title.dispose();
    budget.dispose();
    location.dispose();
    description.dispose();
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final posts = state.searchWantedPosts(search.text);
    return Scaffold(
      appBar: AppBar(title: const Text('Wanted Post')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const PolicyNotice(
            icon: Icons.search_rounded,
            text:
                'Create a wanted request so sellers know what you are looking for.',
          ),
          const SizedBox(height: 18),
          AppTextField(label: 'What do you want?', controller: title),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: category,
            items: categories
                .map(
                  (item) => DropdownMenuItem(
                    value: item.label,
                    child: Text(item.label),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => category = value ?? category),
            decoration: fieldDecoration('Category'),
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Budget',
            hint: 'e.g. \$300 or 50000 SSP',
            controller: budget,
          ),
          const SizedBox(height: 12),
          AppTextField(label: 'Location', controller: location),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Details',
            hint: 'Describe condition, size, timing, or other needs...',
            controller: description,
            maxLines: 5,
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: sending ? 'Posting...' : 'Post Wanted',
            icon: Icons.upload_rounded,
            onPressed: sending ? () {} : _submit,
          ),
          const SizedBox(height: 26),
          Text(
            'Wanted board',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          SearchBox(controller: search, onChanged: (_) => setState(() {})),
          const SizedBox(height: 12),
          if (posts.isEmpty)
            const EmptyState(message: 'No wanted posts yet.')
          else
            for (final post in posts) ...[
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      post.title,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${post.category} - ${post.budget.isEmpty ? 'Open budget' : post.budget}',
                      style: const TextStyle(color: AppColors.primary),
                    ),
                    const SizedBox(height: 6),
                    Text(post.description),
                    const SizedBox(height: 8),
                    Text(
                      '${post.userName} - ${post.location}',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (title.text.trim().isEmpty || description.text.trim().isEmpty) {
      showMessage(context, 'Add what you want and details.');
      return;
    }
    setState(() => sending = true);
    try {
      await AppScope.of(context).submitWantedPost(
        title: title.text.trim(),
        category: category,
        budget: budget.text.trim(),
        location: location.text.trim(),
        description: description.text.trim(),
      );
      if (!mounted) return;
      title.clear();
      budget.clear();
      description.clear();
      showMessage(context, 'Wanted post sent.');
    } catch (_) {
      if (mounted) showMessage(context, 'Could not post wanted request.');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }
}
