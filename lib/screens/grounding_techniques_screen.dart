import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import '../services/grounding_service.dart';

/// Grounding Techniques:
/// Interactive sensory-based activities to manage anxiety and stay present:
/// 1. 5-4-3-2-1 Method (sensory grounding)
/// 2. Texture Focus (tactile grounding)
/// 3. Mental Grounding (cognitive prompts)
class GroundingTechniquesScreen extends StatefulWidget {
  final int? initialExerciseIndex;
  
  const GroundingTechniquesScreen({super.key, this.initialExerciseIndex});

  @override
  State<GroundingTechniquesScreen> createState() => _GroundingTechniquesScreenState();
}

class _GroundingTechniquesScreenState extends State<GroundingTechniquesScreen>
    with TickerProviderStateMixin {
  // Track which exercise is currently open (null = showing module cards)
  int? _openExercise;
  
  // 5-4-3-2-1 Method state
  final List<TextEditingController> _sensoryControllers = List.generate(15, (_) => TextEditingController());
  final Map<int, int> _completedInputs = {}; // category -> count of completed inputs
  
  // Texture Focus state
  final TextEditingController _textureController = TextEditingController();
  
  // Mental Grounding state
  final List<String> _mentalPrompts = [
    "Name 5 blue things around you",
    "Count backward from 10 slowly",
    "Recite your favorite song lyric",
    "Name 3 things that make you smile",
    "List 5 things you're grateful for",
    "Spell your name backwards",
    "Name all the colors you can see",
    "Think of 3 peaceful places",
    "Count all the round objects near you",
    "Name 5 things you love about yourself",
  ];
  String _currentPrompt = "";
  int _promptsViewedCount = 0;

  // Firebase service
  final GroundingService _groundingService = GroundingService();
  
  // Track exercise duration
  DateTime? _exerciseStartTime;
  
  // Mood tracking
  String? _beforeMood;
  String? _afterMood;

  late AnimationController _floatingController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    
    // Open specific exercise if provided
    if (widget.initialExerciseIndex != null) {
      _openExercise = widget.initialExerciseIndex;
    }
    
    // Initialize with a random prompt
    _currentPrompt = (_mentalPrompts..shuffle()).first;
    
    // Floating background animation
    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    
    // Pulse animation for icons
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatingController.dispose();
    _pulseController.dispose();
    for (var controller in _sensoryControllers) {
      controller.dispose();
    }
    _textureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBeige,
      body: Stack(
        children: [
          // Ambient background animation
          _buildFloatingBackground(),
          
          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(),
                
                // Content - either module cards or the exercise
                Expanded(
                  child: _openExercise == null 
                    ? _buildModuleCards() 
                    : _buildOpenExercise(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingBackground() {
    return AnimatedBuilder(
      animation: _floatingController,
      builder: (context, child) {
        return Stack(
          children: [
            Positioned(
              top: 100 + (_floatingController.value * 30),
              left: 50,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.sageGreen.withOpacity(0.1),
                      AppColors.sageGreen.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 300 - (_floatingController.value * 40),
              right: 30,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.forestGreen.withOpacity(0.08),
                      AppColors.forestGreen.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 150 + (_floatingController.value * 25),
              left: 100,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppColors.sageGreen.withOpacity(0.06),
                      AppColors.sageGreen.withOpacity(0.0),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button
          GestureDetector(
            onTap: () {
              if (_openExercise != null) {
                // If exercise is open, go back to module cards
                setState(() => _openExercise = null);
              } else {
                // Otherwise, go back to toolkit
                Navigator.pop(context);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.sageGreen.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: AppColors.darkGreen,
                size: 20,
              ),
            ),
          ),
          const SizedBox(height: 24),
          
          // Title with emoji
          Row(
            children: [
              Text(
                _openExercise == null 
                  ? 'Grounding Techniques'
                  : _getExerciseTitle(),
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkGreen,
                  letterSpacing: -0.5,
                  height: 1.2,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _openExercise == null ? '' : _getExerciseEmoji(),
                style: const TextStyle(fontSize: 24),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _openExercise == null
              ? 'Choose a method that feels right for you right now'
              : _getExerciseSubtitle(),
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.darkGreen.withOpacity(0.6),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  String _getExerciseTitle() {
    switch (_openExercise) {
      case 0: return '5-4-3-2-1 Method';
      case 1: return 'Texture Focus';
      case 2: return 'Mental Grounding';
      default: return 'Grounding Techniques';
    }
  }

  String _getExerciseEmoji() {
    switch (_openExercise) {
      case 0: return '';
      case 1: return '';
      case 2: return '';
      default: return '';
    }
  }

  String _getExerciseSubtitle() {
    switch (_openExercise) {
      case 0: return 'Ground yourself with your senses';
      case 1: return 'Feel the calm in what surrounds you';
      case 2: return 'Center your thoughts and awareness';
      default: return '';
    }
  }

  // Show mood selection dialog
  Future<String?> _showMoodDialog(String title) async {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Expanded(
              child: Text(
                'How are you feeling?',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 20),
              onPressed: () => Navigator.pop(context, null),
              tooltip: 'Go back',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 20),
              _buildMoodOption('Calm', 'Calm'),
              const SizedBox(height: 10),
              _buildMoodOption('Happy', 'Happy'),
              const SizedBox(height: 10),
              _buildMoodOption('Sad', 'Sad'),
              const SizedBox(height: 10),
              _buildMoodOption('Anxious', 'Anxious'),
              const SizedBox(height: 10),
              _buildMoodOption('Stressed', 'Stressed'),
              const SizedBox(height: 10),
              _buildMoodOption('Tired', 'Tired'),
              const SizedBox(height: 10),
              _buildMoodOption('Energized', 'Energized'),
              const SizedBox(height: 10),
              _buildMoodOption('Peaceful', 'Peaceful'),
              const SizedBox(height: 10),
              _buildMoodOption('Overwhelmed', 'Overwhelmed'),
              const SizedBox(height: 10),
              _buildMoodOption('Focused', 'Focused'),
              const SizedBox(height: 10),
              _buildMoodOption('Neutral', 'Neutral'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoodOption(String label, String value) {
    return InkWell(
      onTap: () => Navigator.pop(context, value),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(fontSize: 16),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  // Module cards view (initial screen)
  Widget _buildModuleCards() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildModuleCard(
            index: 0,
            title: '5-4-3-2-1 Method',
            description: 'Bring your senses to the moment',
            icon: Icons.visibility_rounded,
            emoji: '',
            gradientColors: [
              const Color(0xFFE8F5E9),
              const Color(0xFFC8E6C9),
            ],
          ),
          const SizedBox(height: 16),
          _buildModuleCard(
            index: 1,
            title: 'Texture Focus',
            description: 'Feel the calm in what surrounds you',
            icon: Icons.touch_app_rounded,
            emoji: '',
            gradientColors: [
              const Color(0xFFFFF9C4),
              const Color(0xFFFFF59D),
            ],
          ),
          const SizedBox(height: 16),
          _buildModuleCard(
            index: 2,
            title: 'Mental Grounding',
            description: 'Center your thoughts and awareness',
            icon: Icons.psychology_rounded,
            emoji: '',
            gradientColors: [
              const Color(0xFFE1F5FE),
              const Color(0xFFB3E5FC),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModuleCard({
    required int index,
    required String title,
    required String description,
    required IconData icon,
    required String emoji,
    required List<Color> gradientColors,
  }) {
    return GestureDetector(
      onTap: () async {
        // Show before mood dialog
        final beforeMood = await _showMoodDialog('Before Exercise');
        if (beforeMood == null) return; // User cancelled
        
        setState(() {
          _beforeMood = beforeMood;
          _openExercise = index;
          _exerciseStartTime = DateTime.now(); // Start tracking time
          _promptsViewedCount = 0; // Reset mental grounding counter
        });
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: gradientColors[0], // Use first color as solid background
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradientColors[1].withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            // Icon with emoji
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: gradientColors[1].withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: AppColors.sageGreen,
                    size: 26,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    emoji,
                    style: const TextStyle(fontSize: 22),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),

            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.darkGreen.withOpacity(0.6),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),

            // Arrow
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.darkGreen.withOpacity(0.4),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  // Open exercise view
  Widget _buildOpenExercise() {
    switch (_openExercise) {
      case 0:
        return _build54321Method();
      case 1:
        return _buildTextureFocus();
      case 2:
        return _buildMentalGrounding();
      default:
        return const SizedBox();
    }
  }

  // 5-4-3-2-1 METHOD

  Widget _build54321Method() {
    final categories = [
      {'count': 5, 'label': 'things you SEE', 'icon': '', 'color': AppColors.forestGreen},
      {'count': 4, 'label': 'things you FEEL', 'icon': '', 'color': AppColors.sageGreen},
      {'count': 3, 'label': 'things you HEAR', 'icon': '', 'color': AppColors.deepGreen},
      {'count': 2, 'label': 'things you SMELL', 'icon': '', 'color': AppColors.forestGreen},
      {'count': 1, 'label': 'thing you TASTE', 'icon': '', 'color': AppColors.sageGreen},
    ];

    final totalCompleted = _completedInputs.values.fold(0, (sum, count) => sum + count);
    final totalRequired = categories.fold(0, (sum, cat) => sum + (cat['count'] as int));
    final isComplete = totalCompleted >= totalRequired;

    return SingleChildScrollView(
      key: const ValueKey('54321'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Ground yourself with your senses',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'As you fill each box, notice how calm you feel',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.darkGreen.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 24),

          ...List.generate(categories.length, (index) {
            final category = categories[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildSensoryCard(
                count: category['count'] as int,
                label: category['label'] as String,
                icon: category['icon'] as String,
                color: category['color'] as Color,
                categoryIndex: index,
              ),
            );
          }),

          if (isComplete) ...[
            const SizedBox(height: 16),
            _buildAffirmation(),
          ],
          
          const SizedBox(height: 24),
          // Submit button
          _buildSubmitButton(
            onPressed: () async {
              // Calculate duration
              final duration = _exerciseStartTime != null
                  ? DateTime.now().difference(_exerciseStartTime!).inSeconds
                  : 0;

              // Collect all sensory inputs
              final sensoryInputs = <int, List<String>>{};
              final counts = [5, 4, 3, 2, 1];
              
              for (int categoryIndex = 0; categoryIndex < counts.length; categoryIndex++) {
                final startIndex = _getStartingIndex(categoryIndex);
                final inputs = <String>[];
                
                for (int i = 0; i < counts[categoryIndex]; i++) {
                  final text = _sensoryControllers[startIndex + i].text.trim();
                  if (text.isNotEmpty) {
                    inputs.add(text);
                  }
                }
                sensoryInputs[categoryIndex] = inputs;
              }

              // Show after mood dialog
              final afterMood = await _showMoodDialog('After Exercise');
              if (afterMood == null) return; // User cancelled
              
              setState(() => _afterMood = afterMood);

              // Save to Firebase
              try {
                await _groundingService.save54321Exercise(
                  sensoryInputs: sensoryInputs,
                  duration: duration,
                  beforeMood: _beforeMood,
                  afterMood: _afterMood,
                );
              } catch (e) {
                print('Error saving exercise: $e');
              }
              
              // Reset all 5-4-3-2-1 inputs
              setState(() {
                for (var controller in _sensoryControllers) {
                  controller.clear();
                }
                _completedInputs.clear();
                _beforeMood = null;
                _afterMood = null;
              });
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Exercise saved! Ready for next session',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                    backgroundColor: AppColors.sageGreen,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Helper method to get the starting index for each category
  int _getStartingIndex(int categoryIndex) {
    final counts = [5, 4, 3, 2, 1]; // Items per category
    int startIndex = 0;
    for (int i = 0; i < categoryIndex; i++) {
      startIndex += counts[i];
    }
    return startIndex;
  }

  Widget _buildSensoryCard({
    required int count,
    required String label,
    required String icon,
    required Color color,
    required int categoryIndex,
  }) {
    final completed = _completedInputs[categoryIndex] ?? 0;
    final startIndex = _getStartingIndex(categoryIndex);
    final controllers = List.generate(
      count,
      (i) => _sensoryControllers[startIndex + i],
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  icon,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count $label',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    Text(
                      '$completed of $count completed',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.darkGreen.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          ...List.generate(count, (i) {
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextField(
                controller: controllers[i],
                onChanged: (value) {
                  setState(() {
                    _completedInputs[categoryIndex] = controllers
                        .where((c) => c.text.trim().isNotEmpty)
                        .length;
                  });
                },
                decoration: InputDecoration(
                  hintText: '${i + 1}.',
                  hintStyle: GoogleFonts.poppins(
                    color: AppColors.darkGreen.withOpacity(0.3),
                  ),
                  filled: true,
                  fillColor: AppColors.lightBeige.withOpacity(0.5),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                style: GoogleFonts.poppins(
                  color: AppColors.darkGreen,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAffirmation() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 1000),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(
            scale: 0.8 + (value * 0.2),
            child: child,
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9), // Solid pastel green
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.sageGreen.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            const Text(
              '✨',
              style: TextStyle(fontSize: 40),
            ),
            const SizedBox(height: 12),
            Text(
              'You are safe and grounded',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.darkGreen,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Nice work! You did great',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.darkGreen.withOpacity(0.7),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================================
  // TEXTURE FOCUS
  // ============================================================================

  Widget _buildTextureFocus() {
    return SingleChildScrollView(
      key: const ValueKey('texture'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Focus on touch and texture',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Describe what you feel... feel the calm in what surrounds you',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.darkGreen.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 24),

          // Tactile visual animation
          Center(
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.sageGreen.withOpacity(0.3 + (_pulseController.value * 0.2)),
                        AppColors.sageGreen.withOpacity(0.1),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.touch_app_rounded,
                      size: 80,
                      color: AppColors.sageGreen,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 32),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.sageGreen.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Describe the object',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkGreen,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _textureController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: 'Is it rough or smooth? Hard or soft? Warm or cool? Describe in detail...',
                    hintStyle: GoogleFonts.poppins(
                      color: AppColors.darkGreen.withOpacity(0.3),
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: AppColors.lightBeige.withOpacity(0.5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.all(16),
                  ),
                  style: GoogleFonts.poppins(
                    color: AppColors.darkGreen,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Texture suggestions
          Text(
            'Suggested textures to explore:',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              'Fabric',
              'Wood',
              'Metal',
              'Stone',
              'Paper',
              'Leather',
              'Plastic',
              'Glass',
            ].map((texture) => _buildTextureChip(texture)).toList(),
          ),
          
          const SizedBox(height: 32),
          // Submit button
          _buildSubmitButton(
            onPressed: () async {
              // Calculate duration
              final duration = _exerciseStartTime != null
                  ? DateTime.now().difference(_exerciseStartTime!).inSeconds
                  : 0;

              final description = _textureController.text.trim();

              // Show after mood dialog
              final afterMood = await _showMoodDialog('After Exercise');
              if (afterMood == null) return; // User cancelled
              
              setState(() => _afterMood = afterMood);

              // Save to Firebase
              try {
                await _groundingService.saveTextureFocusExercise(
                  textureDescription: description,
                  duration: duration,
                  beforeMood: _beforeMood,
                  afterMood: _afterMood,
                );
              } catch (e) {
                print('Error saving exercise: $e');
              }
              
              // Reset texture focus input
              setState(() {
                _textureController.clear();
                _beforeMood = null;
                _afterMood = null;
              });
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Exercise saved! Ready for next session',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                    backgroundColor: AppColors.sageGreen,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTextureChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.sageGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.sageGreen.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12,
          color: AppColors.darkGreen,
        ),
      ),
    );
  }

  // ============================================================================
  // MENTAL GROUNDING
  // ============================================================================

  Widget _buildMentalGrounding() {
    return SingleChildScrollView(
      key: const ValueKey('mental'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Text(
            'Cognitive grounding exercises',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Fun prompts to center your thoughts and awareness',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.darkGreen.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 32),

          // Prompt card
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.3, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Container(
              key: ValueKey(_currentPrompt),
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.sageGreen.withOpacity(0.15), // Solid light green
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.sageGreen.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.psychology_rounded,
                    size: 48,
                    color: AppColors.forestGreen,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _currentPrompt,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkGreen,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Shuffle button (random prompt)
          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  // Pick a random prompt different from current one
                  final availablePrompts = _mentalPrompts.where((p) => p != _currentPrompt).toList();
                  availablePrompts.shuffle();
                  _currentPrompt = availablePrompts.first;
                  _promptsViewedCount++; // Track prompt views
                });
              },
              icon: const Icon(Icons.shuffle_rounded),
              label: Text(
                'Next Prompt',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sageGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 0,
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          // Submit button
          _buildSubmitButton(
            onPressed: () async {
              // Calculate duration
              final duration = _exerciseStartTime != null
                  ? DateTime.now().difference(_exerciseStartTime!).inSeconds
                  : 0;

              // Show after mood dialog
              final afterMood = await _showMoodDialog('After Exercise');
              if (afterMood == null) return; // User cancelled
              
              setState(() => _afterMood = afterMood);

              // Save to Firebase
              try {
                await _groundingService.saveMentalGroundingExercise(
                  prompt: _currentPrompt,
                  promptsViewed: _promptsViewedCount,
                  duration: duration,
                  beforeMood: _beforeMood,
                  afterMood: _afterMood,
                );
              } catch (e) {
                print('Error saving exercise: $e');
              }
              
              // Reset to a new random prompt
              setState(() {
                final availablePrompts = _mentalPrompts.where((p) => p != _currentPrompt).toList();
                availablePrompts.shuffle();
                _currentPrompt = availablePrompts.first;
                _promptsViewedCount = 1; // Reset counter with new prompt
                _beforeMood = null;
                _afterMood = null;
              });
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Exercise saved! Ready for next session',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    ),
                    backgroundColor: AppColors.sageGreen,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Common submit button widget
  Widget _buildSubmitButton({required VoidCallback onPressed}) {
    return Center(
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.forestGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(
            horizontal: 48,
            vertical: 18,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          elevation: 4,
          shadowColor: AppColors.forestGreen.withOpacity(0.4),
        ),
        child: Text(
          'Save Exercise',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
