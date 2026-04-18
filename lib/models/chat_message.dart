import 'package:cloud_firestore/cloud_firestore.dart';

import 'location_context.dart';

enum ChatRole { user, assistant, system }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
    this.location,
    this.model,
    this.status,
  });

  final String id;
  final ChatRole role;
  final String content;
  final DateTime createdAt;
  final LocationContext? location;
  final String? model;
  final String? status;

  bool get isUser => role == ChatRole.user;

  factory ChatMessage.fromFirestore(String id, Map<String, dynamic> map) {
    final timestamp = map['createdAt'];

    return ChatMessage(
      id: id,
      role: _chatRoleFromString(map['role']?.toString() ?? 'assistant'),
      content: map['content']?.toString() ?? '',
      createdAt: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
      location: map['locationContext'] is Map<String, dynamic>
          ? LocationContext.fromMap(map['locationContext'] as Map<String, dynamic>)
          : null,
      model: map['model']?.toString(),
      status: map['status']?.toString(),
    );
  }

  static ChatRole _chatRoleFromString(String value) {
    switch (value) {
      case 'user':
        return ChatRole.user;
      case 'system':
        return ChatRole.system;
      default:
        return ChatRole.assistant;
    }
  }
}

