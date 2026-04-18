<<<<<<< HEAD
# air_guardian_app

Air Guardian App

## AI Chat (Free Demo Mode)

The `/ai-assistant` flow now uses direct DeepSeek REST calls from Flutter so you can demo without Firebase Blaze:
- User and assistant messages are saved in Firestore.
- Context-aware prompt includes city, AQI, pollutants, weather, and short history.
- Basic local safety block is applied before sending prompt.

### API location

- `lib/services/ai_chat_service.dart`
- Method: `AIChatService.generateChatReply(...)`

### Run with DeepSeek API key

```bash
flutter pub get
flutter run --dart-define=DEEPSEEK_API_KEY=your_deepseek_api_key
```

## Important note (course-project tradeoff)

This free mode keeps the API key on the client at runtime (via dart-define). It is okay for a demo submission, but not secure for production.

## Local API config

Use the ignored `env.json` file for local-only API values, and keep `.env.example` as the shareable template:

```bash
Copy-Item .env.example env.json
flutter run --dart-define-from-file=env.json
```

- `DEEPSEEK_API_KEY` for AI chat
- `WAQI_TOKEN` for AQI data
- `env.json` is ignored by Git, so it will not be pushed accidentally

## Firestore paths used

- `users/{uid}/chatSessions/{sessionId}`
- `users/{uid}/chatSessions/{sessionId}/messages/{messageId}`

## Getting Started

```bash
flutter pub get
flutter run
```
=======
# air-guardian-app
>>>>>>> origin/develop
