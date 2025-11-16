import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import '../utils/quiz_data.dart';
import '../models/quiz_question.dart';
import '../services/auth_service.dart';
import '../services/persona_service.dart';
import 'persona_loading_screen.dart';

/// Quiz Screen - Flat UI Silicon Valley Design
/// 
/// Design Principles:
/// ✓ Flat UI theme - no gradients, shadows, or glassmorphism on content
/// ✓ Inverted circle layout (matches Forgot Password / OTP screens)
/// ✓ Silhouette placeholder for SVG illustration (user replaceable)
/// ✓ Clean typography - question text without container/card background
/// ✓ Flat answer options with subtle scale animation (0.98 → 1.0)
/// ✓ Minimal motion - soft fade + slide transitions only
/// ✓ High whitespace discipline & vertical rhythm
/// ✓ Modern, calm, distraction-free aesthetic
/// 
/// Layout Structure:
/// - Blue gradient background (serenity blue)
/// - Inverted curved white top section
/// - Silhouette icon/SVG behind content
/// - Progress indicator (flat style)
/// - Question text (pure typography)
/// - Answer options (outlined flat cards)
/// - Back button (when not on first question)
class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with SingleTickerProviderStateMixin {
  int _currentQuestionIndex = 0;
  String? _selectedOption;
  final Map<int, String> _answers = {};
  final PersonaService _personaService = PersonaService();
  
  // Minimal animation for question transitions
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();

