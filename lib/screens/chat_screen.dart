import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../app/app_colors.dart';
import '../models/listing.dart';
import '../state/app_scope.dart';
import '../widgets/app_widgets.dart';
import 'item_details_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.listing});

  final Listing listing;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final picker = ImagePicker();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final messages = state.messagesFor(widget.listing.id);
    final hasStarted = messages.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const CircleAvatar(
              backgroundColor: AppColors.primary,
              child: Icon(Icons.person, color: Colors.white),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.listing.sellerName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  hasStarted ? 'Active in this chat' : 'Start the chat',
                  style: TextStyle(
                    fontSize: 12,
                    color: hasStarted ? AppColors.success : AppColors.muted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ItemDetailsScreen(listing: widget.listing),
              ),
            ),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              margin: const EdgeInsets.fromLTRB(18, 6, 18, 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: 54,
                      height: 54,
                      child: RemoteOrMemoryImage(
                        url: widget.listing.imageUrl,
                        bytes: widget.listing.localImageBytes,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.listing.title,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Text(
                    widget.listing.price,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 0, 18, 12),
            child: PolicyNotice(
              icon: Icons.lock_outline,
              text:
                  'For safety, keep payments and meetups clear. Do not share passwords or verification codes in chat.',
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemCount: messages.length,
              itemBuilder: (context, index) =>
                  ChatBubble(message: messages[index]),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 38,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        _QuickMessageChip(
                          label: 'Is this available?',
                          onTap: _useQuickMessage,
                        ),
                        _QuickMessageChip(
                          label: 'Can you reduce price?',
                          onTap: _useQuickMessage,
                        ),
                        _QuickMessageChip(
                          label: 'Where can we meet?',
                          onTap: _useQuickMessage,
                        ),
                        _QuickMessageChip(
                          label: 'Send more photos',
                          onTap: _useQuickMessage,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.image_outlined),
                      ),
                      Expanded(
                        child: AppTextField(
                          label: '',
                          hint: 'Type a message...',
                          controller: controller,
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: _sendText,
                        icon: const Icon(Icons.send_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _sendText() {
    AppScope.of(context).sendMessage(widget.listing.id, controller.text);
    controller.clear();
  }

  void _useQuickMessage(String value) {
    controller.text = value;
    controller.selection = TextSelection.collapsed(offset: value.length);
  }

  Future<void> _pickImage() async {
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image == null) return;
    final bytes = await image.readAsBytes();
    if (!mounted) return;
    AppScope.of(context).sendImageMessage(widget.listing.id, bytes);
  }
}

class _QuickMessageChip extends StatelessWidget {
  const _QuickMessageChip({required this.label, required this.onTap});

  final String label;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(label),
        onPressed: () => onTap(label),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
