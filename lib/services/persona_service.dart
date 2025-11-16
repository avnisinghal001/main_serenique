import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';

/// Service for interacting with Serenique LangChain Cloud Server
/// Handles persona generation and live state updates
class PersonaService {
  // Vercel deployed backend server
  static const String _baseUrl = 'https://sereniquecloudserver.vercel.app';

  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Generate personalized chatbot persona from quiz responses
  ///
  /// This sends quiz data to the LangChain server which:
  /// 1. Analyzes responses using AI (OpenRouter + Claude)
  /// 2. Generates personalityProfile and liveUserState
  /// 3. Saves to Firebase Firestore (user_persona collection)
  /// 4. Returns complete persona for immediate use
  ///
  /// Returns: Map containing user_persona with:
  /// - personality_profile: Static personality traits from quiz
  /// - live_user_state: Dynamic state (current mood, engagement metrics)
  Future<Map<String, dynamic>?> generatePersona(
      Map<int, String> quizData) async {
    print('\n═══════════════════════════════════════════════════════');
    print('🚀 PERSONA GENERATION REQUEST STARTED');
    print('═══════════════════════════════════════════════════════');
    
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print('❌ ERROR: No user logged in');
        print('═══════════════════════════════════════════════════════\n');
        return null;
      }

      print('👤 User ID: ${user.uid}');
      print('📝 Quiz Answers: ${quizData.length} questions answered');
      print('🔗 Endpoint: $_baseUrl/api/persona/generate');
      
      final url = Uri.parse('$_baseUrl/api/persona/generate');
      
      print('\n⏳ Sending request to backend server...');
      
      // Convert Map<int, String> to Map<String, String> for JSON encoding
      final quizDataStringKeys = quizData.map(
        (key, value) => MapEntry(key.toString(), value),
      );
      
      final requestBody = {
        'user_id': user.uid,
        'quiz_data': quizDataStringKeys,
      };
      
