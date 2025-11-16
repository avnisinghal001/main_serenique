# Serenique - Mental Wellness Flutter Application

[![Flutter](https://img.shields.io/badge/Flutter-3.9.2+-02569B?logo=flutter)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Cloud-FFCA28?logo=firebase)](https://firebase.google.com)
[![Dart](https://img.shields.io/badge/Dart-3.9.2+-0175C2?logo=dart)](https://dart.dev)

## 📋 Table of Contents
- [Overview](#overview)
- [Architecture](#architecture)
- [Technology Stack](#technology-stack)
- [Project Structure](#project-structure)
- [Features](#features)
- [Firebase Integration](#firebase-integration)
- [Backend Services](#backend-services)
- [Installation](#installation)
- [Configuration](#configuration)
- [Development](#development)

---

## 🎯 Overview

**Serenique** is a comprehensive mental wellness Flutter application designed to provide personalized mental health support through AI-driven personas, guided exercises, and real-time chat assistance. The application leverages Firebase for backend services and integrates with a Python/LangChain-based cloud server for AI persona generation.

### Key Capabilities
- **AI-Powered Persona Generation**: Dynamic personality profiling using LangChain and Google Gemini
- **Multi-Platform Support**: iOS, Android, Web, Windows, Linux, macOS
- **Real-Time Chat**: Firebase-backed conversational AI assistant (SereBot)
- **Wellness Tracking**: Activity monitoring with Firebase Firestore persistence
- **Guided Exercises**: Breathing, grounding, mindfulness, and body relaxation techniques

---

## 🏗️ Architecture

### Design Pattern
- **State Management**: StatefulWidget with setState pattern
- **Architecture**: Feature-first modular structure
- **Navigation**: Material PageRoute with custom transitions
- **Animations**: TickerProviderStateMixin for complex animations

### Data Flow
```
User Input → Screen (UI Layer)
    ↓
Service Layer (Business Logic)
    ↓
Firebase/HTTP (Data Layer)
    ↓
Cloud Firestore / Vercel API
```

### Authentication Flow
```
AuthWrapper (Stream) → Firebase Auth State
    ↓
Email Verified? → Quiz Completed?
    ↓              ↓
Welcome Screen → Dashboard
```

---

## 🛠️ Technology Stack

### Frontend Framework
- **Flutter SDK**: 3.9.2+ (Dart 3.9.2+)
- **UI Framework**: Material Design 3
- **State Management**: StatefulWidget + setState
- **Animations**: AnimationController, TweenAnimationBuilder

### Backend Services
- **Firebase Authentication**: Email/password authentication with email verification
- **Cloud Firestore**: NoSQL database for user data, exercises, chat history
- **Firebase Core**: 3.3.0
- **HTTP Client**: RESTful API communication with Vercel backend

### Key Dependencies
```yaml
dependencies:
  firebase_core: ^3.3.0           # Firebase initialization
  firebase_auth: ^5.1.4           # Authentication
  cloud_firestore: ^5.2.1         # Database
  google_fonts: ^6.1.0            # Typography (Inter, Urbanist, Poppins)
  http: ^1.1.0                    # HTTP requests
  flutter_markdown: ^0.7.4        # Markdown rendering
  audioplayers: ^6.1.0            # Audio playback
  flutter_svg: ^2.0.10+1          # SVG rendering
  iconsax: ^0.0.8                 # Icon library
  intl: ^0.19.0                   # Internationalization
```

### Design System
- **Color Palette**: Custom AppColors utility (Serenity Blue, Gentle Green, Mindful Peach, Optimistic Gray)
- **Typography**: Google Fonts (Inter, Urbanist, Poppins)
- **Icons**: Iconsax icon pack
- **Animations**: Custom rotating loader, fade transitions, scale animations

---

## 📁 Project Structure

```
iserenique/
├── lib/
│   ├── main.dart                          # Application entry point
│   ├── firebase_options.dart              # Firebase configuration (FlutterFire CLI generated)
│   │
│   ├── config/                            # Configuration files
│   │   └── (placeholder for future configs)
│   │
│   ├── models/                            # Data models
│   │   ├── exercise_recommendation.dart   # Exercise recommendation model
│   │   └── quiz_question.dart             # Quiz question data model
│   │
│   ├── screens/                           # UI Screens (23 screens)
│   │   ├── auth/
│   │   │   ├── sign_in_screen.dart        # Email/password login with gradient UI
│   │   │   ├── sign_up_screen.dart        # Two-step registration (credentials + profile)
│   │   │   ├── email_verification_screen.dart      # Email verification prompt
│   │   │   ├── email_verification_loading_screen.dart  # Loading state for verification
│   │   │   ├── email_verification_debug_screen.dart    # Debug tool for email verification
│   │   │   ├── forgot_password_screen.dart  # Password reset flow
│   │   │   └── login_screen.dart          # Legacy login screen
│   │   │
│   │   ├── onboarding/
│   │   │   ├── welcome_screen.dart        # Post-login welcome screen
│   │   │   ├── quiz_screen.dart           # 10-question personality assessment
│   │   │   ├── persona_loading_screen.dart  # AI persona generation loader (rotating circles)
│   │   │   └── congratulations_screen.dart  # Setup completion with animated cards
│   │   │
│   │   ├── main_navigation/
│   │   │   ├── main_navigation_screen.dart  # Bottom navigation (Dashboard, Toolkit, Journal, Profile)
│   │   │   ├── dashboard_screen.dart      # Home dashboard with activity tracking
│   │   │   ├── home_screen.dart           # Alternative home view
│   │   │   ├── toolkit_screen.dart        # Wellness tools grid
│   │   │   ├── journal_screen.dart        # Journaling feature
│   │   │   └── profile_screen.dart        # User profile management
│   │   │
│   │   ├── exercises/
│   │   │   ├── breathing_exercises_screen.dart     # 4 breathing techniques (Box, 4-7-8, Diaphragmatic, Pursed-Lip)
│   │   │   ├── grounding_techniques_screen.dart    # 5-4-3-2-1 sensory grounding
│   │   │   ├── mindfulness_meditation_screen.dart  # Guided meditation sessions
│   │   │   └── body_relaxation_screen.dart         # Progressive muscle relaxation
│   │   │
│   │   ├── chat/
│   │   │   ├── serebot_chat_screen.dart   # AI chatbot with persona integration
│   │   │   └── chat_screen.dart           # Legacy chat implementation
│   │   │
│   │   └── debug/
│   │       └── backend_test_screen.dart   # API testing interface
│   │
│   ├── services/                          # Business logic layer
│   │   ├── auth_service.dart              # Firebase Auth wrapper (login, signup, logout, quiz tracking)
│   │   ├── persona_service.dart           # AI persona generation via Vercel API
│   │   ├── activity_service.dart          # Weekly activity aggregation (Firestore queries)
│   │   ├── breathing_service.dart         # Breathing exercise persistence
│   │   ├── grounding_service.dart         # Grounding technique persistence
│   │   ├── mindfulness_service.dart       # Mindfulness session persistence
│   │   ├── body_relaxation_service.dart   # Body relaxation persistence
│   │   └── chat_cache_service.dart        # Local chat message caching
│   │
│   ├── widgets/                           # Reusable UI components
│   │   ├── auth_wrapper.dart              # Authentication state wrapper
│   │   ├── rotating_loader.dart           # Custom 4-circle rotating loader animation
│   │   └── pop_button.dart                # Back navigation button
│   │
│   └── utils/                             # Utilities and constants
│       ├── app_colors.dart                # Color palette (Serenity Blue, Gentle Green, etc.)
│       └── quiz_data.dart                 # Quiz questions and answer options
│
├── assets/                                # Static assets
│   ├── Logo.svg                           # Application logo
│   └── Login.svg                          # Login screen illustration
│
├── android/                               # Android-specific configuration
├── ios/                                   # iOS-specific configuration
├── web/                                   # Web-specific configuration
├── windows/                               # Windows-specific configuration
├── linux/                                 # Linux-specific configuration
├── macos/                                 # macOS-specific configuration
│
├── firebase.json                          # Firebase project configuration
├── pubspec.yaml                           # Dart package dependencies
├── analysis_options.yaml                  # Dart analyzer configuration
│
├── FIREBASE_COLLECTIONS_DOCUMENTATION.md  # Firestore schema documentation
├── GROUNDING_FIREBASE_INTEGRATION.md      # Grounding feature implementation docs
└── README.md                              # This file
```

---

## ✨ Features

### 1. **Authentication System**
- **Email/Password Registration**: Two-step signup flow
  - Step 1: Email and password
  - Step 2: First name, last name, age, gender
- **Email Verification**: Required before accessing app features
- **Password Reset**: Firebase-powered password recovery
- **Session Management**: Persistent login state via Firebase Auth streams
- **Secure Logout**: Clears user session and navigates to login

### 2. **AI Persona Generation**
- **Quiz-Based Profiling**: 10-question personality assessment
- **Backend Integration**: POST request to Vercel API (`/api/generate-persona`)
- **Persona Structure**:
  ```json
  {
    "personality_profile": {
      "communication_style": "direct",
      "primary_stressor": "work pressure",
      "strengths": ["resilience", "creativity"],
      "goals": ["stress management"],
      "preferences": {
        "language_tone": "casual",
        "activity_preferences": ["breathing"]
      }
    }
  }
  ```
- **Loading Experience**: Custom rotating circles animation (3s rotation, 2s pulse)
- **Firestore Persistence**: Stored in `users/{userId}/persona` subcollection

### 3. **Wellness Exercises**

#### Breathing Exercises
- **Techniques**: Box Breathing, 4-7-8 Breathing, Diaphragmatic, Pursed-Lip
- **Features**: Visual timer, mood tracking (before/after), session recording
- **Firebase Collection**: `breathingExercises`
- **Fields**: `userId`, `technique`, `beforeMood`, `afterMood`, `startTime`, `endTime`, `durationSeconds`, `cyclesCompleted`, `completed`, `timestamp`

#### Grounding Techniques
- **Method**: 5-4-3-2-1 sensory awareness exercise
- **Process**: 5 things you see → 4 you hear → 3 you feel → 2 you smell → 1 you taste
- **Firebase Collection**: `groundingTechniques`
- **Fields**: `userId`, `items` (array of sensory inputs), `completed`, `timestamp`, `durationSeconds`

#### Mindfulness Meditation
- **Sessions**: Guided meditation with audio playback
- **Firebase Collection**: `mindfulnessSessions`
- **Fields**: `userId`, `durationMinutes`, `completed`, `timestamp`, `notes`

#### Body Relaxation
- **Technique**: Progressive muscle relaxation (PMR)
- **Firebase Collection**: `bodyRelaxationSessions`
- **Fields**: `userId`, `muscleGroups` (array), `completed`, `timestamp`, `durationSeconds`

### 4. **SereBot Chat Assistant**
- **Architecture**: Firebase Firestore real-time chat
- **Collection Structure**: `users/{userId}/chatMessages/{messageId}`
- **Message Schema**:
  ```json
  {
    "id": "unique-message-id",
    "role": "user" | "assistant",
    "content": "message text",
    "timestamp": "ISO 8601 date string (IST timezone)",
    "sources": ["source1", "source2"]  // For assistant messages
  }
  ```
- **Features**:
  - Infinite scroll with pagination (20 messages per page)
  - Typing indicator animation
  - Message history persistence
  - IST (UTC+5:30) timezone normalization
  - Markdown rendering for AI responses

### 5. **Activity Tracking Dashboard**
- **Weekly Activity Summary**: Last 7 days aggregation
- **Tracked Activities**:
  - Breathing exercises
  - Grounding techniques
  - Mindfulness sessions
  - Body relaxation
- **Data Source**: `ActivityService.getWeeklyActivity(userId)`
- **Query Logic**: Firestore `where('completed', isEqualTo: true)` + date filtering
- **Refresh Mechanism**: Manual refresh button with rotating loader

### 6. **Animations & UI/UX**

#### Rotating Loader
- **Component**: `RotatingLoader` widget
- **Animation**: 4 circles rotating in circular pattern
- **Controllers**: 
  - Rotation: 3-second loop
  - Pulse: 2-second reverse loop
- **Customizable**: Color and size parameters
- **Usage**: Auth loading, dashboard refresh, persona generation

#### Transitions
- **Page Routes**: `PageRouteBuilder` with FadeTransition
- **Card Animations**: TweenAnimationBuilder with slide + fade
- **Button Interactions**: Scale transforms on press

#### Gradient Shaders (Achievement Cards)
- **Technique**: AnimatedBuilder with Transform.translate
- **Effect**: Shimmer sweep (400px translation)
- **Colors**: White gradient with varying opacity (0.0 → 0.4/0.5 → 0.0)
- **Loop**: 2.5-second continuous animation

---

## 🔥 Firebase Integration

### Collections Schema

#### 1. **users** (Root Collection)
```
users/{userId}
  ├── profile: {
  │     email: String,
  │     firstName: String,
  │     lastName: String,
  │     age: Number,
  │     gender: String,
  │     quizCompleted: Boolean,
  │     createdAt: Timestamp
  │   }
  │
  ├── persona: {
  │     personality_profile: Map,
  │     generatedAt: Timestamp
  │   }
  │
  ├── breathingExercises/{sessionId}
  ├── groundingTechniques/{sessionId}
  ├── mindfulnessSessions/{sessionId}
  ├── bodyRelaxationSessions/{sessionId}
  └── chatMessages/{messageId}
```

#### 2. **Global Activity Collections**
- `breathingExercises/{sessionId}` - All users' breathing sessions
- `groundingTechniques/{sessionId}` - All users' grounding sessions
- `mindfulnessSessions/{sessionId}` - All users' mindfulness sessions
- `bodyRelaxationSessions/{sessionId}` - All users' body relaxation sessions

### Timestamp Convention
**IST (Indian Standard Time) - UTC+5:30**
```dart
final istTime = DateTime.now().toUtc().add(Duration(hours: 5, minutes: 30));
```
Applied to: Chat messages, exercise sessions, persona generation

### Security Rules
- Users can only read/write their own data
- Authentication required for all operations
- Email verification required for app access

---

## 🌐 Backend Services

### Vercel API Endpoints

#### 1. **Persona Generation**
```http
POST https://serenique-cloud-server.vercel.app/api/generate-persona
Content-Type: application/json

Request Body:
{
  "userId": "firebase-uid",
  "quizResponses": [
    {"question": "...", "answer": "..."},
    ...
  ]
}

Response:
{
  "personality_profile": {...},
  "recommendations": {...}
}
```

#### 2. **Get Persona**
```http
GET https://serenique-cloud-server.vercel.app/api/get-persona/{userId}
```

### Backend Stack
- **Framework**: Python Flask/FastAPI
- **AI Engine**: LangChain + Google Gemini
- **Hosting**: Vercel Serverless Functions
- **Database**: Firebase Firestore (via Admin SDK)

---

## 🚀 Installation

### Prerequisites
- Flutter SDK 3.9.2+
- Dart SDK 3.9.2+
- Firebase CLI (for Firebase configuration)
- VS Code or Android Studio

### Setup Steps

1. **Clone Repository**
   ```bash
   cd iserenique
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Configuration**
   ```bash
   # Install FlutterFire CLI
   dart pub global activate flutterfire_cli
   
   # Configure Firebase
   flutterfire configure
   ```
   This generates `firebase_options.dart`

4. **Environment Setup**
   - Ensure `firebase.json` is configured
   - Update `FIREBASE_COLLECTIONS_DOCUMENTATION.md` for schema reference

5. **Run Application**
   ```bash
   # Desktop
   flutter run -d windows
   flutter run -d macos
   flutter run -d linux
   
   # Mobile
   flutter run -d android
   flutter run -d ios
   
   # Web
   flutter run -d chrome
   flutter run -d edge
   ```

---

## ⚙️ Configuration

### Firebase Options
Edit `lib/firebase_options.dart` (auto-generated by FlutterFire CLI):
```dart
static const FirebaseOptions currentPlatform = FirebaseOptions(
  apiKey: 'YOUR_API_KEY',
  appId: 'YOUR_APP_ID',
  messagingSenderId: 'YOUR_SENDER_ID',
  projectId: 'YOUR_PROJECT_ID',
  // ... platform-specific options
);
```

### Backend URL
Update in respective services:
```dart
// lib/services/persona_service.dart
static const String _baseUrl = 'https://serenique-cloud-server.vercel.app';
```

### App Colors
Customize in `lib/utils/app_colors.dart`:
```dart
class AppColors {
  static const Color serenityBlue60 = Color(0xFF5B8DEE);
  static const Color gentleGreen60 = Color(0xFF6BCF7F);
  // ... more colors
}
```

### Splash Screen
Configured in `pubspec.yaml`:
```yaml
flutter_native_splash:
  color: "#1036D6"
  image: assets/Logo_Icon.png
```

---

## 🧪 Development

### Running Tests
```bash
flutter test
```

### Code Generation
```bash
# For future JSON serialization
flutter pub run build_runner build
```

### Debugging
- **Firebase Debug**: Use `email_verification_debug_screen.dart`
- **Backend Test**: Navigate to `backend_test_screen.dart`
- **Console Logs**: Search for emoji markers (🔄, ✅, ❌, ⚠️)

### Code Style
- **Linting**: Configured in `analysis_options.yaml`
- **Formatting**: `flutter format .`
- **Naming Conventions**: 
  - Screens: `*_screen.dart`
  - Services: `*_service.dart`
  - Widgets: `lowercase_with_underscores.dart`

### Hot Reload vs Hot Restart
- **Hot Reload**: `r` (for UI changes)
- **Hot Restart**: `R` (for state changes, new dependencies)
- **Full Rebuild**: Stop and rerun (for native changes)

---

## 📊 Performance Considerations

### Firestore Optimization
- **Indexed Queries**: Ensure indexes for `timestamp` + `completed` fields
- **Pagination**: Chat messages loaded in batches of 20
- **Caching**: `chat_cache_service.dart` for local message storage

### Asset Optimization
- **SVG**: Used for scalable vector graphics (logo, illustrations)
- **Image Compression**: Recommended for future bitmap assets

### Build Optimization
```bash
# Release builds
flutter build apk --release
flutter build appbundle --release
flutter build ios --release
flutter build web --release
```

---

## 🔐 Security

### Firebase Security Rules Example
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      
      match /chatMessages/{messageId} {
        allow read, write: if request.auth.uid == userId;
      }
    }
  }
}
```

### API Key Management
- Never commit `firebase_options.dart` with production keys
- Use environment variables for sensitive data
- Implement API rate limiting on backend

---

## 📝 Documentation Files

- **FIREBASE_COLLECTIONS_DOCUMENTATION.md**: Detailed Firestore schema
- **GROUNDING_FIREBASE_INTEGRATION.md**: Grounding technique implementation guide
- **README.md**: This file

---

## 🤝 Contributing

### Branch Strategy
- `main`: Production-ready code
- `dev`: Development branch
- `feature/*`: Feature branches

### Commit Message Format
```
feat: Add rotating loader widget
fix: Resolve timezone issue in chat timestamps
docs: Update Firebase collections documentation
refactor: Simplify breathing exercise service
```

---

## 📞 Support & Contact

For technical issues or feature requests, please refer to the project repository issues section.

---

## 📄 License

[Specify License Here]

---

## 🎨 Design Credits

- **Color Palette**: Custom Serenique palette
- **Icons**: Iconsax by Vuesax
- **Fonts**: Google Fonts (Inter, Urbanist, Poppins)
- **Illustrations**: Custom SVG assets

---

**Built with ❤️ using Flutter & Firebase**
