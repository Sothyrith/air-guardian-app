import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_context_snapshot.dart';
import '../models/chat_message.dart';
import '../models/location_context.dart';
import '../services/ai_chat_service.dart';

class ChatRepository {
  ChatRepository({
    FirebaseFirestore? firestore,
    AIChatService? aiChatService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _aiChatService = aiChatService ?? AIChatService();

  final FirebaseFirestore _firestore;
  final AIChatService _aiChatService;

  CollectionReference<Map<String, dynamic>> _sessionsRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('chatSessions');
  }

  CollectionReference<Map<String, dynamic>> _messagesRef(
      String uid,
      String sessionId,
      ) {
    return _sessionsRef(uid).doc(sessionId).collection('messages');
  }

  Future<String> getOrCreateLatestSession({
    required String uid,
    LocationContext? location,
  }) async {
    final existing = await _sessionsRef(uid)
        .orderBy('updatedAt', descending: true)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      return existing.docs.first.id;
    }

    final sessionDoc = _sessionsRef(uid).doc();
    await sessionDoc.set({
      'title': 'Air Guidance Chat',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'lastMessagePreview': '',
      'lastMessageAt': FieldValue.serverTimestamp(),
      'messageCount': 0,
      if (location != null) 'lastKnownLocation': location.toMap(),
    });

    return sessionDoc.id;
  }

  Stream<List<ChatMessage>> watchMessages({
    required String uid,
    required String sessionId,
  }) {
    return _messagesRef(uid, sessionId)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ChatMessage.fromFirestore(doc.id, doc.data()))
          .toList();
    });
  }

  Future<void> sendMessage({
    required String uid,
    required String sessionId,
    required String userMessage,
    required ChatContextSnapshot context,
  }) async {
    final cleanMessage = userMessage.trim();
    if (cleanMessage.isEmpty) {
      throw Exception('Message cannot be empty.');
    }

    final messageRef = _messagesRef(uid, sessionId);
    final sessionRef = _sessionsRef(uid).doc(sessionId);
    final recentHistory = await _readRecentHistory(uid: uid, sessionId: sessionId);

    final userMessageDoc = messageRef.doc();
    await userMessageDoc.set({
      'role': 'user',
      'content': cleanMessage,
      'context': context.toMap(),
      'locationContext': context.location?.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'sent',
    });

    final aiReply = await _aiChatService.generateChatReply(
      message: cleanMessage,
      context: context,
      history: [
        ...recentHistory,
        {'role': 'user', 'content': cleanMessage},
      ],
    );

    await messageRef.doc().set({
      'role': 'assistant',
      'content': aiReply.reply,
      'createdAt': FieldValue.serverTimestamp(),
      'model': aiReply.model,
      'status': aiReply.status,
    });

    await sessionRef.set({
      'updatedAt': FieldValue.serverTimestamp(),
      'lastMessageAt': FieldValue.serverTimestamp(),
      'lastMessagePreview': aiReply.reply,
      'messageCount': FieldValue.increment(2),
      if (context.location != null) 'lastKnownLocation': context.location!.toMap(),
    }, SetOptions(merge: true));
  }

  Future<List<Map<String, String>>> _readRecentHistory({
    required String uid,
    required String sessionId,
  }) async {
    final snapshot = await _messagesRef(uid, sessionId)
        .orderBy('createdAt', descending: true)
        .limit(8)
        .get();

    final items = snapshot.docs
        .map((doc) => doc.data())
        .where((data) => data['content'] is String && data['role'] is String)
        .map(
          (data) => <String, String>{
        'role': data['role'].toString(),
        'content': data['content'].toString(),
      },
    )
        .toList()
        .reversed
        .toList();

    return items;
  }
}