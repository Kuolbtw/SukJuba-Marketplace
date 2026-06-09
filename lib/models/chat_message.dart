import 'dart:typed_data';

class ChatMessage {
  const ChatMessage({
    required this.body,
    required this.mine,
    this.id,
    this.imageBytes,
    this.imageUrl,
    this.createdAt,
  });

  final String? id;
  final String body;
  final bool mine;
  final Uint8List? imageBytes;
  final String? imageUrl;
  final DateTime? createdAt;

  bool get hasImage => imageBytes != null || (imageUrl?.isNotEmpty ?? false);
}