    // Soft fade + slide animation for question transitions
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.03),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );

    // Start initial animation
    _fadeController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _selectOption(String option) async {
    if (_isAnimating) return;

    setState(() {
      _selectedOption = option;
    });

    // Brief pause for visual feedback
    await Future.delayed(const Duration(milliseconds: 300));

    if (mounted) {
      final questionId = quizQuestions[_currentQuestionIndex].id;
      _answers[questionId] = option;
      _nextQuestion();
    }
  }

  void _nextQuestion() async {
    if (_isAnimating) return;

    setState(() {
      _isAnimating = true;
    });

    // Fade out
    await _fadeController.reverse();

    if (_currentQuestionIndex < quizQuestions.length - 1) {
      // Move to next question
      setState(() {
        _currentQuestionIndex++;
        _selectedOption = _answers[quizQuestions[_currentQuestionIndex].id];
      });

      // Fade in
      await _fadeController.forward();
    } else {
      // Quiz complete
      await _saveQuizResults();
    }

    setState(() {
      _isAnimating = false;
    });
  }

  void _previousQuestion() async {
    if (_isAnimating || _currentQuestionIndex == 0) return;

    setState(() {
      _isAnimating = true;
    });

    await _fadeController.reverse();

    setState(() {
      _currentQuestionIndex--;
      _selectedOption = _answers[quizQuestions[_currentQuestionIndex].id];
    });

    await _fadeController.forward();

    setState(() {
      _isAnimating = false;
    });
  }

  Future<void> _saveQuizResults() async {
    // Navigate to loading screen which will handle persona generation
    if (mounted) {
      print('\n🎉 QUIZ COMPLETED! Starting persona generation flow...');
      print('📱 Navigating to loading screen with persona generation callback...');
      
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              PersonaLoadingScreen(
                onGeneratePersona: _saveQuizResponses,
              ),
          transitionsBuilder:
              (context, animation, secondaryAnimation, child) {
                return FadeTransition(
                  opacity: animation,
                  child: child,
                );
              },
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
      
      print('✅ Navigation to loading screen initiated');
    }
  }

  Future<void> _saveQuizResponses() async {
    print('\n╔════════════════════════════════════════════════════════════╗');
    print('║          QUIZ COMPLETION - SAVING RESPONSES                ║');
    print('╚════════════════════════════════════════════════════════════╝');
    print('📝 Total Answers Collected: ${_answers.length}/${quizQuestions.length}');
    print('📋 Answers Map: $_answers');
    print('');
    
    // Verify all answers are present
    if (_answers.length != quizQuestions.length) {
      print('⚠️  WARNING: Not all questions answered!');
      print('   Expected: ${quizQuestions.length}, Got: ${_answers.length}');
    } else {
      print('✅ All ${quizQuestions.length} questions answered!');
    }
    
    try {
      // Step 1: Save to Firebase
      print('\n💾 Step 1: Saving to Firebase Auth Service...');
      print('   Starting Firebase save operation...');
      
      await AuthService().saveQuizResponses(_answers);
      
      print('✅ Quiz responses saved to Firebase successfully');
      print('   Location: users/{userId}/quizResponses');
      
      // Step 2: Generate persona using LangChain server
      print('\n🤖 Step 2: Generating AI Persona...');
      print('   Preparing to send ${_answers.length} answers to backend');
      print('   Answers being sent: $_answers');
      print('   Starting API call...');

      final persona = await _personaService.generatePersona(_answers);

      if (persona != null) {
        print('\n✅ PERSONA GENERATION COMPLETE!');
        print('   ✓ Persona object received from backend');
        print('   ✓ Communication Style: ${persona['personality_profile']['communication_style']}');
        print('   ✓ Primary Stressor: ${persona['personality_profile']['primary_stressor']}');
        print('   ✓ Current Mood: ${persona['live_user_state']['current_mood']}');

        // Persona is automatically saved to Firebase by the server
        print('\n💾 Persona automatically saved to Firestore by backend');
        print('   Location: users/{userId}/persona');
        print('   The chatbot will load this persona when you start chatting');
      } else {
        print('\n⚠️  Persona generation returned null!');
        print('   Possible reasons:');
        print('   - Backend server error');
        print('   - Network connectivity issue');
        print('   - Invalid response format');
        print('   Chat will use default personality.');
      }
    } catch (e, stackTrace) {
      print('\n❌ ERROR in quiz completion flow!');
      print('   Error Type: ${e.runtimeType}');
      print('   Error Message: $e');
      print('   Stack Trace: $stackTrace');
      print('   ⚠️  This error will not prevent navigation to congratulations');
    }
    
    print('\n╚════════════════════════════════════════════════════════════╝');
    print('📊 Quiz response processing complete');
    print('🔄 Returning control to navigation flow...\n');
  }

  @override
  Widget build(BuildContext context) {
    final question = quizQuestions[_currentQuestionIndex];
    final progress = (_currentQuestionIndex + 1) / quizQuestions.length;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.serenityBlue60,
      body: Stack(
        children: [
          // Blue background - flat gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.serenityBlue60,
                    AppColors.serenityBlue80,
                  ],
                ),
              ),
            ),
          ),
          
          // SVG Silhouette - positioned behind white content (user will replace)
          Positioned(
            top: MediaQuery.of(context).padding.top,
            left: 0,
            right: 0,
            height: screenHeight * 0.25,
            child: Center(
              child: Icon(
                Icons.psychology_outlined,
                size: 180,
                color: Colors.white.withOpacity(0.15),
              ),
            ),
          ),
          
          // White curved content section (inverted circle top)
          Positioned(
            top: screenHeight * 0.25,
            left: 0,
            right: 0,
            bottom: 0,
            child: CustomPaint(
              painter: InvertedCurvedTopPainter(),
              child: Container(
                padding: const EdgeInsets.only(top: 108),
                child: _buildQuizContent(context, question, progress),
              ),
            ),
          ),
          
          // Back button (flat style)
          if (_currentQuestionIndex > 0)
            Positioned(
              top: MediaQuery.of(context).padding.top + 10,
              left: 16,
              child: Material(
                color: Colors.white.withOpacity(0.2),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _previousQuestion,
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuizContent(BuildContext context, QuizQuestion question, double progress) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress indicator - flat style
              _buildProgressIndicator(progress),
              
              const SizedBox(height: 40),
              
              // Question text - clean typography, no container
              _buildQuestionText(question.question),
              
              const SizedBox(height: 32),
              
              // Answer options - flat UI
              ...question.options.map((option) {
                final isSelected = _selectedOption == option.letter;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _FlatAnswerOption(
                    letter: option.letter,
                    text: option.text,
                    isSelected: isSelected,
                    onTap: () => _selectOption(option.letter),
                  ),
                );
              }),
              
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(double progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress text
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Question ${_currentQuestionIndex + 1} of ${quizQuestions.length}',
              style: GoogleFonts.urbanist(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.serenityBlue70,
                letterSpacing: 0.3,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: GoogleFonts.urbanist(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.serenityBlue80,
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        // Flat progress bar
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: SizedBox(
            height: 6,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.optimisticGray20,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.serenityBlue70,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionText(String question) {
    return Text(
      question,
      style: GoogleFonts.urbanist(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.serenityBlue90,
        height: 1.4,
        letterSpacing: -0.5,
      ),
    );
  }
}

/// Flat answer option with minimal interaction
class _FlatAnswerOption extends StatefulWidget {
  final String letter;
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const _FlatAnswerOption({
    required this.letter,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_FlatAnswerOption> createState() => _FlatAnswerOptionState();
}

class _FlatAnswerOptionState extends State<_FlatAnswerOption> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: widget.isSelected 
                ? AppColors.serenityBlue60 
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.isSelected
                  ? AppColors.serenityBlue60
                  : AppColors.optimisticGray30,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              // Letter badge - flat circle
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: widget.isSelected
                      ? Colors.white
                      : AppColors.optimisticGray20,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    widget.letter.toUpperCase(),
                    style: GoogleFonts.urbanist(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: widget.isSelected
                          ? AppColors.serenityBlue70
                          : AppColors.serenityBlue80,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 14),
              
              // Option text
              Expanded(
                child: Text(
                  widget.text,
                  style: GoogleFonts.urbanist(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: widget.isSelected
                        ? Colors.white
                        : AppColors.serenityBlue90,
                    height: 1.4,
                  ),
                ),
              ),
              
              // Check icon (only when selected)
              if (widget.isSelected)
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Inverted curved top painter (matches Forgot Password / OTP screen)
class InvertedCurvedTopPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, size.height * 0.08)
      ..quadraticBezierTo(
        size.width * 0.5,
        -size.height * 0.05,
        size.width,
        size.height * 0.08,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
