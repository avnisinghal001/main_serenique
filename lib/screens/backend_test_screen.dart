import 'package:flutter/material.dart';
import '../services/persona_service.dart';

/// Backend API Integration Test Screen
/// 
/// This screen tests all backend routes without any UI implementation.
/// Use this to verify that the Vercel backend is properly integrated.
class BackendTestScreen extends StatefulWidget {
  const BackendTestScreen({super.key});

  @override
  State<BackendTestScreen> createState() => _BackendTestScreenState();
}

class _BackendTestScreenState extends State<BackendTestScreen> {
  final PersonaService _personaService = PersonaService();
  final TextEditingController _outputController = TextEditingController();
  bool _isLoading = false;

  void _log(String message) {
    setState(() {
      _outputController.text += '$message\n';
    });
    // Scroll to bottom
    Future.delayed(const Duration(milliseconds: 100), () {
      _outputController.selection = TextSelection.fromPosition(
        TextPosition(offset: _outputController.text.length),
      );
    });
  }

  Future<void> _testHealthCheck() async {
    setState(() => _isLoading = true);
    _log('🔍 Testing health check...');
    
    try {
      final isHealthy = await _personaService.checkServerHealth();
      if (isHealthy) {
        _log('✅ Server is healthy and running!');
      } else {
        _log('❌ Server health check failed');
      }
    } catch (e) {
      _log('❌ Error: $e');
    }
    
    setState(() => _isLoading = false);
  }

  Future<void> _testGeneratePersona() async {
    setState(() => _isLoading = true);
    _log('🔍 Testing persona generation...');
    
    try {
      // Sample quiz data
      final quizData = {
        1: 'a',
        2: 'b',
        3: 'c',
        4: 'd',
        5: 'a',
        6: 'b',
        7: 'c',
        8: 'a',
        9: 'c',
        10: 'a',
      };
      
      final persona = await _personaService.generatePersona(quizData);
      
      if (persona != null) {
        _log('✅ Persona generated successfully!');
        _log('   User ID: ${persona['user_id']}');
        _log('   Communication Style: ${persona['personality_profile']['communication_style']}');
        _log('   Primary Stressor: ${persona['personality_profile']['primary_stressor']}');
        _log('   Stress Level: ${persona['personality_profile']['stress_level']}');
        _log('   Current Mood: ${persona['live_user_state']['current_mood']}');
      } else {
        _log('❌ Failed to generate persona');
      }
    } catch (e) {
      _log('❌ Error: $e');
    }
    
    setState(() => _isLoading = false);
  }

  Future<void> _testGetPersona() async {
    setState(() => _isLoading = true);
    _log('🔍 Testing get persona...');
    
    try {
      final persona = await _personaService.getPersona();
      
      if (persona != null) {
        _log('✅ Persona retrieved successfully!');
        _log('   User ID: ${persona['user_id']}');
        _log('   Communication Style: ${persona['personality_profile']['communication_style']}');
        _log('   Current Mood: ${persona['live_user_state']['current_mood']}');
      } else {
        _log('❌ No persona found (generate one first)');
      }
    } catch (e) {
      _log('❌ Error: $e');
    }
    
    setState(() => _isLoading = false);
  }

  Future<void> _testUpdateState() async {
    setState(() => _isLoading = true);
    _log('🔍 Testing state update...');
    
    try {
      final action = {
        'type': 'stressor_added',
        'stressor': 'Got scolded by teacher in class',
      };
      
      final updatedState = await _personaService.updateUserState(action);
      
      if (updatedState != null) {
        _log('✅ State updated successfully!');
        _log('   Current Mood: ${updatedState['current_mood']}');
        _log('   Recent Stressors: ${updatedState['recent_stressors']}');
      } else {
        _log('❌ Failed to update state');
      }
    } catch (e) {
      _log('❌ Error: $e');
    }
    
    setState(() => _isLoading = false);
  }

  Future<void> _testChat() async {
    setState(() => _isLoading = true);
    _log('🔍 Testing chat...');
    
    try {
      final chatResponse = await _personaService.sendChatMessage(
        'Hi, I am feeling stressed about my exams',
        includeHistory: true,
      );
      
      if (chatResponse != null && chatResponse['success'] == true) {
        _log('✅ Chat response received!');
        _log('   AI Response: ${chatResponse['response']}');
        _log('   History Saved: ${chatResponse['chat_history_saved']}');
      } else {
        _log('❌ Failed to get chat response');
      }
    } catch (e) {
      _log('❌ Error: $e');
    }
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backend Integration Test'),
        backgroundColor: Colors.teal,
      ),
      body: Column(
        children: [
          // Output console
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.teal),
              ),
              child: TextField(
                controller: _outputController,
                maxLines: null,
                readOnly: true,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'monospace',
                  fontSize: 12,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: 'Test output will appear here...',
                  hintStyle: TextStyle(color: Colors.grey),
                ),
              ),
            ),
          ),
          
          // Test buttons
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _testHealthCheck,
                        icon: const Icon(Icons.health_and_safety),
                        label: const Text('Health Check'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _testGeneratePersona,
                        icon: const Icon(Icons.psychology),
                        label: const Text('Generate Persona'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _testGetPersona,
                        icon: const Icon(Icons.person),
                        label: const Text('Get Persona'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _testUpdateState,
                        icon: const Icon(Icons.update),
                        label: const Text('Update State'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _testChat,
                    icon: const Icon(Icons.chat),
                    label: const Text('Test Chat'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _outputController.clear();
                      });
                    },
                    icon: const Icon(Icons.clear),
                    label: const Text('Clear Output'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                  ),
                ),
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _outputController.dispose();
    super.dispose();
  }
}
