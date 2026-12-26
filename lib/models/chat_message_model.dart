import 'dart:typed_data';

class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.text,
    required this.createdAt,
    required this.isUser,
    this.imageLabel,
    this.imageBytes,
  });

  final String id;
  final String text;
  final DateTime createdAt;
  final bool isUser;
  final String? imageLabel;
  final Uint8List? imageBytes;

  bool get hasImage => imageLabel != null && imageLabel!.isNotEmpty;
}
