import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/chat_context_snapshot.dart';

class AIChatReply {
  const AIChatReply({
    required this.reply,
    required this.model,
    required this.status,
  });

  final String reply;
  final String model;
  final String status;
}

class AIChatService {
  AIChatService({http.Client? client}) : _client = client ?? http.Client();

  static const String _model = 'deepseek-chat';
  static const String _apiBaseUrl = 'https://api.deepseek.com/v1';
  static const List<String> _blockedTerms = <String>[
    'suicide',
    'self-harm',
    'kill myself',
    'bomb',
    'weapon',
  ];

  final http.Client _client;

  Future<AIChatReply> generateChatReply({
    required String message,
    required ChatContextSnapshot context,
    required List<Map<String, String>> history,
  }) async {
    final cleanMessage = message.trim();
    if (cleanMessage.isEmpty) {
      return const AIChatReply(
        reply: 'Please type a question about air quality or health guidance.',
        model: 'local-fallback',
        status: 'fallback',
      );
    }

    final lower = cleanMessage.toLowerCase();
    final isBlocked = _blockedTerms.any(lower.contains);
    if (isBlocked) {
      return const AIChatReply(
        reply:
            'I cannot help with that request. If this is urgent or about personal safety, please contact emergency services or a trusted professional immediately.',
        model: 'local-safety-filter',
        status: 'blocked',
      );
    }

    const apiKey = String.fromEnvironment('DEEPSEEK_API_KEY', defaultValue: '');
    if (apiKey.isEmpty) {
      return AIChatReply(
        reply: _buildFallbackReply(
          message: cleanMessage,
          context: context,
          reason: 'Missing DEEPSEEK_API_KEY. Run with --dart-define=DEEPSEEK_API_KEY=your_key.',
        ),
        model: 'local-fallback',
        status: 'fallback',
      );
    }

    final uri = Uri.parse('$_apiBaseUrl/chat/completions');
    final messages = _buildMessages(
      message: cleanMessage,
      context: context,
      history: history,
    );

    for (var attempt = 1; attempt <= 2; attempt++) {
      try {
        final response = await _client
            .post(
              uri,
              headers: <String, String>{
                'Authorization': 'Bearer $apiKey',
                'Content-Type': 'application/json',
              },
              body: jsonEncode(<String, dynamic>{
                'model': _model,
                'messages': messages,
                'temperature': 0.4,
                'max_tokens': 380,
              }),
            )
            .timeout(Duration(seconds: attempt == 1 ? 25 : 45));

        if (response.statusCode != 200) {
          final reason = _extractApiErrorReason(
            statusCode: response.statusCode,
            responseBody: response.body,
          );
          return AIChatReply(
            reply: _buildFallbackReply(
              message: cleanMessage,
              context: context,
              reason: reason,
            ),
            model: 'local-fallback',
            status: 'fallback',
          );
        }

        final Map<String, dynamic> data = jsonDecode(response.body);
        final String reply = _extractReply(data).trim();
        if (reply.isEmpty) {
          return AIChatReply(
            reply: _buildFallbackReply(
              message: cleanMessage,
              context: context,
              reason: 'DeepSeek returned an empty response payload.',
            ),
            model: 'local-fallback',
            status: 'fallback',
          );
        }

        return AIChatReply(
          reply: reply,
          model: _model,
          status: 'ok',
        );
      } on TimeoutException {
        if (attempt < 2) {
          await Future<void>.delayed(const Duration(milliseconds: 700));
          continue;
        }
        return AIChatReply(
          reply: _buildFallbackReply(
            message: cleanMessage,
            context: context,
            reason: 'DeepSeek request timed out twice. Check emulator/device internet and retry.',
          ),
          model: 'local-fallback',
          status: 'fallback',
        );
      } catch (error) {
        return AIChatReply(
          reply: _buildFallbackReply(
            message: cleanMessage,
            context: context,
            reason: 'DeepSeek request failed: ${error.runtimeType}.',
          ),
          model: 'local-fallback',
          status: 'fallback',
        );
      }
    }

    return AIChatReply(
      reply: _buildFallbackReply(
        message: cleanMessage,
        context: context,
        reason: 'DeepSeek request did not complete. Please retry.',
      ),
      model: 'local-fallback',
      status: 'fallback',
    );
  }