      print('📤 Request Body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          print('⏱️  Request timed out after 30 seconds');
          throw Exception('Request timed out - backend may be slow or unavailable');
        },
      );

      print('\n📥 Response received:');
      print('   Status Code: ${response.statusCode}');
      print('   Status: ${response.statusCode == 200 ? "✅ SUCCESS" : "❌ FAILED"}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('   Response Body: ${jsonEncode(data)}');

        if (data['success'] == true) {
          print('\n✅ PERSONA GENERATION SUCCESSFUL!');
          print('───────────────────────────────────────────────────────');
          
          final persona = data['user_persona'];
          final profile = persona['personality_profile'];
          final liveState = persona['live_user_state'];
          
          print('📊 PERSONALITY PROFILE:');
          print('   • Communication Style: ${profile['communication_style']}');
          print('   • Primary Stressor: ${profile['primary_stressor']}');
          print('   • Coping Mechanism: ${profile['coping_mechanism']}');
          print('   • Energy Level: ${profile['energy_level']}');
          print('   • Social Preference: ${profile['social_preference']}');
          
          print('\n🎯 LIVE USER STATE:');
          print('   • Current Mood: ${liveState['current_mood']}');
          print('   • Stress Level: ${liveState['stress_level']}/10');
          print('   • Engagement: ${liveState['engagement_level']}');
          
          // Safely handle active_stressors which might be null
          final activeStressors = liveState['active_stressors'];
          if (activeStressors != null && activeStressors is List) {
            print('   • Active Stressors: ${activeStressors.length}');
          } else {
            print('   • Active Stressors: 0');
          }
          
          print('\n💾 Persona automatically saved to Firestore by backend');
          print('═══════════════════════════════════════════════════════\n');
          
          return data['user_persona'];
        } else {
          print('⚠️  Server returned success=false');
          print('   Message: ${data['message']}');
          print('═══════════════════════════════════════════════════════\n');
          return null;
        }
      } else {
        print('❌ REQUEST FAILED');
        print('   Status Code: ${response.statusCode}');
        print('   Response Body: ${response.body}');
        print('═══════════════════════════════════════════════════════\n');
        return null;
      }
    } catch (e, stackTrace) {
      print('\n❌ EXCEPTION OCCURRED');
      print('   Error: $e');
      print('   Stack Trace: $stackTrace');
      print('═══════════════════════════════════════════════════════\n');
      return null;
    }
  }

  /// Retrieve existing persona from server
  ///
  /// Used when initializing chat to load user's personality profile
  /// and current live state from Firestore.
  Future<Map<String, dynamic>?> getPersona() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print('❌ Cannot get persona: No user logged in');
        return null;
      }

      final url = Uri.parse('$_baseUrl/api/persona/${user.uid}');

      print('🔍 Fetching persona for user: ${user.uid}');
      print('   URL: $url');

      final response = await http.get(url).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          print('⏱️  Get persona request timed out');
          throw Exception('Get persona timed out');
        },
      );

      print('📥 Get persona response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          print('✅ Persona retrieved successfully');
          return data['user_persona'];
        }
      } else if (response.statusCode == 404) {
        print('ℹ️  No persona found for user. Generate one first.');
        return null;
      } else {
        print('❌ Failed to get persona. Status: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Error getting persona: $e');
      return null;
    }
    return null;
  }

  /// Update live user state based on app interactions
  ///
  /// Call this whenever user:
  /// - Sends a chat message (with detected mood)
  /// - Uses a mental wellness tool
  /// - Logs sleep data
  /// - Any other tracked interaction
  ///
  /// The server updates liveUserState in Firebase with:
  /// - Current mood
  /// - Recent stressors
  /// - Coping successes
  /// - Engagement metrics
  ///
  /// Example actions:
  /// ```dart
  /// // After chat message
  /// await personaService.updateUserState({
  ///   'type': 'chat_message',
  ///   'content': 'I'm feeling really anxious about my exam',
  ///   'mood': 'anxious',
  ///   'stressor_detected': 'academic stress'
  /// });
  ///
  /// // After using breathing exercise tool
  /// await personaService.updateUserState({
  ///   'type': 'tool_use',
  ///   'tool_name': 'breathing_exercise'
  /// });
  ///
  /// // After logging sleep
  /// await personaService.updateUserState({
  ///   'type': 'sleep_log',
  ///   'hours': 6,
  ///   'quality': 'poor'
  /// });
  /// ```
  Future<Map<String, dynamic>?> updateUserState(
      Map<String, dynamic> action) async {
    print('\n───────────────────────────────────────────────────────');
    print('🔄 UPDATING USER STATE');
    print('───────────────────────────────────────────────────────');
    
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print('❌ Cannot update state: No user logged in');
        print('───────────────────────────────────────────────────────\n');
        return null;
      }

      print('👤 User ID: ${user.uid}');
      print('📝 Action Type: ${action['type']}');
      print('🔗 Endpoint: $_baseUrl/api/persona/update-state');
      
      final url = Uri.parse('$_baseUrl/api/persona/update-state');
      
      final requestBody = {
        'user_id': user.uid,
        'action': action,
      };
      
      print('📤 Request Body: ${jsonEncode(requestBody)}');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );

      print('\n📥 Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          print('✅ USER STATE UPDATED SUCCESSFULLY');
          final updatedState = data['updated_state'];
          print('   Current Mood: ${updatedState['current_mood']}');
          print('   Tool Usage Count: ${updatedState['tool_usage_count']}');
          print('   Chat Message Count: ${updatedState['chat_message_count']}');
          print('   Recent Stressors: ${updatedState['recent_stressors'].length}');
          print('───────────────────────────────────────────────────────\n');
          return updatedState;
        } else {
          print('⚠️  Server returned success=false');
          print('───────────────────────────────────────────────────────\n');
          return null;
        }
      } else {
        print('❌ Failed to update state. Status: ${response.statusCode}');
        print('   Response: ${response.body}');
        print('───────────────────────────────────────────────────────\n');
        return null;
      }
    } catch (e, stackTrace) {
      print('❌ Error updating user state: $e');
      print('   Stack Trace: $stackTrace');
      print('───────────────────────────────────────────────────────\n');
      return null;
    }
  }

  /// Check if server is healthy and configured
  Future<bool> checkServerHealth() async {
    try {
      final url = Uri.parse('$_baseUrl/api/health');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ Server health check passed');
        print('   Gemini configured: ${data['gemini_configured']}');
        print('   Firebase initialized: ${data['firebase_initialized']}');
        return data['status'] == 'healthy';
      } else {
        print('⚠️  Server health check failed: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Cannot reach server: $e');
      return false;
    }
  }

  /// Send chat message and get AI response
  ///
  /// This sends a message to the AI chatbot which:
  /// 1. Loads user's persona and chat history
  /// 2. Generates personalized response using Gemini 2.0 Flash
  /// 3. Saves both user message and AI response to Firebase
  /// 4. Updates live user state
  ///
  /// Parameters:
  /// - message: User's chat message
  /// - includeHistory: Whether to include previous chat context (default: true)
  ///
  /// Returns: Map containing:
  /// - success: bool
  /// - response: AI chatbot's reply
  /// - message: Status message
  /// - chat_history_saved: Whether messages were saved
  Future<Map<String, dynamic>?> sendChatMessage(
    String message, {
    bool includeHistory = true,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        print('❌ Cannot send chat: No user logged in');
        return null;
      }

      final url = Uri.parse('$_baseUrl/api/chat');

      print('💬 Sending chat message to AI...');

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'user_id': user.uid,
          'message': message,
          'include_history': includeHistory,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          print('✅ Chat response received');
          return {
            'success': true,
            'response': data['response'],
            'message': data['message'],
            'chat_history_saved': data['chat_history_saved'],
            'recommended_tools': data['recommended_tools'], // Add this line
          };
        } else {
          print('⚠️  Server returned success=false: ${data['message']}');
          return null;
        }
      } else {
        print('❌ Failed to send chat. Status: ${response.statusCode}');
        print('   Response: ${response.body}');
        return null;
      }
    } catch (e) {
      print('❌ Error sending chat message: $e');
      return null;
    }
  }

  /// Get persona generation statistics from server
  Future<Map<String, dynamic>?> getStats() async {
    try {
      final url = Uri.parse('$_baseUrl/api/stats');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return data['stats'];
        }
      }
    } catch (e) {
      print('❌ Error getting stats: $e');
    }
    return null;
  }

  /// Get chat history for a user from the server
  ///
  /// Retrieves all chat messages from the chat_history collection
  /// ordered by timestamp.
  ///
  /// Args:
  /// - userId: Firebase Auth user ID
  /// - limit: Maximum number of messages to retrieve (default: 20)
  ///
  /// Returns: Map containing:
  /// - success: Whether the request succeeded
  /// - user_id: The user ID
  /// - message_count: Number of messages retrieved
  /// - messages: List of message objects with role, content, timestamp, metadata
  /// - message: Status message
  Future<Map<String, dynamic>> getChatHistory({
    required String userId,
    int limit = 20,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/api/chat/history/$userId?limit=$limit');

      print('📜 Fetching chat history (limit: $limit)...');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          print('✅ Chat history retrieved: ${data['message_count']} messages');
          return {
            'success': true,
            'user_id': data['user_id'],
            'message_count': data['message_count'],
            'messages': data['messages'],
            'message': data['message'],
          };
        } else {
          print('⚠️  Server returned success=false');
          return {
            'success': false,
            'user_id': userId,
            'message_count': 0,
            'messages': [],
            'message': 'Failed to retrieve chat history',
          };
        }
      } else {
        print('❌ Failed to get chat history. Status: ${response.statusCode}');
        print('   Response: ${response.body}');
        return {
          'success': false,
          'user_id': userId,
          'message_count': 0,
          'messages': [],
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('❌ Error getting chat history: $e');
      return {
        'success': false,
        'user_id': userId,
        'message_count': 0,
        'messages': [],
        'message': 'Error: $e',
      };
    }
  }

  /// Get chat history for a user by specific date from the server
  ///
  /// Retrieves all chat messages from a specific date
  /// ordered by timestamp.
  ///
  /// Args:
  /// - userId: Firebase Auth user ID
  /// - date: Date in format YYYY-MM-DD (e.g., "2025-11-07")
  /// - limit: Maximum number of messages to retrieve (default: 20)
  ///
  /// Returns: Map containing:
  /// - success: Whether the request succeeded
  /// - user_id: The user ID
  /// - message_count: Number of messages retrieved
  /// - messages: List of message objects from that date
  /// - message: Status message
  Future<Map<String, dynamic>> getChatHistoryByDate({
    required String userId,
    required String date,
    int limit = 20,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl/api/chat/history/$userId/date?date=$date&limit=$limit');

      print('📜 Fetching chat history for date: $date (limit: $limit)...');

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true) {
          print('✅ Chat history retrieved: ${data['message_count']} messages for $date');
          return {
            'success': true,
            'user_id': data['user_id'],
            'message_count': data['message_count'],
            'messages': data['messages'],
            'message': data['message'],
          };
        } else {
          print('⚠️  Server returned success=false');
          return {
            'success': false,
            'user_id': userId,
            'message_count': 0,
            'messages': [],
            'message': 'Failed to retrieve chat history',
          };
        }
      } else {
        print('❌ Failed to get chat history by date. Status: ${response.statusCode}');
        print('   Response: ${response.body}');
        return {
          'success': false,
          'user_id': userId,
          'message_count': 0,
          'messages': [],
          'message': 'Server error: ${response.statusCode}',
        };
      }
    } catch (e) {
      print('❌ Error getting chat history by date: $e');
      return {
        'success': false,
        'user_id': userId,
        'message_count': 0,
        'messages': [],
        'message': 'Error: $e',
      };
    }
  }
}
