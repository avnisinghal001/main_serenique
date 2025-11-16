/// API Configuration for Serenique Backend
/// 
/// This file contains all backend API endpoints and configuration.
/// Update BASE_URL to switch between local and production servers.
class ApiConfig {
  // Backend Server URL
  static const String BASE_URL = 'https://sereniquecloudserver.vercel.app';
  
  // Alternative URLs (for switching environments)
  // static const String BASE_URL = 'http://localhost:5001'; // Local development
  // static const String BASE_URL = 'https://sereniquecloudserver.vercel.app'; // Production
  
  // API Endpoints
  static const String GENERATE_PERSONA = '/api/persona/generate';
  static const String GET_PERSONA = '/api/persona';
  static const String UPDATE_STATE = '/api/persona/update-state';
  static const String CHAT = '/api/chat';
  static const String HEALTH = '/api/health';
  static const String STATS = '/api/stats';
  static const String INSIGHTS = '/api/insights';
  
  // Full endpoint URLs
  static String get generatePersonaUrl => '$BASE_URL$GENERATE_PERSONA';
  static String get updateStateUrl => '$BASE_URL$UPDATE_STATE';
  static String get chatUrl => '$BASE_URL$CHAT';
  static String get healthUrl => '$BASE_URL$HEALTH';
  static String get statsUrl => '$BASE_URL$STATS';
  
  static String getPersonaUrl(String userId) => '$BASE_URL$GET_PERSONA/$userId';
  static String getInsightsUrl(String userId) => '$BASE_URL$INSIGHTS/$userId';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 60);
  
  // Headers
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}

/// Action types for state updates
class ActionType {
  static const String chatMessage = 'chat_message';
  static const String toolUsed = 'tool_used';
  static const String moodUpdate = 'mood_update';
  static const String stressorAdded = 'stressor_added';
  static const String copingSuccess = 'coping_success';
  static const String sleepLog = 'sleep_log';
}

/// Valid mood values
class MoodType {
  static const String anxious = 'ANXIOUS';
  static const String calm = 'CALM';
  static const String happy = 'HAPPY';
  static const String sad = 'SAD';
  static const String stressed = 'STRESSED';
  static const String neutral = 'NEUTRAL';
  static const String overwhelmed = 'OVERWHELMED';
  
  static List<String> get all => [
    anxious, calm, happy, sad, stressed, neutral, overwhelmed
  ];
}

/// Wellness tool names
class WellnessTool {
  static const String breathingExercise = 'breathing_exercise';
  static const String bodyScan = 'body_scan';
  static const String groundingExercise = 'grounding_exercise';
  static const String mindfulness = 'mindfulness';
  static const String journaling = 'journaling';
}
