import 'package:flutter/material.dart';

import '../app/app_colors.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final subject = TextEditingController();
  final message = TextEditingController();
  String topic = 'Listing problem';
  bool sending = false;

  @override
  void dispose() {
    subject.dispose();
    message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topics = [
      'Listing problem',
      'Payment safety',
      'Account help',
      'Report user',
      'App bug',
      'Other',
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const PolicyNotice(
            icon: Icons.support_agent_rounded,
            text:
                'Send support issues here or email sukjuba.support@gmail.com. Your team can reply by email.',
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: topics.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 54,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final value = topics[index];
              final selected = value == topic;
              return ChoiceChip(
                selected: selected,
                label: SizedBox(
                  width: double.infinity,
                  child: Text(value, textAlign: TextAlign.center),
                ),
                onSelected: (_) => setState(() => topic = value),
                selectedColor: AppColors.primarySoft,
              );
            },
          ),
          const SizedBox(height: 18),
          AppTextField(label: 'Subject', controller: subject),
          const SizedBox(height: 12),
          AppTextField(
            label: 'Issue',
            hint: 'Explain what happened...',
            controller: message,
            maxLines: 5,
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: sending ? 'Sending...' : 'Send Issue',
            icon: Icons.send_rounded,
            onPressed: sending ? () {} : _send,
          ),
        ],
      ),
    );
  }

  Future<void> _send() async {
    if (subject.text.trim().isEmpty || message.text.trim().isEmpty) {
      showMessage(context, 'Add a subject and issue details.');
      return;
    }
    setState(() => sending = true);
    try {
      await AppScope.of(context).submitSupportIssue(
        topic: topic,
        subject: subject.text.trim(),
        message: message.text.trim(),
      );
      if (!mounted) return;
      subject.clear();
      message.clear();
      showMessage(context, 'Support issue sent.');
    } catch (_) {
      if (mounted) showMessage(context, 'Could not send support issue.');
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }
}
