import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../providers/city_provider.dart';
import '../repositories/chat_repository.dart';
import '../services/auth_service.dart';
import '../services/chat_context_service.dart';
import '../services/location_context_service.dart';
import '../widgets/bottom_nav_bar.dart';

class AIAssistantScreen extends StatefulWidget {
  const AIAssistantScreen({super.key});

  @override
  State<AIAssistantScreen> createState() => _AIAssistantScreenState();
}

class _AIAssistantScreenState extends State<AIAssistantScreen> {
  final _chatRepo = ChatRepository();
  final _contextService = ChatContextService();
  final _locationService = LocationContextService();
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  String? _sessionId;
  bool _isInitializing = true;
  bool _isSending = false;
  String? _initError;

  @override
  void initState() {
    super.initState();
    _initSession();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ─── Session init ──────────────────────────────────────────────────────────
  Future<void> _initSession() async {
    final uid = AuthService().uid;
    if (uid == null) return;

    try {
      // Geolocator: try to get GPS for session metadata (non-blocking)
      final location = await _locationService.tryGetCurrentLocation();

      final sessionId = await _chatRepo.getOrCreateLatestSession(
        uid: uid,
        location: location,
      );

      if (mounted) {
        setState(() {
          _sessionId = sessionId;
          _isInitializing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _initError = 'Could not start session. Please retry.';
          _isInitializing = false;
        });
      }
    }
  }

  // ─── Send message ──────────────────────────────────────────────────────────
  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty || _isSending || _sessionId == null) return;

    final uid = AuthService().uid;
    if (uid == null) return;

    _textController.clear();
    setState(() => _isSending = true);

    try {
      // Geolocator: attach GPS snapshot to this message (best-effort)
      final location = await _locationService.tryGetCurrentLocation();

      final context = await _contextService.buildSnapshot(
        city: CityProvider.instance.city,
        location: location,
      );

      await _chatRepo.sendMessage(
        uid: uid,
        sessionId: _sessionId!,
        userMessage: text,
        context: context,
      );

      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send: $e'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: const Color(0xFF4C1D95),
        title: const Row(
          children: [
            Icon(Icons.logout, color: Colors.white70, size: 20),
            SizedBox(width: 8),
            Text(
              'Log out?',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        content: const Text(
          'You will lose access to the AI Assistant and your chat history until you log back in.',
          style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w500),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(
              backgroundColor: Colors.white24,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Log out',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await AuthService().logout();
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ─── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // Guard — redirect if somehow reached without login
    if (!AuthService().isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return const SizedBox.shrink();
    }

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          backgroundColor: const Color(0xFF7C3AED),
          elevation: 4,
          shadowColor: Colors.black87,
          automaticallyImplyLeading: false,
          centerTitle: true,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.4),
                  Colors.transparent,
                ],
              ),
            ),
          ),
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
          title: const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text(
                  'AI Assistant',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => _confirmLogout(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: const Icon(
                    Icons.logout,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      // ── Bottom nav (unchanged) ────────────────────────────────────────────
      bottomNavigationBar: BottomNavBar(
        selectedIndex: 0,
        onTap: (index) {
          switch (index) {
            case 0: Navigator.pushReplacementNamed(context, '/home'); break;
            case 1: Navigator.pushReplacementNamed(context, '/aqi'); break;
            case 2: Navigator.pushReplacementNamed(context, '/forecast'); break;
            case 3: Navigator.pushReplacementNamed(context, '/awareness'); break;
            case 4: Navigator.pushReplacementNamed(context, '/health'); break;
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
              Expanded(child: _buildMessageArea()),
              _buildInputBar(),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Message area ──────────────────────────────────────────────────────────
  Widget _buildMessageArea() {
    if (_isInitializing) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_initError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_initError!,
                style: const TextStyle(color: Colors.white70, fontSize: 15)),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                setState(() => _isInitializing = true);
                _initSession();
              },
              child: const Text('Retry', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    final uid = AuthService().uid!;

    return StreamBuilder<List<ChatMessage>>(
      stream: _chatRepo.watchMessages(uid: uid, sessionId: _sessionId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.white),
          );
        }

        final messages = snapshot.data ?? [];

        if (messages.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Ask me anything about air quality, health precautions, or weather conditions.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 15, height: 1.5),
              ),
            ),
          );
        }

        // Scroll to bottom when new messages arrive
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: messages.length,
          itemBuilder: (_, i) => _buildBubble(messages[i]),
        );
      },
    );
  }

  // ─── Chat bubble ───────────────────────────────────────────────────────────
  Widget _buildBubble(ChatMessage message) {
    final isUser = message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        decoration: BoxDecoration(
          color: isUser
              ? Colors.white.withOpacity(0.22)
              : Colors.white.withOpacity(0.10),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // AI label
            if (!isUser)
              const Padding(
                padding: EdgeInsets.only(bottom: 5),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.auto_awesome, size: 11, color: Colors.white54),
                    SizedBox(width: 4),
                    Text(
                      'Air Guardian',
                      style: TextStyle(fontSize: 13, color: Colors.white54),
                    ),
                  ],
                ),
              ),
            Text(
              message.content,
              style: const TextStyle(
                  color: Colors.white, fontSize: 15, height: 1.45),
            ),
            // Subtle fallback / blocked indicators
            if (message.status == 'fallback' || message.status == 'blocked')
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  message.status == 'blocked'
                      ? '⚠️ request blocked'
                      : '⚡ offline reply',
                  style: const TextStyle(fontSize: 13, color: Colors.white38),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ─── Input bar ─────────────────────────────────────────────────────────────
  Widget _buildInputBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: const InputDecoration(
                  hintText: 'Ask about air quality...',
                  hintStyle: TextStyle(color: Colors.white54),
                  border: InputBorder.none,
                  isDense: true,
                ),
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _sendMessage(),
                maxLines: null,
                enabled: !_isInitializing,
              ),
            ),
            const SizedBox(width: 8),
            _isSending
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white70,
                strokeWidth: 2,
              ),
            )
                : GestureDetector(
              onTap: _sendMessage,
              child: const Icon(Icons.send, color: Colors.white70, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}