import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';

class AppReviewScreen extends StatefulWidget {
  const AppReviewScreen({super.key});

  @override
  State<AppReviewScreen> createState() => _AppReviewScreenState();
}

class _AppReviewScreenState extends State<AppReviewScreen> {
  final title = TextEditingController();
  final body = TextEditingController();
  int rating = 5;
  bool sending = false;

  @override
  void dispose() {
    title.dispose();
    body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App Review')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const PolicyNotice(
            icon: Icons.rate_review_outlined,
            text:
                'Your review helps improve Suk Juba. Reviews are stored with your profile name and email.',
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (index) => IconButton(
                onPressed: () => setState(() => rating = index + 1),
                icon: Icon(
                  index < rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: AppColors.accent,
                  size: 34,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          AppTextField(label: 'Review title', controller: title),
          const SizedBox(height: 12),
          AppTextField(label: 'Your review', controller: body, maxLines: 5),
          const SizedBox(height: 18),
          PrimaryButton(
            label: sending ? 'Submitting...' : 'Submit Review',
            icon: Icons.check_rounded,
            onPressed: sending ? () {} : _submit,
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    if (title.text.trim().isEmpty || body.text.trim().isEmpty) {
      showMessage(context, 'Add a title and review.');
      return;
    }
    setState(() => sending = true);
    try {
      await AppScope.of(context).submitReview(
        rating: rating,
        title: title.text.trim(),
        body: body.text.trim(),
      );
      if (!mounted) return;
      title.clear();
      body.clear();
      showMessage(context, 'Review submitted.');
    } catch (_) {
      if (mounted) showMessage(context, 'Could not submit review.');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }
}
