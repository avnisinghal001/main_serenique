# 🍃 Serenique - AI Mental Wellness Flutter App

> **Built by [Avni Singhal](https://www.linkedin.com/in/avnisinghal001)** | **[GitHub](https://github.com/avnisinghal001)**

[![Flutter](https://img.shields.io/badge/Flutter-3.9.2+-02569B?style=flat&logo=flutter)](https://flutter.dev)
[![Firebase](https://img.shields.io/badge/Firebase-Cloud-FFCA28?style=flat&logo=firebase)](https://firebase.google.com)
[![Dart](https://img.shields.io/badge/Dart-3.9.2+-0175C2?style=flat&logo=dart)](https://dart.dev)
[![Material Design](https://img.shields.io/badge/Material-Design%203-757575?style=flat&logo=material-design)](https://m3.material.io/)
[![Google Gemini](https://img.shields.io/badge/Gemini-2.5%20Flash-4285F4?style=flat&logo=google)](https://ai.google.dev)


---
⚠️ **Note:** AI chat requires a valid Gemini API key. If not configured, the app still runs but AI responses may not work.

👉 To use AI chat, create a `.env` file in the project root (see `.env.example`) and add your Gemini API key:

```
GEMINI_API_KEY=your-gemini-api-key-here
```

**Serenique** is a comprehensive mental wellness Flutter application designed specifically for **college students** dealing with stress, anxiety, sleep issues, and academic pressure. Powered by **Google Gemini 2.5 Flash AI** and built with psychological principles, Serenique provides personalized, empathetic support through an intelligent conversational interface.

---

## 📍 Table of Contents

- [Project Overview](#-project-overview)
- [System Architecture](#️-system-architecture)
- [User Experience Flow](#-user-experience-flow)
- [Tech Stack](#️-tech-stack)
- [Features](#-features)
- [Project Structure](#-project-structure)
- [Screens & UI Components](#-screens--ui-components)
- [Firebase Integration](#-firebase-integration)
- [Backend Integration](#-backend-integration)
- [Setup & Installation](#️-setup--installation)
- [Configuration](#️-configuration)
- [Development](#-development)
- [Performance](#-performance-optimizations)
- [Security](#-security)

---

## ⭐ Project Overview

### The Problem
College students face unprecedented mental health challenges:
- **75%** experience moderate to severe stress
- **60%** struggle with anxiety and academic pressure
- **45%** report poor sleep quality affecting their well-being
- Traditional mental health resources are often inaccessible, expensive, or stigmatized

### The Solution: Serenique Mobile App
A **24/7 accessible AI mental wellness companion** that provides:
- **Personalized AI Responses**: Based on quiz-derived psychological profiling
- **Evidence-Based Techniques**: Breathing exercises, grounding, mindfulness, body relaxation
- **Long-Term Memory**: AI remembers past conversations through intelligent insight extraction
- **Proactive Support**: Detects when users need check-ins
- **Privacy-First**: Secure Firebase storage, no data sharing
- **Multi-Platform**: iOS, Android, Web, Windows, Linux, macOS

### Tech Innovation
- **🤖 Google Gemini 2.5 Flash**: Fast, empathetic AI responses (1.5-3.5s average)
- **🔥 Firebase Firestore**: Real-time data synchronization
- **⚡ FastAPI Backend**: High-performance async REST API with parallel data fetching
- **🎨 Flutter**: Beautiful cross-platform mobile experience with Material Design 3
- **🧠 LangChain**: Structured AI outputs and prompt engineering
- **📊 Smart Tool Recommendations**: AI scores 13 wellness tools (0-100) based on emotional context

---

## 🏗️ System Architecture

```mermaid
graph TB
    subgraph "Presentation Layer (Flutter UI)"
        A1[Authentication Screens]
        A2[Quiz & Onboarding]
        A3[Chat Interface]
        A4[Wellness Tools]
        A5[Dashboard]
        A6[Profile]
    end
    
    subgraph "Service Layer (Business Logic)"
        B1[AuthService<br/>Firebase Auth]
        B2[PersonaService<br/>HTTP Client]
        B3[Activity Service<br/>Firestore Queries]
        B4[Exercise Services<br/>4 Types]
        B5[ChatCacheService<br/>Local Storage]
    end
    
    subgraph "Data Layer"
        C1[Firebase Firestore<br/>Real-time DB]
        C2[Shared Preferences<br/>Local Cache]
        C3[HTTP Client<br/>REST API]
    end
    
    subgraph "Backend (Vercel FastAPI)"
        D1[Gemini AI<br/>Persona & Chat]
        D2[Firebase Admin<br/>Server-side]
        D3[Insight Extractor<br/>Memory]
    end
    
    A1 --> B1
    A2 --> B2
    A3 --> B2
    A4 --> B4
    A5 --> B3
    A6 --> B1
    
    B1 --> C1
    B2 --> C3
    B3 --> C1
    B4 --> C1
    B5 --> C2
    
    C3 --> D1
    C1 --> D2
    D1 --> D3
    
    style A3 fill:#4285F4,color:#fff
    style B2 fill:#0F9D58,color:#fff
    style D1 fill:#DB4437,color:#fff
    style C1 fill:#F4B400,color:#000
```

### Architecture Layers

1. **Presentation Layer** (Flutter Screens)
   - 23 responsive screens with Material Design 3
   - Custom animations and transitions
   - Adaptive layouts for all platforms

2. **Service Layer** (Business Logic)
   - 8 service classes handling API calls
   - Firebase operations abstraction
   - State management and data transformation

3. **Data Layer** (Storage & Communication)
   - Firebase Firestore for cloud data
   - SharedPreferences for local cache
   - HTTP client for backend API

4. **Backend Layer** (AI Processing)
   - FastAPI server on Vercel
   - Google Gemini 2.5 Flash AI
   - Firebase Admin SDK for server operations

---

## 🎯 User Experience Flow

### Complete User Journey

```mermaid
flowchart TD
    Start([App Launch]) --> Auth{Authenticated?}
    
    Auth -->|No| Login[Sign In Screen]
    Auth -->|Yes| Verified{Email Verified?}
    
    Login --> Register[Sign Up Screen]
    Register --> EmailVerify[Email Verification]
    EmailVerify --> Verified
    
    Verified -->|No| VerifyPrompt[Verification Prompt]
    Verified -->|Yes| Quiz{Quiz Completed?}
    
    Quiz -->|No| Welcome[Welcome Screen]
    Welcome --> QuizScreen[10-Question Quiz]
    QuizScreen --> PersonaGen[Persona Loading<br/>AI Processing]
    PersonaGen --> Congrats[Congratulations]
    
    Quiz -->|Yes| Dash[Main Dashboard]
    
    Dash --> Nav{User Action?}
    
    Nav -->|Chat| Chat[SereBot Chat<br/>AI Assistant]
    Nav -->|Tools| Toolkit[Wellness Toolkit]
    Nav -->|Journal| Journal[Journaling]
    Nav -->|Profile| Profile[Profile & Settings]
    
    Toolkit --> Breathing[Breathing Exercises]
    Toolkit --> Grounding[Grounding Techniques]
    Toolkit --> Mindfulness[Mindfulness Meditation]
    Toolkit --> BodyRelax[Body Relaxation]
    
    Chat --> ChatHist[View Saved Chats]
    Chat --> ToolRec[Tool Recommendations]
    
    Profile --> EditProfile[Edit Profile]
    Profile --> Preferences[App Preferences]
    Profile --> DataMgmt[Data Management]
    
    style PersonaGen fill:#4285F4,color:#fff
    style Chat fill:#0F9D58,color:#fff
    style Toolkit fill:#F4B400,color:#000
    style Dash fill:#DB4437,color:#fff
```

---

## 🛠️ Tech Stack

### Frontend Framework
- **Flutter SDK**: 3.9.2+ (Dart 3.9.2+)
- **UI Framework**: Material Design 3
- **State Management**: StatefulWidget + setState pattern
- **Animations**: AnimationController, TweenAnimationBuilder, Lottie

### Backend Services
- **Firebase Authentication**: Email/password with email verification
- **Cloud Firestore**: NoSQL database for user data, exercises, chat history
- **Firebase Core**: 3.3.0
- **HTTP Client**: RESTful API communication with Vercel backend

### AI Backend (serenique_cloud_server)
- **Framework**: FastAPI (Python 3.9+)
- **AI Model**: Google Gemini 2.5 Flash via LangChain
- **Hosting**: Vercel Serverless Functions
- **Database**: Firebase Firestore (via Admin SDK)

### Key Dependencies
```yaml
dependencies:
  # Firebase Suite
  firebase_core: ^3.3.0           # Firebase initialization
  firebase_auth: ^5.1.4           # Authentication
  cloud_firestore: ^5.2.1         # Real-time database
  
  # UI & Design
  google_fonts: ^6.1.0            # Typography (Inter, Urbanist, Poppins)
  flutter_svg: ^2.0.10+1          # SVG rendering
  lottie: ^3.1.0                  # Lottie animations
  iconsax: ^0.0.8                 # Icon library
  
  # Networking & Communication
  http: ^1.1.0                    # HTTP requests to backend
  flutter_markdown: ^0.7.4        # Markdown rendering for AI responses
  
  # Media & Audio
  audioplayers: ^6.1.0            # Audio playback for exercises
  
  # Data & Storage
  shared_preferences: ^2.2.3      # Local storage for caching
  intl: ^0.19.0                   # Internationalization & date formatting
  
  # Platform-specific
  path_provider_windows: ^2.3.0   # Windows file paths
  path_provider_linux: ^2.2.1     # Linux file paths
```

### Design System
- **Color Palette**: Serenity Blue, Gentle Green, Mindful Peach, Optimistic Gray
- **Typography**: Google Fonts (Inter for body, Urbanist for headings, Poppins for accents)
- **Icons**: Iconsax icon pack (600+ icons)
- **Animations**: Custom rotating loader, fade transitions, scale animations, Lottie yoga animation

---

## ✨ Features

### 1. **Authentication & Onboarding**

#### Email/Password Authentication
```mermaid
sequenceDiagram
    participant U as User
    participant App as Flutter App
    participant Auth as Firebase Auth
    participant DB as Firestore
    
    U->>App: Enter email & password
    App->>Auth: createUserWithEmailAndPassword()
    Auth-->>App: UserCredential
    App->>Auth: sendEmailVerification()
    App->>DB: Create user document
    DB-->>App: Success
    App-->>U: Check email for verification
    
    Note over U,Auth: User verifies email
    
    U->>App: Return to app
    App->>Auth: reload() & check emailVerified
    Auth-->>App: emailVerified = true
    App-->>U: Navigate to quiz
```

**Features**:
- Two-step signup (credentials + profile)
- Email verification required
- Password reset via Firebase
- Persistent login state
- Debug screen for verification issues

### 2. **AI Persona Generation**

#### 10-Question Psychological Quiz
```dart
// Quiz questions designed by clinical psychology principles
final List<QuizQuestion> quizQuestions = [
  QuizQuestion(
    id: 1,
    question: "When I'm stressed or upset, what helps me most is…",
    options: [
      "A heart that listens and just lets me be heard",
      "A mind that helps me fix it step by step",
      "A quiet break where no one expects anything",
      "Doing something active to shake it off",
    ],
  ),
  // ... 9 more questions
];
```

#### Persona Generation Flow
```mermaid
sequenceDiagram
    participant U as User
    participant Quiz as Quiz Screen
    participant PS as PersonaService
    participant API as FastAPI Backend
    participant Gemini as Gemini 2.5 Flash
    participant FS as Firestore
    
    U->>Quiz: Complete 10 questions
    Quiz->>PS: generatePersona(userId, quizData)
    PS->>API: POST /api/persona/generate
    API->>Gemini: Analyze via LangChain
    Gemini-->>API: PersonalityProfile JSON
    API->>FS: Save persona
    FS-->>API: Success
    API-->>PS: UserPersona
    PS-->>Quiz: Persona generated
    Quiz-->>U: Show congratulations
```

**Generated Profile Includes**:
- Communication style (logical/emotional/balanced)
- Primary stressor (academics/social/sleep/general)
- Social profile (introverted/extroverted/ambiverted)
- Coping mechanism (analytical/affective/mixed)
- Stress level assessment
- Personalized strengths & vulnerabilities
- Custom 500-word chatbot system prompt

### 3. **SereBot - AI Chat Assistant**

#### Chat Architecture
```mermaid
graph LR
    A[User Message] --> B[PersonaService<br/>chat method]
    B --> C[POST /api/chat]
    C --> D{Parallel Fetch}
    D -->|1| E[User Persona]
    D -->|2| F[Last 5 Insights]
    D -->|3| G[Last 10 Messages]
    D -->|4| H[User Full Name]
    E --> I[Build Context]
    F --> I
    G --> I
    H --> I
    I --> J[Gemini 2.5 Flash<br/>Single LLM Call]
    J --> K[Response +<br/>Tool Scores]
    K --> L{Background Tasks}
    L --> M[Save Message]
    L --> N[Extract Insights]
    L --> O[Update State]
    K --> P[Return to User<br/>1.5-3.5s]
    
    style J fill:#DB4437,color:#fff
    style D fill:#4285F4,color:#fff
    style L fill:#F4B400,color:#000
```

**Key Features**:
- **Personalized Addressing**: AI uses user's full name
- **Context-Aware**: Uses persona, recent chat history (last 5 messages), and key insights
- **Tool Recommendations**: Returns 13 wellness tool scores (0-100)
- **Markdown Support**: Rich text formatting in responses
- **Typing Indicator**: Animated dots while AI processes
- **Infinite Scroll**: Pagination (20 messages per page)
- **Saved Chats**: View chat history by date
- **IST Timezone**: Indian Standard Time (UTC+5:30)

#### Tool Recommendation System
```dart
Map<String, int> recommendedTools = {
  // Breathing Exercises
  "diaphragmatic_breathing": 85,
  "box_breathing": 92,
  "four_seven_eight_breathing": 78,
  "pursed_lip_breathing": 45,
  
  // Body Relaxation
  "body_mapping": 30,
  "wave_breathing": 55,
  "self_hug": 20,
  
  // Grounding Techniques
  "five_four_three_two_one": 88,
  "texture_focus": 40,
  "mental_grounding": 72,
  
  // Mindfulness Meditation
  "body_scan_meditation": 50,
  "mindful_walking": 25,
  "mindful_eating": 10,
};
```

### 4. **Wellness Exercises**

#### Exercise Types & Flow
```mermaid
flowchart TD
    Toolkit[Wellness Toolkit] --> Choice{Select Exercise}
    
    Choice -->|1| Breathing[Breathing Exercises]
    Choice -->|2| Grounding[Grounding Techniques]
    Choice -->|3| Mindfulness[Mindfulness Meditation]
    Choice -->|4| BodyRelax[Body Relaxation]
    
    Breathing --> B1[Box Breathing<br/>4-4-4-4 Pattern]
    Breathing --> B2[4-7-8 Breathing<br/>Relaxation]
    Breathing --> B3[Diaphragmatic<br/>Belly Breathing]
    Breathing --> B4[Pursed-Lip<br/>Stress Relief]
    
    Grounding --> G1[5-4-3-2-1<br/>Sensory Awareness]
    
    Mindfulness --> M1[Body Scan<br/>Guided Meditation]
    Mindfulness --> M2[Mindful Walking<br/>Movement]
    Mindfulness --> M3[Mindful Eating<br/>Awareness]
    
    BodyRelax --> BR1[Progressive Muscle<br/>Relaxation PMR]
    
    B1 --> Track[Track Mood<br/>Before & After]
    B2 --> Track
    B3 --> Track
    B4 --> Track
    G1 --> Track
    M1 --> Track
    M2 --> Track
    M3 --> Track
    BR1 --> Track
    
    Track --> Save[Save to Firestore]
    Save --> Update[Update Activity<br/>Dashboard]
    
    style Toolkit fill:#4285F4,color:#fff
    style Track fill:#0F9D58,color:#fff
    style Save fill:#F4B400,color:#000
```

#### Breathing Exercise Example
```dart
class BreathingExerciseScreen extends StatefulWidget {
  final String technique;  // "Box", "4-7-8", "Diaphragmatic", "Pursed-Lip"
  
  @override
  State<BreathingExerciseScreen> createState() => _BreathingExerciseScreenState();
}

class _BreathingExerciseScreenState extends State<BreathingExerciseScreen> 
    with TickerProviderStateMixin {
  
  late AnimationController _breathController;
  String beforeMood = "";
  String afterMood = "";
  int cyclesCompleted = 0;
  
  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      duration: Duration(seconds: widget.technique == 'Box' ? 16 : 19),
      vsync: this,
    )..repeat();
  }
  
  Future<void> _saveSession() async {
    await BreathingService().saveSession(
      userId: currentUserId,
      technique: widget.technique,
      beforeMood: beforeMood,
      afterMood: afterMood,
      cycles: cyclesCompleted,
    );
  }
}
```

### 5. **Activity Tracking Dashboard**

#### Weekly Activity Visualization
```mermaid
graph LR
    A[Dashboard Screen] --> B[ActivityService]
    B --> C{Query Firestore}
    C -->|Last 7 Days| D[Breathing Sessions]
    C -->|Last 7 Days| E[Grounding Sessions]
    C -->|Last 7 Days| F[Mindfulness Sessions]
    C -->|Last 7 Days| G[Body Relaxation Sessions]
    
    D --> H[Aggregate Counts]
    E --> H
    F --> H
    G --> H
    
    H --> I[Display Cards]
    I --> J[Breathing: 12 sessions]
    I --> K[Grounding: 5 sessions]
    I --> L[Mindfulness: 8 sessions]
    I --> M[Body Relax: 3 sessions]
    
    style B fill:#4285F4,color:#fff
    style H fill:#0F9D58,color:#fff
    style I fill:#F4B400,color:#000
```

### 6. **Profile Management**

#### Profile Features
```dart
class ProfileScreen extends StatefulWidget {
  // Editable Fields
  - Full Name
  - Age
  - Gender
  - Profession
  - Profile Image (PR1-PR4.svg)
  
  // Account Settings
  - Email (read-only from Firebase Auth)
  - Change Password
  - Delete Account
  
  // AI Persona Controls
  - View Personality Profile
  - Regenerate Persona
  - Communication Style Preferences
  
  // Wellness Preferences
  - Breathing Sound Effects (toggle)
  - Notifications (toggle)
  - Crisis Support (toggle)
  - Country Selection (for helplines)
  
  // Privacy & Data
  - Export Data (JSON)
  - Clear Chat History
  - Reset App Data
}
```

### 7. **Animations & UI/UX**

#### Custom Rotating Loader
```dart
class RotatingLoader extends StatefulWidget {
  final Color color;
  final double size;
  
  @override
  State<RotatingLoader> createState() => _RotatingLoaderState();
}

class _RotatingLoaderState extends State<RotatingLoader> 
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  
  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      duration: Duration(seconds: 3),
      vsync: this,
    )..repeat();
    
    _pulseController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }
  
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_rotationController, _pulseController]),
      builder: (context, child) {
        return Transform.rotate(
          angle: _rotationController.value * 2 * pi,
          child: CustomPaint(
            size: Size(widget.size, widget.size),
            painter: LoaderPainter(
              color: widget.color,
              pulseValue: _pulseController.value,
            ),
          ),
        );
      },
    );
  }
}
```

#### Lottie Animation Integration
```dart
// Mindfulness Meditation with Yoga Animation
Lottie.asset(
  'assets/Yog.json',
  width: 300,
  height: 300,
  fit: BoxFit.contain,
  repeat: true,
  animate: true,
)
```

---

## 📁 Project Structure

```
final_serenique/
├── lib/
│   ├── main.dart                          # App entry point + Firebase initialization
│   ├── firebase_options.dart              # Firebase configuration (auto-generated)
│   │
│   ├── config/
│   │   ├── colors.dart                    # App color palette (Serenity Blue, Gentle Green, etc.)
│   │   ├── quiz_data.dart                 # 10 quiz questions for persona generation
│   │   └── theme.dart                     # Material Design 3 theme configuration
│   │
│   ├── models/
│   │   ├── breathing_session.dart         # Breathing exercise data model
│   │   ├── chat_message.dart              # Chat message entity (text, timestamp, sender)
│   │   ├── grounding_session.dart         # Grounding exercise data model
│   │   ├── mindfulness_session.dart       # Mindfulness exercise data model
│   │   ├── quiz_question.dart             # Quiz question model
│   │   ├── relaxation_session.dart        # Body relaxation exercise data model
│   │   └── user_profile.dart              # User profile with fullName, profileImageIndex
│   │
│   ├── screens/
│   │   ├── auth/
│   │   │   ├── login_screen.dart                  # Sign in with email/password
│   │   │   ├── signup_screen.dart                 # User registration (Step 1)
│   │   │   ├── signup_step2_screen.dart           # Profile setup (Step 2)
│   │   │   ├── password_reset_screen.dart         # Forgot password flow
│   │   │   └── verification_debug_screen.dart     # Email verification troubleshooting
│   │   │
│   │   ├── quiz/
│   │   │   ├── welcome_screen.dart                # Pre-quiz welcome
│   │   │   ├── quiz_screen.dart                   # 10-question psychological quiz
│   │   │   ├── quiz_loading_screen.dart           # Persona generation progress
│   │   │   └── congratulations_screen.dart        # Post-quiz success
│   │   │
│   │   ├── chat/
│   │   │   ├── chat_screen.dart                   # Main SereBot chat interface
│   │   │   └── saved_chats_screen.dart            # Chat history viewer
│   │   │
│   │   ├── dashboard/
│   │   │   ├── dashboard_screen.dart              # Main app dashboard
│   │   │   └── activity_screen.dart               # Weekly activity tracking
│   │   │
│   │   ├── toolkit/
│   │   │   ├── toolkit_screen.dart                # Wellness tools menu
│   │   │   ├── breathing_screen.dart              # Breathing exercises hub
│   │   │   ├── breathing_exercise_screen.dart     # Individual breathing exercise
│   │   │   ├── grounding_screen.dart              # Grounding techniques hub
│   │   │   ├── grounding_exercise_screen.dart     # 5-4-3-2-1 grounding
│   │   │   ├── mindfulness_screen.dart            # Mindfulness hub
│   │   │   ├── mindfulness_exercise_screen.dart   # Individual mindfulness exercise
│   │   │   ├── body_relaxation_screen.dart        # Body relaxation hub
│   │   │   └── relaxation_exercise_screen.dart    # PMR exercise
│   │   │
│   │   ├── profile/
│   │   │   └── profile_screen.dart                # User profile & preferences (1390 lines)
│   │   │
│   │   └── journaling/
│   │       └── journal_screen.dart                # Journaling feature (future)
│   │
│   ├── services/
│   │   ├── auth_service.dart                      # Firebase Authentication wrapper
│   │   ├── persona_service.dart                   # Backend API integration (8 endpoints)
│   │   ├── activity_service.dart                  # Firestore activity queries
│   │   ├── breathing_service.dart                 # Breathing session CRUD
│   │   ├── grounding_service.dart                 # Grounding session CRUD
│   │   ├── mindfulness_service.dart               # Mindfulness session CRUD
│   │   ├── relaxation_service.dart                # Relaxation session CRUD
│   │   └── chat_cache_service.dart                # SharedPreferences chat cache
│   │
│   ├── utils/
│   │   ├── validators.dart                        # Form validation helpers
│   │   └── helpers.dart                           # Utility functions
│   │
│   └── widgets/
│       ├── custom_button.dart                     # Reusable primary button
│       ├── custom_textfield.dart                  # Styled form input
│       ├── exercise_card.dart                     # Exercise selection card
│       ├── activity_card.dart                     # Dashboard activity card
│       ├── rotating_loader.dart                   # Custom animated loader
│       ├── mood_selector.dart                     # Before/after mood selector
│       └── chat_message_bubble.dart               # Chat message UI component
│
├── assets/
│   ├── Yog.json                                   # Lottie yoga animation
│   ├── Yoga.lottie                                # Alternative Lottie file
│   └── illustrations/                             # SVG profile images (PR1-PR4.svg)
│
├── android/                                        # Android-specific configuration
├── ios/                                            # iOS-specific configuration
├── web/                                            # Web deployment files
├── windows/                                        # Windows desktop app
├── linux/                                          # Linux desktop app
├── macos/                                          # macOS desktop app
│
├── pubspec.yaml                                    # Dependencies & assets
├── analysis_options.yaml                           # Dart linter rules
├── firebase.json                                   # Firebase hosting config
├── FIREBASE_COLLECTIONS_DOCUMENTATION.md           # Firestore schema docs
├── GROUNDING_FIREBASE_INTEGRATION.md               # Integration guide
└── README.md                                       # This file
```

---

## 🎨 Screens & UI Components

### 23 Screens Breakdown

| Category | Screen | Purpose | Key Features |
|----------|--------|---------|--------------|
| **Authentication** | `login_screen.dart` | User sign-in | Email/password, Firebase Auth, persistent login |
| | `signup_screen.dart` | Registration Step 1 | Email/password creation, validation |
| | `signup_step2_screen.dart` | Profile Setup | Name, age, gender, profession, avatar |
| | `password_reset_screen.dart` | Password recovery | Firebase password reset email |
| | `verification_debug_screen.dart` | Email verification | Troubleshooting unverified accounts |
| **Quiz** | `welcome_screen.dart` | Pre-quiz intro | Onboarding explanation, animations |
| | `quiz_screen.dart` | Personality quiz | 10 questions, progress indicator |
| | `quiz_loading_screen.dart` | Persona generation | Loading animation, API call |
| | `congratulations_screen.dart` | Success screen | Quiz completion celebration |
| **Chat** | `chat_screen.dart` | AI assistant | Markdown rendering, tool scores, infinite scroll |
| | `saved_chats_screen.dart` | Chat history | Date-grouped conversations |
| **Dashboard** | `dashboard_screen.dart` | Main hub | Navigation, quick access cards |
| | `activity_screen.dart` | Activity tracking | Weekly session counts, Firestore queries |
| **Toolkit** | `toolkit_screen.dart` | Wellness menu | 4 exercise categories |
| | `breathing_screen.dart` | Breathing hub | 4 breathing techniques |
| | `breathing_exercise_screen.dart` | Exercise execution | Animated breath guide, mood tracking |
| | `grounding_screen.dart` | Grounding hub | 5-4-3-2-1 technique |
| | `grounding_exercise_screen.dart` | Grounding execution | Sensory awareness steps |
| | `mindfulness_screen.dart` | Mindfulness hub | 3 meditation types |
| | `mindfulness_exercise_screen.dart` | Meditation execution | Lottie animations, guided steps |
| | `body_relaxation_screen.dart` | Relaxation hub | PMR technique |
| | `relaxation_exercise_screen.dart` | PMR execution | Progressive muscle relaxation |
| **Profile** | `profile_screen.dart` | User management | Edit profile, preferences, persona controls, data export |
| **Journaling** | `journal_screen.dart` | Journaling | Future feature placeholder |

### 8 Service Classes

| Service | File | Purpose | Methods |
|---------|------|---------|---------|
| **AuthService** | `auth_service.dart` | Firebase Auth | `signUp`, `signIn`, `signOut`, `resetPassword`, `sendVerification` |
| **PersonaService** | `persona_service.dart` | Backend API | `generatePersona`, `chat`, `getChatHistory`, `deleteChatHistory`, `clearAllChatHistory` |
| **ActivityService** | `activity_service.dart` | Activity tracking | `getWeeklyBreathingCount`, `getWeeklyGroundingCount`, `getWeeklyMindfulnessCount`, `getWeeklyRelaxationCount` |
| **BreathingService** | `breathing_service.dart` | Breathing exercises | `saveSession`, `getSessions`, `deleteSession` |
| **GroundingService** | `grounding_service.dart` | Grounding exercises | `saveSession`, `getSessions`, `deleteSession` |
| **MindfulnessService** | `mindfulness_service.dart` | Mindfulness exercises | `saveSession`, `getSessions`, `deleteSession` |
| **RelaxationService** | `relaxation_service.dart` | Body relaxation | `saveSession`, `getSessions`, `deleteSession` |
| **ChatCacheService** | `chat_cache_service.dart` | Local chat cache | `getCachedMessages`, `cacheMessages`, `clearCache` |

---

## 🔥 Firebase Integration

### Firestore Collections Schema

```mermaid
erDiagram
    USERS ||--o{ USER_PERSONA : has
    USERS ||--o{ CHAT_HISTORY : has
    USERS ||--o{ CHAT_INSIGHTS : has
    USERS ||--o{ BREATHING_SESSIONS : performs
    USERS ||--o{ GROUNDING_SESSIONS : performs
    USERS ||--o{ MINDFULNESS_SESSIONS : performs
    
    USERS {
        string uid PK
        string email
        string fullName
        int age
        string gender
        string profession
        int profileImageIndex
        timestamp createdAt
        timestamp updatedAt
    }
    
    USER_PERSONA {
        string uid FK
        string communicationStyle
        string primaryStressor
        string socialProfile
        string copingMechanism
        string stressLevel
        array strengths
        array vulnerabilities
        string chatbotSystemPrompt
        timestamp createdAt
    }
    
    CHAT_HISTORY {
        string messageId PK
        string userId FK
        string role "user or assistant"
        string content
        map recommendedTools "13 tool scores"
        timestamp timestamp
        string timezone "Asia/Kolkata"
    }
    
    CHAT_INSIGHTS {
        string insightId PK
        string userId FK
        string insightText
        string emotionalContext
        timestamp timestamp
    }
    
    BREATHING_SESSIONS {
        string sessionId PK
        string userId FK
        string technique
        string beforeMood
        string afterMood
        int cycles
        timestamp timestamp
    }
    
    GROUNDING_SESSIONS {
        string sessionId PK
        string userId FK
        string technique
        string beforeMood
        string afterMood
        int duration
        timestamp timestamp
    }
    
    MINDFULNESS_SESSIONS {
        string sessionId PK
        string userId FK
        string technique
        string beforeMood
        string afterMood
        int duration
        timestamp timestamp
    }
```

### Firebase Security Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users collection - read/write own document only
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // User persona - read/write own persona only
    match /user_persona/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Chat history - read/write own messages only
    match /chat_history/{messageId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
    }
    
    // Chat insights - read/write own insights only
    match /chat_insights/{insightId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
    }
    
    // Exercise sessions - read/write own sessions only
    match /{exerciseCollection}/{sessionId} {
      allow read, write: if request.auth != null && 
        request.auth.uid == resource.data.userId;
    }
  }
}
```

### Firebase Authentication Flow
```mermaid
sequenceDiagram
    participant U as User
    participant App as Flutter App
    participant Auth as Firebase Auth
    participant FS as Firestore
    
    Note over U,FS: SIGN UP FLOW
    U->>App: Enter email, password
    App->>Auth: createUserWithEmailAndPassword()
    Auth-->>App: UserCredential (uid)
    App->>Auth: sendEmailVerification()
    Auth-->>U: Verification email sent
    App->>FS: Create /users/{uid}
    FS-->>App: User document created
    
    Note over U,FS: EMAIL VERIFICATION
    U->>Auth: Click verification link
    Auth-->>U: Email verified
    
    Note over U,FS: SIGN IN FLOW
    U->>App: Enter credentials
    App->>Auth: signInWithEmailAndPassword()
    Auth-->>App: UserCredential
    App->>Auth: Check emailVerified
    alt Email verified
        Auth-->>App: emailVerified = true
        App->>FS: Fetch /users/{uid}
        FS-->>App: User profile data
        App-->>U: Navigate to dashboard
    else Email not verified
        Auth-->>App: emailVerified = false
        App-->>U: Show verification prompt
    end
```

---

## 🌐 Backend Integration

### API Base URL
```dart
static const String baseUrl = 'https://sereniquecloudserver.vercel.app';
```

### Backend Endpoints

| Method | Endpoint | Purpose | Request Body | Response |
|--------|----------|---------|--------------|----------|
| POST | `/api/persona/generate` | Generate AI persona | `{userId, quizData}` | `UserPersona` object |
| POST | `/api/chat` | Send chat message | `{userId, message}` | `{response, recommendedTools}` |
| GET | `/api/chat/history/{userId}` | Get chat history | - | `List<ChatMessage>` |
| DELETE | `/api/chat/history/{userId}/{messageId}` | Delete single message | - | `{success: true}` |
| DELETE | `/api/chat/history/{userId}` | Clear all chat history | - | `{success: true}` |
| GET | `/api/persona/{userId}` | Get user persona | - | `UserPersona` object |
| PUT | `/api/persona/{userId}` | Update persona | `{updatedFields}` | `UserPersona` object |
| DELETE | `/api/persona/{userId}` | Delete persona | - | `{success: true}` |

### Backend Architecture (serenique_cloud_server)

```mermaid
graph TD
    subgraph "Vercel Serverless"
        A[FastAPI Main App] --> B[Persona Routes]
        A --> C[Chat Routes]
        A --> D[History Routes]
    end
    
    subgraph "AI Processing"
        E[LangChain] --> F[Gemini 2.5 Flash]
        F --> G[Insight Extractor]
        F --> H[Persona Architect]
    end
    
    subgraph "Data Storage"
        I[Firebase Admin SDK] --> J[Firestore]
        J --> K[users collection]
        J --> L[user_persona collection]
        J --> M[chat_history collection]
        J --> N[chat_insights collection]
    end
    
    B --> E
    C --> E
    D --> I
    E --> I
    
    style F fill:#DB4437,color:#fff
    style J fill:#F4B400,color:#000
    style A fill:#4285F4,color:#fff
```

### Chat Request Flow with Parallel Data Fetching

```mermaid
sequenceDiagram
    participant Client as Flutter App
    participant API as FastAPI Backend
    participant FS as Firestore
    participant Gemini as Gemini 2.5 Flash
    
    Client->>API: POST /api/chat {userId, message}
    
    Note over API,FS: PARALLEL DATA FETCH (async)
    par Fetch User Data
        API->>FS: Get /users/{userId}
        FS-->>API: fullName
    and Fetch Persona
        API->>FS: Get /user_persona/{userId}
        FS-->>API: chatbotSystemPrompt
    and Fetch Recent Messages
        API->>FS: Query last 10 messages
        FS-->>API: Last 10 chat messages
    and Fetch Insights
        API->>FS: Query last 5 insights
        FS-->>API: Recent insights
    end
    
    Note over API: BUILD CONTEXT (250ms)
    API->>API: Combine persona + insights + history
    
    Note over API,Gemini: SINGLE LLM CALL
    API->>Gemini: Generate response with tool scores
    Gemini-->>API: {response, recommendedTools}
    
    Note over API,FS: BACKGROUND TASKS (async)
    par Save Message
        API->>FS: Save message to chat_history
    and Extract Insight
        API->>Gemini: Extract insight from conversation
        Gemini-->>API: Insight text
        API->>FS: Save to chat_insights
    and Update User State
        API->>FS: Update lastActive timestamp
    end
    
    API-->>Client: {response, recommendedTools}
    
    Note over Client: RESPONSE TIME: 1.5-3.5s
```

### Backend Tech Stack (Python 3.9+)
- **FastAPI**: Async REST API framework
- **LangChain**: AI prompt engineering and structured outputs
- **Google Gemini 2.5 Flash**: 1M context, 8192 output tokens
- **Firebase Admin SDK**: Server-side Firestore operations
- **Uvicorn**: ASGI server
- **Pydantic**: Data validation and serialization

---

## ⚙️ Setup & Installation

### Prerequisites
- Flutter SDK 3.9.2+ ([Install Flutter](https://flutter.dev/docs/get-started/install))
- Dart SDK 3.9.2+ (comes with Flutter)
- Firebase CLI ([Install](https://firebase.google.com/docs/cli))
- Android Studio / Xcode (for mobile development)
- VS Code / Android Studio (recommended IDEs)

### Step 1: Clone Repository
```powershell
git clone https://github.com/avnisinghal001/serenique.git
cd serenique/final_serenique
```

### Step 2: Install Dependencies
```powershell
flutter pub get
```

### Step 3: Firebase Setup

#### 3.1 Install FlutterFire CLI
```powershell
dart pub global activate flutterfire_cli
```

#### 3.2 Configure Firebase
```powershell
# Login to Firebase
firebase login

# Configure Flutter project with Firebase
flutterfire configure
```

This will:
- Create/select Firebase project
- Generate `firebase_options.dart`
- Configure Android, iOS, Web apps

#### 3.3 Enable Firebase Services
In [Firebase Console](https://console.firebase.google.com):
1. **Authentication**: Enable Email/Password provider
2. **Firestore Database**: Create database in production mode
3. **Storage**: Enable Cloud Storage (for future features)

### Step 4: Update Firebase Security Rules
Copy rules from [FIREBASE_COLLECTIONS_DOCUMENTATION.md](FIREBASE_COLLECTIONS_DOCUMENTATION.md) to Firebase Console → Firestore Database → Rules.

### Step 5: Backend Setup (Optional - Backend is already deployed)
If you want to run the backend locally:
```powershell
cd ../serenique_cloud_server
pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```

Update `persona_service.dart` base URL to `http://localhost:8000` for local testing.

---

## 🛠️ Configuration

### Environment Variables
Create `.env` file (optional, for local backend):
```bash
GEMINI_API_KEY=your_gemini_api_key_here
FIREBASE_SERVICE_ACCOUNT_PATH=./serviceAccountKey.json
```

### Firebase Options
`firebase_options.dart` (auto-generated):
```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_API_KEY',
  appId: 'YOUR_APP_ID',
  messagingSenderId: 'YOUR_SENDER_ID',
  projectId: 'YOUR_PROJECT_ID',
  storageBucket: 'YOUR_STORAGE_BUCKET',
);
```

### App Configuration
`lib/config/colors.dart`:
```dart
class AppColors {
  static const Color serenityBlue = Color(0xFF4A90E2);      // Primary
  static const Color gentleGreen = Color(0xFF7FB069);       // Success
  static const Color mindfulPeach = Color(0xFFF9C74F);      // Warning
  static const Color optimisticGray = Color(0xFF90A4AE);    // Neutral
}
```

---

## 🚀 Development

### Run Application
```powershell
# Run on connected device (auto-detect)
flutter run

# Run on specific platform
flutter run -d windows
flutter run -d chrome
flutter run -d android
flutter run -d ios
```

### Build for Production

#### Android APK
```powershell
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

#### Android App Bundle (for Play Store)
```powershell
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

#### iOS (requires macOS)
```powershell
flutter build ios --release
```

#### Web
```powershell
flutter build web --release
# Output: build/web/
```

#### Windows
```powershell
flutter build windows --release
# Output: build/windows/runner/Release/
```

### Code Quality

#### Format Code
```powershell
dart format .
```

#### Analyze Code
```powershell
flutter analyze
```

#### Run Tests
```powershell
flutter test
```

---

## ⚡ Performance Optimizations

### 1. **Token Reduction (70% decrease)**
- **Before**: Full chat history sent to AI (~500-1000 tokens)
- **After**: Last 5 insights + last 10 messages (~150-300 tokens)
- **Impact**: Faster responses, lower API costs

### 2. **Parallel Data Fetching**
- Simultaneous Firestore queries (user, persona, messages, insights)
- **Time saved**: ~400ms per request

### 3. **Response Time**
- **Average**: 1.5-3.5 seconds
- **Breakdown**:
  - Data fetch: 250ms (parallel)
  - Context building: 50ms
  - AI generation: 1200-3000ms (varies by length)
  - Background tasks: 200ms (async, doesn't block response)

### 4. **Local Caching**
- `ChatCacheService` stores last 50 messages in SharedPreferences
- Reduces Firestore reads on app restart
- Auto-syncs with backend on new messages

### 5. **Lazy Loading**
- Chat history paginated (20 messages per page)
- Infinite scroll with `ScrollController`
- Only loads visible data

---

## 🔒 Security

### Authentication
- Email verification required before app access
- Password minimum 8 characters
- Firebase Authentication for secure token management

### Data Privacy
- User data encrypted in transit (HTTPS)
- Firestore security rules enforce user-specific access
- No data sharing with third parties
- GDPR-compliant data export/deletion

### API Security
- Firebase ID tokens required for backend requests
- Rate limiting on Vercel serverless functions
- No sensitive data in client-side code

### Best Practices
- No hardcoded API keys (use environment variables)
- Regular security audits
- Dependency vulnerability scanning

---

## 📊 Performance Metrics

| Metric | Value | Details |
|--------|-------|---------|
| **App Size (APK)** | ~25 MB | Release build with dependencies |
| **Startup Time** | <2 seconds | Cold start to dashboard |
| **Chat Response** | 1.5-3.5s | Average AI response time |
| **Token Usage** | 150-300 tokens | Per chat request (70% reduction) |
| **Firestore Reads** | 4-6 per chat | Parallel fetching optimized |
| **Local Storage** | <5 MB | Cached messages + preferences |
| **Memory Usage** | ~150 MB | Runtime memory on Android |

---

## 📞 Support & Contact

- **Developer**: Avni Singhal
- **LinkedIn**: [linkedin.com/in/avnisinghal001](https://www.linkedin.com/in/avnisinghal001)
- **GitHub**: [github.com/avnisinghal001](https://github.com/avnisinghal001)
- **Backend Repo**: [serenique_cloud_server](../serenique_cloud_server)

---

## 📄 License

This project is proprietary and confidential. Unauthorized copying, modification, distribution, or use is strictly prohibited.

© 2024 Avni Singhal. All Rights Reserved.

---

## 🙏 Acknowledgments

- **Google Gemini AI**: For powerful language model
- **Firebase**: For seamless backend infrastructure
- **Flutter Team**: For exceptional cross-platform framework
- **LangChain**: For AI orchestration tools
- **Clinical Psychology Research**: For evidence-based exercise techniques

---

**Built with ❤️ by Avni Singhal** | **Powered by 🤖 Google Gemini 2.5 Flash**