  String _buildFallbackReply({
    required String message,
    required ChatContextSnapshot context,
    String? reason,
  }) {
    final buffer = StringBuffer();
    buffer.writeln(
      'I\'m using a local demo reply right now because the DeepSeek API is unavailable.',
    );
    if (reason != null && reason.trim().isNotEmpty) {
      buffer.writeln('Reason: $reason');
    }
    buffer.writeln('Question: $message');
    buffer.writeln('City: ${context.city}');

    if (context.aqi != null && context.aqiLabel != null) {
      buffer.writeln('AQI: ${context.aqi} (${context.aqiLabel})');
      buffer.writeln(_aqiAdvice(context.aqi!));
    } else {
      buffer.writeln('AQI is currently unavailable.');
    }

    if (context.weatherCondition != null && context.temperatureC != null) {
      buffer.writeln(
        'Weather: ${context.weatherCondition}, ${context.temperatureC!.toStringAsFixed(1)} C.',
      );
    }

    buffer.writeln(
      'Health note: This is informational guidance, not medical advice.',
    );

    return buffer.toString().trim();
  }

  List<Map<String, String>> _buildMessages({
    required String message,
    required ChatContextSnapshot context,
    required List<Map<String, String>> history,
  }) {
    final pollutantSummary = context.pollutants == null
        ? 'N/A'
        : context.pollutants!.entries
            .map((entry) => '${entry.key}=${entry.value.toStringAsFixed(1)}')
            .join(', ');

    final systemPrompt = '''
You are Air Guardian assistant. Give concise, practical advice about air quality and health precautions.
Do not provide medical diagnosis. If severe symptoms are mentioned, advise seeking medical help.

Current context:
- City: ${context.city}
- AQI: ${context.aqi ?? 'unknown'} (${context.aqiLabel ?? 'unknown'})
- Pollutants: $pollutantSummary
- Weather: ${context.weatherCondition ?? 'unknown'}, ${context.temperatureC?.toStringAsFixed(1) ?? 'unknown'} C
''';

    final messages = <Map<String, String>>[
      {'role': 'system', 'content': systemPrompt.trim()},
    ];

    for (final item in history.take(8)) {
      final role = (item['role'] ?? '').toLowerCase();
      final content = item['content'] ?? '';
      if (content.trim().isEmpty) {
        continue;
      }
      if (role == 'user' || role == 'assistant' || role == 'system') {
        messages.add({'role': role, 'content': content});
      }
    }

    messages.add({'role': 'user', 'content': message});
    return messages;
  }

  String _extractReply(Map<String, dynamic> data) {
    final List<dynamic>? choices = data['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      return '';
    }

    final Map<String, dynamic>? first = choices.first as Map<String, dynamic>?;
    final Map<String, dynamic>? message =
        first?['message'] as Map<String, dynamic>?;
    final dynamic content = message?['content'];
    if (content == null) {
      return '';
    }

    if (content is String) {
      return content.trim();
    }
    if (content is List) {
      final texts = content
          .whereType<Map<String, dynamic>>()
          .map((part) => part['text'])
          .whereType<String>()
          .toList();
      return texts.join(' ').trim();
    }

    return '';
  }

  String _extractApiErrorReason({
    required int statusCode,
    required String responseBody,
  }) {
    String defaultReason;
    if (statusCode == 401 || statusCode == 403) {
      defaultReason = 'Authentication failed (check DEEPSEEK_API_KEY).';
    } else if (statusCode == 429) {
      defaultReason = 'Rate limit exceeded. Wait a moment and retry.';
    } else {
      defaultReason = 'HTTP $statusCode returned by DeepSeek.';
    }

    try {
      final decoded = jsonDecode(responseBody);
      if (decoded is Map<String, dynamic>) {
        final error = decoded['error'];
        if (error is Map<String, dynamic>) {
          final message = error['message']?.toString();
          if (message != null && message.trim().isNotEmpty) {
            return message;
          }
        }
      }
    } catch (_) {
      // Ignore parse errors and keep default reason.
    }

    return defaultReason;
  }

  String _aqiAdvice(int aqi) {
    if (aqi <= 50) return 'Air is generally safe for outdoor activities.';
    if (aqi <= 100) return 'Moderate conditions. Sensitive groups should monitor symptoms.';
    if (aqi <= 150) return 'Sensitive groups should reduce prolonged outdoor exposure.';
    if (aqi <= 200) return 'Air is unhealthy. Limit outdoor activity and wear a mask.';
    return 'Air is very unhealthy. Stay indoors and seek care for severe symptoms.';
  }
}
