import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../utils/app_colors.dart';
import '../services/persona_service.dart';
import 'breathing_exercises_screen.dart';
import 'body_relaxation_screen.dart';
import 'grounding_techniques_screen.dart';
import 'mindfulness_meditation_screen.dart';

/// Serebot Chat Screen - AI Mental Wellness Chatbot
///
/// Features:
/// - Personalized AI conversations
/// - Chat history
/// - Calming UI design
/// - Context-aware responses
class SerebotChatScreen extends StatefulWidget {
  const SerebotChatScreen({super.key});

  @override
  State<SerebotChatScreen> createState() => _SerebotChatScreenState();
}

class _SerebotChatScreenState extends State<SerebotChatScreen>
    with TickerProviderStateMixin {
  final PersonaService _personaService = PersonaService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  final FocusNode _focusNode = FocusNode();
  bool _isTyping = false;
  bool _isSidebarOpen = false;
  String? _currentChatId;
  List<SavedChat> _savedChats = [];

  // Pagination state
  bool _isLoadingMore = false;
  bool _hasMoreMessages = true;
  int _currentOffset = 0;
  final int _messagesPerPage = 20;

  // Track if viewing a saved chat (for pagination with date filter)
  String? _viewingSavedChatDate;

  // Track saved chat state
  bool _isChatSaved = false;
  int _savedMessageCount = 0;

  // Track if message has valid content (not just spaces/special chars)
  bool _hasValidInput = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Pulse animation for Serebot avatar
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Add scroll listener for pagination
    _scrollController.addListener(_onScroll);

    // Add listener to validate message input
    _messageController.addListener(_validateInput);

    // Load initial chat history from API
    _loadChatHistoryFromAPI();
    _loadSavedChats();
    _checkIfChatIsSaved();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _pulseController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // Handle back button press with custom logic
  Future<void> _handleBackPress() async {
    // If viewing a saved chat, go back to current/live chat
    if (_viewingSavedChatDate != null) {
      setState(() {
        _isLoadingMore = true;
        _currentOffset = 0;
        _hasMoreMessages = true;
        _messages.clear();
        _viewingSavedChatDate = null; // Clear saved chat date
      });

      // Load current chat history
      await _loadChatHistoryFromAPI(isInitialLoad: true);

      // Scroll to bottom to show latest messages
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
    } else {
      // If viewing live chat, navigate back to toolkit section
      Navigator.pop(context);
    }
  }

  // Format saved chat date for display
  String _formatSavedChatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final chatDate = DateTime(date.year, date.month, date.day);

      if (chatDate == today) {
        return 'Today';
      } else if (chatDate == yesterday) {
        return 'Yesterday';
      } else {
        // Format as "Nov 7, 2025"
        final months = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        return '${months[date.month - 1]} ${date.day}, ${date.year}';
      }
    } catch (e) {
      return dateString;
    }
  }

  // Get display name for tool
  String _getToolDisplayName(String toolKey) {
    const toolNames = {
      'diaphragmatic_breathing': 'Diaphragmatic Breathing',
      'box_breathing': 'Box Breathing',
      'four_seven_eight_breathing': '4-7-8 Breathing',
      'pursed_lip_breathing': 'Pursed Lip Breathing',
      'body_mapping': 'Body Mapping',
      'wave_breathing': 'Wave Breathing',
      'self_hug': 'Self Hug',
      'five_four_three_two_one': '5-4-3-2-1 Grounding',
      'texture_focus': 'Texture Focus',
      'mental_grounding': 'Mental Grounding',
      'body_scan_meditation': 'Body Scan Meditation',
      'mindful_walking': 'Mindful Walking',
      'mindful_eating': 'Mindful Eating',
    };
    return toolNames[toolKey] ?? toolKey;
  }

  // Get icon for tool
  IconData _getToolIcon(String toolKey) {
    if (toolKey.contains('breathing')) {
      return Icons.air_rounded;
    } else if (toolKey.contains('body') ||
        toolKey == 'wave_breathing' ||
        toolKey == 'self_hug') {
      return Icons.self_improvement_rounded;
    } else if (toolKey.contains('grounding') ||
        toolKey == 'five_four_three_two_one' ||
        toolKey == 'texture_focus') {
      return Icons.spa_rounded;
    } else if (toolKey.contains('meditation') || toolKey.contains('mindful')) {
      return Icons.emoji_nature_rounded;
    }
    return Icons.favorite_rounded;
  }

  // Navigate to tool screen
  void _navigateToTool(String toolKey) {
    Widget? targetScreen;

    // Breathing exercises (index mapping)
    if (toolKey == 'diaphragmatic_breathing') {
      targetScreen = const BreathingExercisesScreen(initialExerciseIndex: 0);
    } else if (toolKey == 'box_breathing') {
      targetScreen = const BreathingExercisesScreen(initialExerciseIndex: 1);
    } else if (toolKey == 'four_seven_eight_breathing') {
      targetScreen = const BreathingExercisesScreen(initialExerciseIndex: 2);
    } else if (toolKey == 'pursed_lip_breathing') {
      targetScreen = const BreathingExercisesScreen(initialExerciseIndex: 3);
    }
    // Body relaxation (index mapping)
    else if (toolKey == 'body_mapping') {
      targetScreen = const BodyRelaxationScreen(initialToolIndex: 0);
    } else if (toolKey == 'wave_breathing') {
      targetScreen = const BodyRelaxationScreen(initialToolIndex: 1);
    } else if (toolKey == 'self_hug') {
      targetScreen = const BodyRelaxationScreen(initialToolIndex: 2);
    }
    // Grounding techniques (index mapping)
    else if (toolKey == 'five_four_three_two_one') {
      targetScreen = const GroundingTechniquesScreen(initialExerciseIndex: 0);
    } else if (toolKey == 'texture_focus') {
      targetScreen = const GroundingTechniquesScreen(initialExerciseIndex: 1);
    } else if (toolKey == 'mental_grounding') {
      targetScreen = const GroundingTechniquesScreen(initialExerciseIndex: 2);
    }
    // Mindfulness meditation (index mapping)
    else if (toolKey == 'body_scan_meditation') {
      targetScreen = const MindfulnessMeditationScreen(initialModuleIndex: 0);
    } else if (toolKey == 'mindful_walking') {
      targetScreen = const MindfulnessMeditationScreen(initialModuleIndex: 1);
    } else if (toolKey == 'mindful_eating') {
      targetScreen = const MindfulnessMeditationScreen(initialModuleIndex: 2);
    }

    if (targetScreen != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => targetScreen!),
      );
    }
  }

  // Get filtered recommended tools (score >= 95)
  List<MapEntry<String, dynamic>> _getHighPriorityTools(
    Map<String, dynamic>? tools,
  ) {
    if (tools == null) return [];

    return tools.entries.where((entry) {
      final score = entry.value;
      if (score is num) {
        return score >= 95;
      }
      return false;
    }).toList()..sort(
      (a, b) => (b.value as num).compareTo(a.value as num),
    ); // Sort by score descending
  }

  void _onScroll() {
    // Check if user scrolled to top (or near top)
    if (_scrollController.position.pixels <= 100 &&
        !_isLoadingMore &&
        _hasMoreMessages) {
      _loadMoreMessages();
    }
  }

  Future<void> _loadChatHistoryFromAPI({bool isInitialLoad = true}) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      if (isInitialLoad) {
        setState(() {
          _isLoadingMore = true;
          _currentOffset = 0;
          _hasMoreMessages = true;
          _viewingSavedChatDate =
              null; // Clear saved chat date - viewing live chat
        });
      }

      // Get today's date in IST (India Standard Time = UTC+5:30)
      final today = DateTime.now().toUtc().add(
        const Duration(hours: 5, minutes: 30),
      );
      final todayDateString = DateFormat('yyyy-MM-dd').format(today);

      // Call API endpoint to get chat history by date (today's date)
      final response = await _personaService.getChatHistoryByDate(
        userId: userId,
        date: todayDateString,
        limit: _messagesPerPage,
      );

      if (response['success'] == true) {
        final messages = response['messages'] as List;

        List<ChatMessage> loadedMessages = [];
        for (var msgData in messages) {
          loadedMessages.add(
            ChatMessage(
              text: msgData['content'] ?? '',
              isUser: msgData['role'] == 'user',
              timestamp: DateTime.parse(msgData['timestamp']),
              recommendedTools:
                  msgData['recommended_tools'] as Map<String, dynamic>?,
            ),
          );
        }

        // API returns newest first, reverse to show oldest at top, newest at bottom
        loadedMessages = loadedMessages.reversed.toList();

        setState(() {
          _messages.clear();
          _messages.addAll(loadedMessages);
          _currentOffset = messages.length;
          _hasMoreMessages = messages.length >= _messagesPerPage;
          _isLoadingMore = false;

          // Add welcome message if no history
          if (_messages.isEmpty) {
            _messages.add(
              ChatMessage(
                text:
                    "Hi! I'm Serebot, your mental wellness companion. I'm here to listen, support, and help you through whatever you're feeling. How are you doing today?",
                isUser: false,
                timestamp: DateTime.now(),
              ),
            );
          }
        });

        // Scroll to bottom after messages are loaded and UI is built
        if (isInitialLoad) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollToBottom();
          });
        }
      }
    } catch (e) {
      print('Error loading chat history from API: $e');
      setState(() {
        _isLoadingMore = false;
        if (_messages.isEmpty) {
          _messages.add(
            ChatMessage(
              text:
                  "Hi! I'm Serebot, your mental wellness companion. I'm here to listen, support, and help you through whatever you're feeling. How are you doing today?",
              isUser: false,
              timestamp: DateTime.now(),
            ),
          );
        }
      });
    }
  }

  Future<void> _loadMoreMessages() async {
    if (_isLoadingMore || !_hasMoreMessages) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      // Check if we're viewing a saved chat (specific date) or live chat (today)
      if (_viewingSavedChatDate != null) {
        // Loading more messages for a saved chat (specific date)
        await _loadMoreSavedChatMessages(userId, _viewingSavedChatDate!);
      } else {
        // Loading more messages for today's live chat
        await _loadMoreLiveChatMessages(userId);
      }
    } catch (e) {
      print('Error loading more messages: $e');
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  Future<void> _loadMoreLiveChatMessages(String userId) async {
    // Get total messages needed (current + next page)
    final totalLimit = _currentOffset + _messagesPerPage;

    // Get today's date in IST (India Standard Time = UTC+5:30)
    final today = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    final todayDateString = DateFormat('yyyy-MM-dd').format(today);

    // Call API endpoint to get more messages for today's date
    final response = await _personaService.getChatHistoryByDate(
      userId: userId,
      date: todayDateString,
      limit: totalLimit,
    );

    if (response['success'] == true) {
      final messages = response['messages'] as List;

      List<ChatMessage> allMessages = [];
      for (var msgData in messages) {
        allMessages.add(
          ChatMessage(
            text: msgData['content'] ?? '',
            isUser: msgData['role'] == 'user',
            timestamp: DateTime.parse(msgData['timestamp']),
            recommendedTools:
                msgData['recommended_tools'] as Map<String, dynamic>?,
          ),
        );
      }

      // API returns newest first, reverse to show oldest at top, newest at bottom
      allMessages = allMessages.reversed.toList();

      // Save current scroll position
      final currentScrollPosition = _scrollController.position.pixels;

      setState(() {
        _messages.clear();
        _messages.addAll(allMessages);
        _currentOffset = messages.length;
        _hasMoreMessages = messages.length >= totalLimit;
        _isLoadingMore = false;
      });

      // Restore scroll position (approximately)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(currentScrollPosition);
        }
      });
    }
  }

  Future<void> _loadMoreSavedChatMessages(
    String userId,
    String dateString,
  ) async {
    // Get total messages needed (current + next page)
    final totalLimit = _currentOffset + _messagesPerPage;

    // Call API endpoint to get more messages for this date
    final response = await _personaService.getChatHistoryByDate(
      userId: userId,
      date: dateString,
      limit: totalLimit,
    );

    if (response['success'] == true) {
      final messages = response['messages'] as List;

      List<ChatMessage> allMessages = [];
      for (var msgData in messages) {
        allMessages.add(
          ChatMessage(
            text: msgData['content'] ?? '',
            isUser: msgData['role'] == 'user',
            timestamp: DateTime.parse(msgData['timestamp']),
            recommendedTools:
                msgData['recommended_tools'] as Map<String, dynamic>?,
          ),
        );
      }

      // API returns newest first, reverse to show oldest at top, newest at bottom
      allMessages = allMessages.reversed.toList();

      // Save current scroll position
      final currentScrollPosition = _scrollController.position.pixels;

      setState(() {
        _messages.clear();
        _messages.addAll(allMessages);
        _currentOffset = messages.length;
        _hasMoreMessages = messages.length >= totalLimit;
        _isLoadingMore = false;
      });

      // Restore scroll position (approximately)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.jumpTo(currentScrollPosition);
        }
      });
    }
  }

  Future<void> _loadSavedChats() async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('saved_chats')
          .orderBy('saved_at', descending: true)
          .get();

      setState(() {
        _savedChats = snapshot.docs.map((doc) {
          final data = doc.data();
          return SavedChat(
            id: doc.id,
            date: data['date'] ?? '',
            savedAt: DateTime.parse(data['saved_at']),
            messageCount: data['message_count'] ?? 0,
          );
        }).toList();
      });

      // Check if today's chat is saved after loading saved chats
      _checkIfChatIsSaved();
    } catch (e) {
      print('Error loading saved chats: $e');
    }
  }

  // Check if today's chat is already saved
  Future<void> _checkIfChatIsSaved() async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      // Get today's date in IST (India Standard Time = UTC+5:30)
      final today = DateTime.now().toUtc().add(
        const Duration(hours: 5, minutes: 30),
      );
      final todayDateString = DateFormat('yyyy-MM-dd').format(today);

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('saved_chats')
          .doc(todayDateString)
          .get();

      if (doc.exists) {
        final data = doc.data();
        setState(() {
          _isChatSaved = true;
          _savedMessageCount = data?['message_count'] ?? 0;
        });
      } else {
        setState(() {
          _isChatSaved = false;
          _savedMessageCount = 0;
        });
      }
    } catch (e) {
      print('Error checking if chat is saved: $e');
    }
  }

  // Determine save icon state
  IconData _getSaveIcon() {
    if (!_isChatSaved) {
      return Icons.bookmark_border_rounded; // Not saved
    } else if (_savedMessageCount < _messages.length) {
      return Icons.bookmark_add_rounded; // Partially saved (new messages)
    } else {
      return Icons.bookmark_rounded; // Fully saved
    }
  }

  // Determine save icon color
  Color _getSaveIconColor() {
    if (!_isChatSaved) {
      return AppColors.serenityBlue70; // Not saved - normal color
    } else if (_savedMessageCount < _messages.length) {
      return AppColors.empathyOrange60; // Partially saved - orange
    } else {
      return AppColors.serenityBlue60; // Fully saved - filled blue
    }
  }

  // Show save confirmation dialog
  Future<void> _showSaveDialog() async {
    // Get today's date in IST (India Standard Time = UTC+5:30)
    final today = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    final todayDateString = DateFormat('yyyy-MM-dd').format(today);

    // Check current save status
    final isOverwrite = _isChatSaved && _savedMessageCount < _messages.length;

    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.serenityBlue50,
                      AppColors.serenityBlue70,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isOverwrite
                      ? Icons.bookmark_add_rounded
                      : Icons.bookmark_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  isOverwrite ? 'Update Saved Chat?' : 'Save Chat?',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.serenityBlue90,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isOverwrite
                    ? 'You have ${_messages.length - _savedMessageCount} new message(s) since last save.'
                    : 'Save this chat for later access?',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.serenityBlue80,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.serenityBlue10,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.serenityBlue30,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: AppColors.serenityBlue60,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Date: ${_formatSavedChatDate(todayDateString)}',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.serenityBlue90,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.message_rounded,
                          size: 18,
                          color: AppColors.serenityBlue60,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Messages: ${_messages.length}',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.serenityBlue90,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.serenityBlue60,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.serenityBlue60,
                foregroundColor: Colors.white,
                elevation: 2,
                shadowColor: AppColors.serenityBlue60.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(
                isOverwrite ? 'Update' : 'Save',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (result == true) {
      await _saveCurrentChat();
    }
  }

  // Show delete confirmation dialog for current day's chat
  Future<void> _showDeleteDialog() async {
    // Get today's date in IST (India Standard Time = UTC+5:30)
    final today = DateTime.now().toUtc().add(
      const Duration(hours: 5, minutes: 30),
    );
    final todayDateString = DateFormat('yyyy-MM-dd').format(today);

    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.empathyOrange10,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.empathyOrange40,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.bookmark_remove_rounded,
                  color: AppColors.empathyOrange70,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Unsave Chat?',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.serenityBlue90,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This will remove today\'s chat from your saved collection. The messages will remain in your chat history.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.serenityBlue80,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.empathyOrange10,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.empathyOrange30,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 20,
                      color: AppColors.empathyOrange70,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This action cannot be undone',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.empathyOrange80,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.serenityBlue60,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.empathyOrange70,
                foregroundColor: Colors.white,
                elevation: 2,
                shadowColor: AppColors.empathyOrange70.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(
                'Unsave',
                style: GoogleFonts.urbanist(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (result == true) {
      await _deleteCurrentChat(todayDateString);
    }
  }

  // Show delete confirmation dialog for saved chat items in sidebar
  Future<void> _showDeleteSavedChatDialog(String dateString) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.empathyOrange10,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.empathyOrange40,
                    width: 1.5,
                  ),
                ),
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.empathyOrange70,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Delete Saved Chat?',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.serenityBlue90,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'This will permanently remove "${_formatSavedChatDate(dateString)}" from your saved collection.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.serenityBlue80,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'The messages will remain in your chat history.',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.serenityBlue60,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.empathyOrange10,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.empathyOrange30,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 20,
                      color: AppColors.empathyOrange70,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This action is irreversible',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.empathyOrange80,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.serenityBlue60,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.empathyOrange70,
                foregroundColor: Colors.white,
                elevation: 2,
                shadowColor: AppColors.empathyOrange70.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: Text(
                'Delete',
                style: GoogleFonts.urbanist(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (result == true) {
      await _deleteSavedChat(dateString);
    }
  }

  Future<void> _saveCurrentChat() async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      // Get today's date in IST (India Standard Time = UTC+5:30)
      final today = DateTime.now().toUtc().add(
        const Duration(hours: 5, minutes: 30),
      );
      final todayDateString = DateFormat('yyyy-MM-dd').format(today);

      // Check if there are any messages from today
      if (_messages.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('No messages to save'),
            backgroundColor: AppColors.empathyOrange60,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      // Save metadata about this saved chat (just the date reference)
      // The actual messages are already in chat_history collection
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('saved_chats')
          .doc(todayDateString)
          .set(
            {
              'date': todayDateString,
              'saved_at': DateTime.now()
                  .toUtc()
                  .add(const Duration(hours: 5, minutes: 30))
                  .toIso8601String(),
              'message_count':
                  _messages.length, // Current count of messages shown
            },
            SetOptions(merge: true),
          ); // merge: true updates if exists, creates if not

      // Update local state
      setState(() {
        _isChatSaved = true;
        _savedMessageCount = _messages.length;
      });

      await _loadSavedChats();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _savedMessageCount < _messages.length
                ? 'Chat updated!'
                : 'Chat saved!',
          ),
          backgroundColor: AppColors.serenityBlue60,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      print('Error saving chat: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Failed to save chat'),
          backgroundColor: AppColors.empathyOrange70,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // Delete saved chat (for current day's chat from main screen)
  Future<void> _deleteCurrentChat(String dateString) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      // Delete from Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('saved_chats')
          .doc(dateString)
          .delete();

      // Update local state
      setState(() {
        _isChatSaved = false;
        _savedMessageCount = 0;
      });

      await _loadSavedChats();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Chat unsaved successfully'),
            backgroundColor: AppColors.serenityBlue60,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      print('Error deleting current chat: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to unsave chat'),
            backgroundColor: AppColors.empathyOrange70,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  // Delete saved chat (for saved chat items in sidebar)
  Future<void> _deleteSavedChat(String dateString) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      // Delete from Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('saved_chats')
          .doc(dateString)
          .delete();

      // Check if we're viewing the deleted chat
      // Get today's date in IST (India Standard Time = UTC+5:30)
      final today = DateTime.now().toUtc().add(
        const Duration(hours: 5, minutes: 30),
      );
      final todayDateString = DateFormat('yyyy-MM-dd').format(today);

      if (dateString == todayDateString) {
        // If deleted chat is today's chat, update state
        setState(() {
          _isChatSaved = false;
          _savedMessageCount = 0;
        });
      }

      await _loadSavedChats();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Saved chat deleted successfully'),
            backgroundColor: AppColors.serenityBlue60,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      print('Error deleting saved chat: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to delete saved chat'),
            backgroundColor: AppColors.empathyOrange70,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _loadSavedChat(String dateString) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return;

      // Reset pagination state for saved chat
      setState(() {
        _isLoadingMore = true;
        _currentOffset = 0;
        _hasMoreMessages = true;
        _messages.clear();
        _viewingSavedChatDate =
            dateString; // Track that we're viewing a saved chat
      });

      // Call API endpoint to get messages for this specific date
      final response = await _personaService.getChatHistoryByDate(
        userId: userId,
        date: dateString,
        limit: _messagesPerPage,
      );

      if (response['success'] == true) {
        final messages = response['messages'] as List;

        List<ChatMessage> dateMessages = [];
        for (var msgData in messages) {
          dateMessages.add(
            ChatMessage(
              text: msgData['content'] ?? '',
              isUser: msgData['role'] == 'user',
              timestamp: DateTime.parse(msgData['timestamp']),
              recommendedTools:
                  msgData['recommended_tools'] as Map<String, dynamic>?,
            ),
          );
        }

        // API returns newest first, reverse to show oldest at top, newest at bottom
        dateMessages = dateMessages.reversed.toList();

        setState(() {
          _messages.addAll(dateMessages);
          _currentOffset = dateMessages.length;
          _hasMoreMessages = dateMessages.length >= _messagesPerPage;
          _isLoadingMore = false;
        });

        // Close sidebar and scroll to bottom
        setState(() {
          _isSidebarOpen = false;
        });

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToBottom();
        });
      }
    } catch (e) {
      print('Error loading saved chat: $e');
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  void _addMessage(ChatMessage message) {
    setState(() {
      _messages.add(message);
      // Update save status icon when new messages are added
      // (will show yellow/orange if saved message count is less than current count)
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  // Validate message input (must contain at least one letter or number)
  void _validateInput() {
    final text = _messageController.text.trim();
    // Check if the text contains at least one letter or number
    final hasValidContent = RegExp(r'[a-zA-Z0-9]').hasMatch(text);

    setState(() {
      _hasValidInput = hasValidContent;
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    // Add user message
    _addMessage(
      ChatMessage(text: text, isUser: true, timestamp: DateTime.now()),
    );
    _messageController.clear();

    // Show typing indicator
    setState(() {
      _isTyping = true;
    });

    try {
      // Send message to backend
      final response = await _personaService.sendChatMessage(
        text,
        includeHistory: true,
      );

      setState(() {
        _isTyping = false;
      });

      if (response != null && response['success'] == true) {
        // Add bot response with recommended tools
        _addMessage(
          ChatMessage(
            text: response['response'],
            isUser: false,
            timestamp: DateTime.now(),
            recommendedTools:
                response['recommended_tools'] as Map<String, dynamic>?,
          ),
        );
      } else {
        // Error message
        _addMessage(
          ChatMessage(
            text:
                "I'm having trouble connecting right now. Please try again in a moment.",
            isUser: false,
            timestamp: DateTime.now(),
            isError: true,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isTyping = false;
      });
      _addMessage(
        ChatMessage(
          text:
              "I'm having trouble connecting right now. Please try again in a moment.",
          isUser: false,
          timestamp: DateTime.now(),
          isError: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Prevent default back behavior
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          await _handleBackPress();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.serenityBlue10,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
              border: Border(
                bottom: BorderSide(color: AppColors.serenityBlue20, width: 1.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.serenityBlue30.withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: IconButton(
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.serenityBlue70,
                    size: 20,
                  ),
                  onPressed: _handleBackPress,
                ),
              ),
              title: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    // Serebot avatar using SVG
                    ScaleTransition(
                      scale: _pulseAnimation,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppColors.serenityBlue40,
                              AppColors.serenityBlue60,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          // boxShadow: [
                          //   BoxShadow(
                          //     color: AppColors.serenityBlue60.withOpacity(0.3),
                          //     blurRadius: 12,
                          //     spreadRadius: 1,
                          //     offset: const Offset(0, 4),
                          //   ),
                          // ],
                        ),
                        child: Icon(
                          Icons.smart_toy_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Serebot',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.serenityBlue90,
                            ),
                          ),
                          Text(
                            _viewingSavedChatDate != null
                                ? 'Viewing saved chat - ${_formatSavedChatDate(_viewingSavedChatDate!)}'
                                : 'Your AI wellness companion',
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                              color: AppColors.serenityBlue60,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                // Save chat button - only show when viewing current chat
                if (_viewingSavedChatDate == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: IconButton(
                      icon: Icon(
                        _getSaveIcon(),
                        color: _getSaveIconColor(),
                        size: 24,
                      ),
                      onPressed: () {
                        if (_isChatSaved) {
                          // If already saved and has new messages, show update dialog
                          if (_savedMessageCount < _messages.length) {
                            _showSaveDialog();
                          } else {
                            // If fully saved, do nothing on tap (long press for delete)
                            // Or optionally show a message
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text(
                                  'Chat already saved. Long press to unsave.',
                                ),
                                backgroundColor: AppColors.serenityBlue60,
                                behavior: SnackBarBehavior.floating,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        } else {
                          // If not saved, show save dialog
                          _showSaveDialog();
                        }
                      },
                      onLongPress: () {
                        // Long press to unsave chat
                        if (_isChatSaved) {
                          _showDeleteDialog();
                        }
                      },
                      tooltip: _isChatSaved
                          ? (_savedMessageCount < _messages.length
                                ? 'Update saved chat'
                                : 'Chat saved (long press to unsave)')
                          : 'Save chat',
                    ),
                  ),
                // Menu button for saved chats
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: IconButton(
                    icon: Icon(
                      Icons.menu_rounded,
                      color: AppColors.serenityBlue70,
                      size: 24,
                    ),
                    onPressed: () {
                      setState(() {
                        _isSidebarOpen = !_isSidebarOpen;
                      });
                    },
                    tooltip: 'Saved chats',
                  ),
                ),
              ],
            ),
          ),
        ),
        body: Stack(
          children: [
            Column(
              children: [
                // Chat messages
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount:
                        _messages.length +
                        (_isTyping ? 1 : 0) +
                        (_isLoadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      // Show loading indicator at the top
                      if (_isLoadingMore && index == 0) {
                        return _buildLoadingIndicator();
                      }

                      // Adjust index if loading indicator is shown
                      final messageIndex = _isLoadingMore ? index - 1 : index;

                      if (_isTyping && messageIndex == _messages.length) {
                        return _buildTypingIndicator();
                      }
                      return _buildMessageBubble(_messages[messageIndex]);
                    },
                  ),
                ),

                // Input area - only show when viewing current/live chat
                if (_viewingSavedChatDate == null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      border: Border(
                        top: BorderSide(
                          color: AppColors.serenityBlue20,
                          width: 1.5,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.serenityBlue30.withOpacity(0.15),
                          blurRadius: 16,
                          offset: const Offset(0, -6),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppColors.serenityBlue10,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: AppColors.serenityBlue30,
                                width: 1.5,
                              ),
                            ),
                            child: RawKeyboardListener(
                              focusNode: FocusNode(),
                              onKey: (RawKeyEvent event) {
                                if (event is RawKeyDownEvent) {
                                  // Check if Enter key is pressed
                                  if (event.logicalKey ==
                                      LogicalKeyboardKey.enter) {
                                    // Check if Shift is NOT pressed
                                    if (!event.isShiftPressed) {
                                      // Get current text before TextField processes the enter
                                      final currentText =
                                          _messageController.text;

                                      // Send message immediately
                                      _sendMessage();

                                      // Schedule removal of any newline that TextField might add
                                      Future.microtask(() {
                                        if (_messageController.text !=
                                            currentText) {
                                          // TextField added a newline, remove it
                                          _messageController.clear();
                                        }
                                      });
                                    }
                                    // If Shift is pressed, allow default newline behavior
                                  }
                                }
                              },
                              child: TextField(
                                controller: _messageController,
                                focusNode: _focusNode,
                                onChanged: (value) => _validateInput(),
                                decoration: InputDecoration(
                                  hintText: 'Type to start chatting...',
                                  hintStyle: GoogleFonts.urbanist(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.serenityBlue50,
                                  ),
                                  border: InputBorder.none,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 14,
                                  ),
                                ),
                                style: GoogleFonts.urbanist(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.serenityBlue90,
                                ),
                                maxLines: null,
                                textCapitalization:
                                    TextCapitalization.sentences,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: _hasValidInput ? _sendMessage : null,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: _hasValidInput
                                  ? LinearGradient(
                                      colors: [
                                        AppColors.serenityBlue50,
                                        AppColors.serenityBlue70,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    )
                                  : null,
                              color: _hasValidInput
                                  ? null
                                  : AppColors.serenityBlue30,
                              shape: BoxShape.circle,
                              boxShadow: _hasValidInput
                                  ? [
                                      BoxShadow(
                                        color: AppColors.serenityBlue60
                                            .withOpacity(0.4),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),

            // Sidebar for saved chats
            if (_isSidebarOpen)
              Positioned(right: 0, top: 0, bottom: 0, child: _buildSidebar()),
          ],
        ),
      ), // Close PopScope
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.serenityBlue30.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(-4, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.serenityBlue50, AppColors.serenityBlue70],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Saved Chats',
                  style: GoogleFonts.urbanist(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                  onPressed: () {
                    setState(() {
                      _isSidebarOpen = false;
                    });
                  },
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ),

          // Saved chats list
          Expanded(
            child: _savedChats.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.serenityBlue10,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.bookmark_border_rounded,
                            size: 48,
                            color: AppColors.serenityBlue50,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No saved chats yet',
                          style: GoogleFonts.urbanist(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.serenityBlue60,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _savedChats.length,
                    itemBuilder: (context, index) {
                      final chat = _savedChats[index];
                      return _buildSavedChatTile(chat);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSavedChatTile(SavedChat chat) {
    final isSelected = _currentChatId == chat.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.serenityBlue10 : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected
              ? AppColors.serenityBlue50
              : AppColors.serenityBlue20,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: () => _loadSavedChat(chat.id),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.bookmark_rounded,
                    size: 18,
                    color: AppColors.serenityBlue60,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _formatDate(chat.date),
                      style: GoogleFonts.urbanist(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.serenityBlue90,
                      ),
                    ),
                  ),
                  // Three-dot menu button
                  PopupMenuButton<String>(
                    icon: Icon(
                      Icons.more_vert_rounded,
                      size: 20,
                      color: AppColors.serenityBlue60,
                    ),
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (value) {
                      if (value == 'delete') {
                        _showDeleteSavedChatDialog(chat.id);
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: AppColors.empathyOrange70,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Delete',
                              style: GoogleFonts.urbanist(
                                fontSize: 14,
                                color: Colors.red[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '${chat.messageCount} messages',
                style: GoogleFonts.urbanist(
                  fontSize: 12,
                  color: AppColors.darkGreen.withOpacity(0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      final dateOnly = DateTime(date.year, date.month, date.day);

      if (dateOnly == today) {
        return 'Today';
      } else if (dateOnly == yesterday) {
        return 'Yesterday';
      } else {
        return DateFormat('MMM d, yyyy').format(date);
      }
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildMessageBubble(ChatMessage message) {
    // Find if this is the last bot message
    final isLastBotMessage =
        !message.isUser &&
        _messages.lastWhere((m) => !m.isUser, orElse: () => message) == message;

    final highPriorityTools = !message.isUser && isLastBotMessage
        ? _getHighPriorityTools(message.recommendedTools)
        : <MapEntry<String, dynamic>>[];

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: message.isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            // Serebot avatar for bot messages
            Container(
              width: 36,
              height: 36,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.serenityBlue40, AppColors.serenityBlue60],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.serenityBlue50.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Icon(
                Icons.smart_toy_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],

          // Message bubble with optional tool buttons
          Flexible(
            child: Column(
              crossAxisAlignment: message.isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                // Message bubble
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    gradient: message.isUser
                        ? LinearGradient(
                            colors: [
                              AppColors.serenityBlue50,
                              AppColors.serenityBlue70,
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          )
                        : null,
                    color: message.isUser
                        ? null
                        : message.isError
                        ? AppColors.empathyOrange10
                        : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(20),
                      topRight: const Radius.circular(20),
                      bottomLeft: Radius.circular(message.isUser ? 20 : 6),
                      bottomRight: Radius.circular(message.isUser ? 6 : 20),
                    ),
                    border: !message.isUser
                        ? Border.all(
                            color: AppColors.serenityBlue20,
                            width: 1.5,
                          )
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: message.isUser
                            ? AppColors.serenityBlue60.withOpacity(0.4)
                            : AppColors.serenityBlue30.withOpacity(0.2),
                        blurRadius: message.isUser ? 16 : 12,
                        offset: Offset(0, message.isUser ? 6 : 4),
                        spreadRadius: message.isUser ? 1 : 0,
                      ),
                    ],
                  ),
                  child: message.isUser
                      ? Text(
                          message.text,
                          style: GoogleFonts.urbanist(
                            fontSize: 14,
                            color: Colors.white,
                            height: 1.5,
                          ),
                        )
                      : MarkdownBody(
                          data: message.text,
                          styleSheet: MarkdownStyleSheet(
                            p: GoogleFonts.urbanist(
                              fontSize: 14,
                              color: message.isError
                                  ? AppColors.empathyOrange70
                                  : AppColors.serenityBlue90,
                              height: 1.5,
                            ),
                            strong: GoogleFonts.urbanist(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: message.isError
                                  ? AppColors.empathyOrange90
                                  : AppColors.serenityBlue100,
                            ),
                            em: GoogleFonts.urbanist(
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                              color: message.isError
                                  ? AppColors.empathyOrange70
                                  : AppColors.serenityBlue80,
                            ),
                            listBullet: GoogleFonts.urbanist(
                              fontSize: 14,
                              color: message.isError
                                  ? AppColors.empathyOrange60
                                  : AppColors.serenityBlue60,
                            ),
                            code: GoogleFonts.sourceCodePro(
                              fontSize: 13,
                              backgroundColor: AppColors.serenityBlue10,
                              color: AppColors.serenityBlue80,
                            ),
                            h1: GoogleFonts.urbanist(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.serenityBlue80,
                            ),
                            h2: GoogleFonts.urbanist(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.serenityBlue80,
                            ),
                            h3: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.serenityBlue70,
                            ),
                            blockquote: GoogleFonts.urbanist(
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                              color: AppColors.serenityBlue60,
                            ),
                            blockquoteDecoration: BoxDecoration(
                              color: AppColors.serenityBlue10,
                              borderRadius: BorderRadius.circular(8),
                              border: Border(
                                left: BorderSide(
                                  color: AppColors.serenityBlue50,
                                  width: 3,
                                ),
                              ),
                            ),
                          ),
                          selectable: true,
                        ),
                ),

                // Tool recommendation buttons (only for bot messages with high priority tools)
                if (highPriorityTools.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: highPriorityTools.map((toolEntry) {
                      final toolKey = toolEntry.key;

                      return TweenAnimationBuilder<double>(
                        duration: const Duration(milliseconds: 1000),
                        tween: Tween(begin: 0.0, end: 1.0),
                        curve: Curves.elasticOut,
                        builder: (context, value, child) {
                          return Transform.scale(scale: value, child: child);
                        },
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _navigateToTool(toolKey),
                            borderRadius: BorderRadius.circular(24),
                            splashColor: AppColors.serenityBlue70.withOpacity(
                              0.3,
                            ),
                            highlightColor: AppColors.serenityBlue60
                                .withOpacity(0.2),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.serenityBlue60,
                                    AppColors.serenityBlue80,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.serenityBlue60.withOpacity(
                                      0.4,
                                    ),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _getToolIcon(toolKey),
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _getToolDisplayName(toolKey),
                                    style: GoogleFonts.urbanist(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.25),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.play_arrow_rounded,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.serenityBlue40, AppColors.serenityBlue60],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.serenityBlue50.withOpacity(0.3),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
            padding: const EdgeInsets.all(7),
            child: SvgPicture.asset(
              'assets/Chatbot.svg',
              width: 22,
              height: 22,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: AppColors.serenityBlue20, width: 1.5),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.serenityBlue30.withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDot(0),
                const SizedBox(width: 4),
                _buildDot(1),
                const SizedBox(width: 4),
                _buildDot(2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.serenityBlue60,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Loading previous messages...',
              style: GoogleFonts.urbanist(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.serenityBlue70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        final delay = index * 0.2;
        final animValue = (value - delay).clamp(0.0, 1.0);
        final opacity = (animValue * 2).clamp(0.3, 1.0);

        return AnimatedOpacity(
          opacity: opacity,
          duration: const Duration(milliseconds: 300),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.serenityBlue60,
            ),
          ),
        );
      },
      onEnd: () {
        // Repeat animation
        if (mounted && _isTyping) {
          setState(() {});
        }
      },
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isError;
  final Map<String, dynamic>? recommendedTools;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isError = false,
    this.recommendedTools,
  });
}

class SavedChat {
  final String id;
  final String date;
  final DateTime savedAt;
  final int messageCount;

  SavedChat({
    required this.id,
    required this.date,
    required this.savedAt,
    required this.messageCount,
  });
}

// Custom painter for Serebot Avatar (Open Peeps inspired)
class SerebotAvatarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final scale = size.width / 100; // Scale based on size

    // Face
    paint.color = const Color(0xFF2D5F3F);
    canvas.drawCircle(Offset(centerX, centerY), 35 * scale, paint);

    // Eyes (happy closed eyes)
    paint.strokeWidth = 2.0 * scale;
    // Left eye
    final leftEyePath = Path();
    leftEyePath.moveTo(centerX - 15 * scale, centerY - 5 * scale);
    leftEyePath.quadraticBezierTo(
      centerX - 10 * scale,
      centerY - 8 * scale,
      centerX - 5 * scale,
      centerY - 5 * scale,
    );
    canvas.drawPath(leftEyePath, paint);

    // Right eye
    final rightEyePath = Path();
    rightEyePath.moveTo(centerX + 5 * scale, centerY - 5 * scale);
    rightEyePath.quadraticBezierTo(
      centerX + 10 * scale,
      centerY - 8 * scale,
      centerX + 15 * scale,
      centerY - 5 * scale,
    );
    canvas.drawPath(rightEyePath, paint);

    // Smile
    paint.strokeWidth = 2.5 * scale;
    final smilePath = Path();
    smilePath.moveTo(centerX - 12 * scale, centerY + 8 * scale);
    smilePath.quadraticBezierTo(
      centerX,
      centerY + 18 * scale,
      centerX + 12 * scale,
      centerY + 8 * scale,
    );
    canvas.drawPath(smilePath, paint);

    // Hair (wavy lines)
    paint.strokeWidth = 2.0 * scale;
    final hairPath1 = Path();
    hairPath1.moveTo(centerX - 20 * scale, centerY - 25 * scale);
    hairPath1.quadraticBezierTo(
      centerX - 15 * scale,
      centerY - 30 * scale,
      centerX - 10 * scale,
      centerY - 28 * scale,
    );
    canvas.drawPath(hairPath1, paint);

    final hairPath2 = Path();
    hairPath2.moveTo(centerX, centerY - 30 * scale);
    hairPath2.quadraticBezierTo(
      centerX + 5 * scale,
      centerY - 35 * scale,
      centerX + 10 * scale,
      centerY - 30 * scale,
    );
    canvas.drawPath(hairPath2, paint);

    final hairPath3 = Path();
    hairPath3.moveTo(centerX + 15 * scale, centerY - 28 * scale);
    hairPath3.quadraticBezierTo(
      centerX + 20 * scale,
      centerY - 30 * scale,
      centerX + 25 * scale,
      centerY - 25 * scale,
    );
    canvas.drawPath(hairPath3, paint);

    // Leaf accessory
    paint.style = PaintingStyle.fill;
    paint.color = const Color(0xFF7FA88E);
    final leafPath = Path();
    leafPath.moveTo(centerX + 25 * scale, centerY - 20 * scale);
    leafPath.quadraticBezierTo(
      centerX + 30 * scale,
      centerY - 18 * scale,
      centerX + 28 * scale,
      centerY - 12 * scale,
    );
    leafPath.quadraticBezierTo(
      centerX + 26 * scale,
      centerY - 16 * scale,
      centerX + 25 * scale,
      centerY - 20 * scale,
    );
    canvas.drawPath(leafPath, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
