# 🌿 Air Guardian

An AI-powered air quality monitoring and health guidance app built with Flutter and Firebase.

---

## 📱 Features

- **Real-time AQI Monitoring** — Live air quality index for your city
- **AI Assistant** — Chat with DeepSeek AI for personalized air quality and health advice
- **Weather Integration** — Current weather conditions alongside AQI data
- **Health Guidelines** — Precautions and recommendations based on pollution levels
- **Forecasting** — Air quality forecasts to plan your day
- **Location Aware** — GPS-based context for more relevant AI responses
- **Chat History** — All conversations saved to Firebase Firestore

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter |
| Backend / Auth | Firebase (Auth + Firestore) |
| AI Assistant | DeepSeek API |
| Location | Geolocator |
| State | Provider |

---

## ⚙️ First-Time Setup

### 1. Clone the repo
```bash
git clone https://github.com/Sothyrith/air-guardian-app
cd air-guardian
```

### 2. Install Git LFS (for video assets)
```bash
git lfs install
git lfs pull
```

### 3. Add Firebase config files

These files are not committed for security. Get them from the Firebase Console under **Project Settings → Your Apps**.

**Android** — place here:
```
android/app/google-services.json
```

**iOS** — place here:
```
ios/Runner/GoogleService-Info.plist
```

### 4. Create your `.env` file

Create a `.env` file in the **project root** (same level as `pubspec.yaml`):
```
DEEPSEEK_API_KEY=sk-your-deepseek-key-here
```

> See `.env.example` for the full list of required keys.

### 5. Install dependencies
```bash
flutter pub get
```

### 6. Run the app
```bash
flutter run
```

---

## 🔑 Environment Variables

| Key | Description | Where to get it |
|---|---|---|
| `DEEPSEEK_API_KEY` | DeepSeek AI API key | [platform.deepseek.com](https://platform.deepseek.com) |

> ⚠️ Never commit your `.env` file. It is gitignored for security.

---

## 📁 Project Structure

```
lib/
├── constants/       # Lat and Lon of cities and provinces
├── models/          # Data models (ChatMessage, AQI, etc.)
├── providers/       # State providers (CityProvider, etc.)
├── repositories/    # Data layer (ChatRepository, etc.)
├── screens/         # UI screens
├── services/        # Business logic (AIChatService, AuthService, etc.)
└── widgets/         # Reusable UI components
```

---

## 🔥 Firebase Setup

This app requires the following Firebase services enabled in your project:

- **Authentication** — Email/password login
- **Firestore** — Chat sessions and message history
- **Firebase Storage** *(optional)* — For media assets

---

## 🚀 Building for Release

**Android:**
```bash
flutter build apk --release
```

**iOS:**
```bash
flutter build ios --release
```

---

## ⚠️ Gitignored Files

These files are **not** in the repo and must be added manually:

```
.env
android/app/google-services.json
ios/Runner/GoogleService-Info.plist
```

---

## 📄 License

This project is for educational and personal use.
