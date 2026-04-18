import 'package:flutter/material.dart';

import '../models/chat_context_snapshot.dart';
import '../models/chat_message.dart';
import '../models/location_context.dart';
import '../services/auth_service.dart';
import '../services/chat_context_service.dart';
import '../services/chat_repository.dart';
import '../services/location_context_service.dart';
import '../widgets/bottom_nav_bar.dart';

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  static const String _defaultCity = 'Phnom Penh';

  final AuthService _auth = AuthService();
  final ChatRepository _chatRepository = ChatRepository();
  final LocationContextService _locationService = LocationContextService();
  final ChatContextService _chatContextService = ChatContextService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _sessionId;
  LocationContext? _location;
  ChatContextSnapshot? _latestContext;
  bool _isBootstrapping = true;
  bool _isSending = false;
  String? _errorText;
  int _lastAutoScrolledCount = 0;
  bool _isAutoScrolling = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    if (!_auth.isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      });
      return;
    }

    try {
      final uid = _auth.currentUser!.uid;
      _sessionId = await _chatRepository.getOrCreateLatestSession(uid: uid);
      _latestContext = ChatContextSnapshot(city: _defaultCity);
      if (mounted) {
        setState(() {
          _isBootstrapping = false;
        });
      }
      _refreshContextInBackground();
    } catch (error) {
      _errorText = 'Failed to open chat. Please try again.';
      if (mounted) {
        setState(() {
          _isBootstrapping = false;
        });
      }
    }
  }

  Future<void> _refreshContextInBackground() async {
    try {
      final freshLocation = await _locationService.tryGetCurrentLocation();
      if (!mounted) return;
      _location = freshLocation ?? _location;

      final freshContext = await _chatContextService.buildSnapshot(
        city: _defaultCity,
        location: _location,
      );

      if (!mounted) return;
      setState(() {
        _latestContext = freshContext;
      });
    } catch (_) {
      // Keep the fallback context; the page is already usable.
    }
  }

  Future<void> _sendMessage() async {
    final raw = _messageController.text.trim();
    if (raw.isEmpty || _isSending || _sessionId == null) {
      return;
    }

    setState(() {
      _isSending = true;
      _errorText = null;
    });

    _messageController.clear();

    try {
      final uid = _auth.currentUser!.uid;
      final freshLocation = await _locationService.tryGetCurrentLocation();
      _location = freshLocation ?? _location;

      _latestContext = await _chatContextService.buildSnapshot(
        city: _defaultCity,
        location: _location,
      );

      await _chatRepository.sendMessage(
        uid: uid,
        sessionId: _sessionId!,
        userMessage: raw,
        context: _latestContext!,
      );

      _scrollToBottom();
    } catch (error) {
      setState(() {
        _errorText = 'Unable to send message right now. Please retry.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients || _isAutoScrolling) {
        return;
      }
      _isAutoScrolling = true;
      _scrollController
          .animateTo(
            _scrollController.position.maxScrollExtent + 64,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          )
          .whenComplete(() {
            _isAutoScrolling = false;
          });
    });
  }

  void _maybeAutoScroll(int messageCount) {
    if (messageCount <= 0 || messageCount == _lastAutoScrolledCount) {
      return;
    }
    _lastAutoScrolledCount = messageCount;
    _scrollToBottom();
  }

  void _logout() {
    _auth.logout();
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    if (!_auth.isLoggedIn) {
      return const SizedBox.shrink();
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pushReplacementNamed(context, '/home'),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(50),
            ),
            child: const Icon(Icons.arrow_back, color: Colors.white),
          ),
        ),
        title: const Text(
          'AI Assistant',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: _logout,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Icon(Icons.logout, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: 0,
        onTap: (index) {
          switch (index) {
            case 0:
              Navigator.pushReplacementNamed(context, '/home');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/aqi');
              break;
            case 2:
              Navigator.pushReplacementNamed(context, '/forecast');
              break;
            case 3:
              Navigator.pushReplacementNamed(context, '/awareness');
              break;
            case 4:
              Navigator.pushReplacementNamed(context, '/health');
              break;
          }
        },
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 8),
              Text(
                'Logged in as ${_auth.email ?? 'Unknown user'}',
                style: const TextStyle(fontSize: 13, color: Colors.white70),
              ),
              const SizedBox(height: 12),
              _buildContextPill(),
              const SizedBox(height: 10),
              if (_errorText != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: _ErrorBanner(message: _errorText!),
                ),
              const SizedBox(height: 10),
              Expanded(child: _buildMessagePanel()),
              const SizedBox(height: 8),
              _buildInputBar(),
              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContextPill() {
    final aqiText = _latestContext?.aqi == null
        ? 'AQI unavailable'
        : 'AQI ${_latestContext!.aqi} (${_latestContext!.aqiLabel})';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          const Icon(Icons.place_outlined, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$_defaultCity • $aqiText',
              style: const TextStyle(color: Colors.white, fontSize: 12.5),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagePanel() {
    if (_isBootstrapping) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_sessionId == null) {
      return const Center(
        child: Text(
          'No chat session is available.',
          style: TextStyle(color: Colors.white70),
        ),
      );
    }

    final uid = _auth.currentUser!.uid;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: StreamBuilder<List<ChatMessage>>(
        stream: _chatRepository.watchMessages(uid: uid, sessionId: _sessionId!),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          final messages = snapshot.data ?? const <ChatMessage>[];
          _maybeAutoScroll(messages.length);

          if (messages.isEmpty) {
            return const _EmptyChatState();
          }

          return ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 22),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final message = messages[index];
              return _MessageBubble(message: message);
            },
          );
        },
      ),
    );
  }

  Widget _buildInputBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                style: const TextStyle(color: Colors.white),
                onSubmitted: (_) => _sendMessage(),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Ask about AQI, forecast, or health safety...',
                  hintStyle: TextStyle(color: Colors.white60, fontSize: 14),
                ),
              ),
            ),
            IconButton(
              onPressed: _isSending ? null : _sendMessage,
              icon: _isSending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.send, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final alignment = isUser ? Alignment.centerRight : Alignment.centerLeft;

    return Align(
      alignment: alignment,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 300),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFF9333EA) : Colors.white.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment:
              isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              message.content,
              style: TextStyle(
                color: isUser ? Colors.white : const Color(0xFF1F2937),
                fontSize: 14,
                height: 1.42,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(message.createdAt),
              style: TextStyle(
                color: isUser
                    ? Colors.white.withValues(alpha: 0.7)
                    : const Color(0xFF6B7280),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatTime(DateTime value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class _EmptyChatState extends StatelessWidget {
  const _EmptyChatState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.forum_outlined, color: Colors.white70, size: 54),
            SizedBox(height: 10),
            Text(
              'Ask anything about air quality and health guidance.',
              style: TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Example: Is it safe to exercise outdoors today?',
              style: TextStyle(color: Colors.white54, fontSize: 12.5),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF7F1D1D).withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
