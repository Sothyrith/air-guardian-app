import 'package:cloud_firestore/cloud_firestore.dart';

class ChatSession {
  const ChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.lastMessagePreview,
    required this.messageCount,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String lastMessagePreview;
  final int messageCount;

  factory ChatSession.fromFirestore(String id, Map<String, dynamic> map) {
    DateTime readDate(dynamic value) {
      if (value is Timestamp) {
        return value.toDate();
      }
      return DateTime.now();
    }

    return ChatSession(
      id: id,
      title: map['title']?.toString() ?? 'New Chat',
      createdAt: readDate(map['createdAt']),
      updatedAt: readDate(map['updatedAt']),
      lastMessagePreview: map['lastMessagePreview']?.toString() ?? '',
      messageCount: (map['messageCount'] as num?)?.toInt() ?? 0,
    );
  }
}

