import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../utils/app_colors.dart';
import '../services/grounding_service.dart';
import 'dart:math' as math;

/// Grounding Techniques:
/// Interactive sensory-based activities to manage anxiety and stay present:
/// 1. 5-4-3-2-1 Method (sensory grounding)
/// 2. Texture Focus (tactile grounding)
/// 3. Mental Grounding (cognitive prompts)
class GroundingTechniquesScreen extends StatefulWidget {
  final int? initialExerciseIndex;

  const GroundingTechniquesScreen({super.key, this.initialExerciseIndex});

  @override
  State<GroundingTechniquesScreen> createState() =>
      _GroundingTechniquesScreenState();
}

class _GroundingTechniquesScreenState extends State<GroundingTechniquesScreen>
    with TickerProviderStateMixin {
  // Track which exercise is currently open (null = showing module cards)
  int? _openExercise;

  // 5-4-3-2-1 Method state
  final List<TextEditingController> _sensoryControllers = List.generate(
    15,
    (_) => TextEditingController(),
  );
  final Map<int, int> _completedInputs =
      {}; // category -> count of completed inputs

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

  // Loading state for save button
  bool _isSaving = false;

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
      backgroundColor: AppColors.optimisticGray10,
      body: Stack(
        children: [
          // Subtle doodle background
          Positioned.fill(
            child: Opacity(
              opacity: 0.03,
              child: CustomPaint(painter: _DoodleBackgroundPainter()),
            ),
          ),

          _openExercise == null ? _buildToolSelection() : _buildOpenExercise(),
        ],
      ),
    );
  }

  Widget _buildToolSelection() {
    return Stack(
      children: [
        // Group.svg at bottom behind everything
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: 350,
          child: Opacity(
            opacity: 0.35,
            child: SvgPicture.asset(
              'assets/Group_1.svg',
              fit: BoxFit.fitHeight,
              width: double.infinity,
            ),
          ),
        ),

        // Main content
        Column(
          children: [
            // Curved header with doodle background
            _buildCurvedHeader(),

            // Tools list
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 100),
                itemCount: 3,
                itemBuilder: (context, index) {
                  return _buildToolCard(index);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCurvedHeader() {
    return Container(
      height: 280,
      width: double.infinity,
      child: Stack(
        children: [
          // Curved background with shader
          Positioned.fill(child: CustomPaint(painter: _CurvedHeaderPainter())),

          // Doodle SVG background
          Positioned.fill(
            child: ClipPath(
              clipper: _CurvedClipper(),
              child: Opacity(
                opacity: 0.35,
                child: SvgPicture.asset(
                  'assets/doodle_3.svg',
                  colorFilter: ColorFilter.mode(
                    Colors.white.withOpacity(0.15),
                    BlendMode.srcIn,
                  ),
                  fit: BoxFit.cover, 
                ),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.gentleGreen70.withOpacity(0.3),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Iconsax.arrow_left,
                        color: AppColors.gentleGreen80,
                        size: 20,
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Title
                  Text(
                    'Grounding Techniques',
                    style: GoogleFonts.urbanist(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.1,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Stay present with sensory awareness',
                    style: GoogleFonts.urbanist(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.85),
                      fontWeight: FontWeight.w400,
                      height: 1.0,
                      letterSpacing: 0,
                    ),
                  ),
                  const SizedBox(height: 64),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolCard(int index) {
    final modules = [
      {
        'name': '5-4-3-2-1 Method',
        'subtitle': 'Bring your senses to the moment',
        'icon': Icons.visibility_rounded,
        'color': AppColors.gentleGreen10,
        'accentColor': AppColors.gentleGreen70,
      },
      {
        'name': 'Texture Focus',
        'subtitle': 'Feel the calm in what surrounds you',
        'icon': Icons.touch_app_rounded,
        'color': AppColors.gentleGreen10,
        'accentColor': AppColors.gentleGreen70,
      },
      {
        'name': 'Mental Grounding',
        'subtitle': 'Center your thoughts and awareness',
        'icon': Icons.psychology_rounded,
        'color': AppColors.gentleGreen10,
        'accentColor': AppColors.gentleGreen70,
      },
    ];

    final tool = modules[index];

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            final beforeMood = await _showMoodDialog('Before ${tool['name']}');
            if (beforeMood != null) {
              setState(() {
                _beforeMood = beforeMood;
                _openExercise = index;
                _exerciseStartTime = DateTime.now();
              });
            }
          },
          borderRadius: BorderRadius.circular(16),
          splashColor: (tool['accentColor'] as Color).withOpacity(0.1),
          child: Stack(
            children: [
              // Doodle background
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Opacity(
                    opacity: 0.08,
                    child: SvgPicture.asset(
                      'assets/doodle_4.svg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

              // Card content
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: (tool['color'] as Color).withOpacity(0.6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.gentleGreen60.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    // Flat icon container
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: (tool['accentColor'] as Color).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        tool['icon'] as IconData,
                        color: tool['accentColor'] as Color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tool['name'] as String,
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.gentleGreen90,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            tool['subtitle'] as String,
                            style: GoogleFonts.urbanist(
                              fontSize: 13,
                              color: AppColors.gentleGreen80,
                              fontWeight: FontWeight.w400,
                              letterSpacing: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Arrow
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: tool['accentColor'] as Color,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Flat back button
          GestureDetector(
            onTap: () {
              if (_openExercise != null) {
                setState(() => _openExercise = null);
              } else {
                Navigator.pop(context);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.optimisticGray20,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.arrow_back_rounded,
                color: AppColors.gentleGreen80,
                size: 20,
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Flat title
          Text(
            _getExerciseTitle(),
            style: GoogleFonts.urbanist(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              color: AppColors.gentleGreen80,
              height: 1.1,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _getExerciseSubtitle(),
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.gentleGreen70.withOpacity(0.8),
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  String _getExerciseTitle() {
    switch (_openExercise) {
      case 0:
        return '5-4-3-2-1 Method';
      case 1:
        return 'Texture Focus';
      case 2:
        return 'Mental Grounding';
      default:
        return 'Grounding Techniques';
    }
  }

  String _getExerciseEmoji() {
    switch (_openExercise) {
      case 0:
        return '';
      case 1:
        return '';
      case 2:
        return '';
      default:
        return '';
    }
  }

  String _getExerciseSubtitle() {
    switch (_openExercise) {
      case 0:
        return 'Ground yourself with your senses';
      case 1:
        return 'Feel the calm in what surrounds you';
      case 2:
        return 'Center your thoughts and awareness';
      default:
        return '';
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
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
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
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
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
    final modules = [
      {
        'title': '5-4-3-2-1 Method',
        'description': 'Bring your senses to the moment',
        'icon': Icons.visibility_rounded,
        'color': AppColors.serenityBlue10,
        'accentColor': AppColors.serenityBlue60,
      },
      {
        'title': 'Texture Focus',
        'description': 'Feel the calm in what surrounds you',
        'icon': Icons.touch_app_rounded,
        'color': AppColors.optimisticGray10,
        'accentColor': AppColors.serenityBlue70,
      },
      {
        'title': 'Mental Grounding',
        'description': 'Center your thoughts and awareness',
        'icon': Icons.psychology_rounded,
        'color': AppColors.serenityBlue20,
        'accentColor': AppColors.serenityBlue80,
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subtitle
          Text(
            'Stay present with sensory awareness',
            style: GoogleFonts.urbanist(
              fontSize: 16,
              color: AppColors.optimisticGray70,
              fontWeight: FontWeight.w400,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 40),

          // Module cards
          ...modules.asMap().entries.map((entry) {
            final index = entry.key;
            final module = entry.value;
            return Padding(
              padding: EdgeInsets.only(
                bottom: index < modules.length - 1 ? 16 : 0,
              ),
              child: _buildModuleCard(index, module),
            );
          }).toList(),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildModuleCard(int index, Map<String, dynamic> module) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          // Show before mood dialog
          final beforeMood = await _showMoodDialog('Before Exercise');
          if (beforeMood == null) return;

          setState(() {
            _beforeMood = beforeMood;
            _openExercise = index;
            _exerciseStartTime = DateTime.now();
            _promptsViewedCount = 0;
          });
        },
        borderRadius: BorderRadius.circular(20),
        splashColor: module['accentColor'].withOpacity(0.1),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: module['color'],
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.optimisticGray30, width: 1),
          ),
          child: Row(
            children: [
              // Icon container
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: module['accentColor'].withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  module['icon'],
                  color: module['accentColor'],
                  size: 28,
                ),
              ),
              const SizedBox(width: 20),
              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      module['title'],
                      style: GoogleFonts.urbanist(
                        fontSize: 18,
                        color: AppColors.serenityBlue80,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      module['description'],
                      style: GoogleFonts.urbanist(
                        fontSize: 14,
                        color: AppColors.optimisticGray70,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              // Arrow
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: module['accentColor'],
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Remove old _buildModuleCard method with gradients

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
      {
        'count': 5,
        'label': 'things you can SEE',
        'icon': Icons.visibility_rounded,
        'emoji': '👁️',
        'color': AppColors.gentleGreen60,
        'lightColor': AppColors.gentleGreen10,
      },
      {
        'count': 4,
        'label': 'things you can FEEL',
        'icon': Icons.touch_app_rounded,
        'emoji': '✋',
        'color': AppColors.gentleGreen70,
        'lightColor': AppColors.gentleGreen20,
      },
      {
        'count': 3,
        'label': 'things you can HEAR',
        'icon': Icons.hearing_rounded,
        'emoji': '👂',
        'color': AppColors.gentleGreen60,
        'lightColor': AppColors.gentleGreen10,
      },
      {
        'count': 2,
        'label': 'things you can SMELL',
        'icon': Icons.air_rounded,
        'emoji': '👃',
        'color': AppColors.gentleGreen70,
        'lightColor': AppColors.gentleGreen20,
      },
      {
        'count': 1,
        'label': 'thing you can TASTE',
        'icon': Icons.emoji_food_beverage_rounded,
        'emoji': '👅',
        'color': AppColors.gentleGreen60,
        'lightColor': AppColors.gentleGreen10,
      },
    ];

    final totalCompleted = _completedInputs.values.fold(0, (sum, count) => sum + count);
    final totalRequired = categories.fold(0, (sum, cat) => sum + (cat['count'] as int));
    final progress = totalRequired > 0 ? totalCompleted / totalRequired : 0.0;
    final isComplete = progress >= 1.0;

    return Stack(
      children: [
        // Background gradient overlay
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.gentleGreen10.withOpacity(0.3),
                  AppColors.optimisticGray10,
                ],
              ),
            ),
          ),
        ),

        // Content
        Column(
          children: [
            // Custom Header
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.gentleGreen60, AppColors.gentleGreen80],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    // Back button and progress
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => setState(() => _openExercise = null),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.stars_rounded, color: Colors.white, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  '$totalCompleted/$totalRequired',
                                  style: GoogleFonts.urbanist(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Title section
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '5-4-3-2-1 Method',
                            style: GoogleFonts.urbanist(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.8,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ground yourself with your five senses',
                            style: GoogleFonts.urbanist(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withOpacity(0.9),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Progress bar
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: TweenAnimationBuilder<double>(
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.easeOutCubic,
                              tween: Tween(begin: 0.0, end: progress),
                              builder: (context, value, child) {
                                return LinearProgressIndicator(
                                  value: value,
                                  minHeight: 8,
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.zenYellow60,
                                  ),
                                );
                              },
                            ),
                          ),
                          if (progress > 0)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                '${(progress * 100).toInt()}% Complete',
                                style: GoogleFonts.urbanist(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withOpacity(0.85),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
                child: Column(
                  children: [
                    ...List.generate(categories.length, (index) {
                      final category = categories[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: _buildEnhancedSensoryCard(
                          count: category['count'] as int,
                          label: category['label'] as String,
                          icon: category['icon'] as IconData,
                          emoji: category['emoji'] as String,
                          color: category['color'] as Color,
                          lightColor: category['lightColor'] as Color,
                          categoryIndex: index,
                        ),
                      );
                    }),

                    if (isComplete) ...[
                      const SizedBox(height: 12),
                      _buildSuccessCard(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),

        // Floating save button
        Positioned(
          left: 20,
          right: 20,
          bottom: 32,
          child: _buildFloatingSaveButton(
            label: 'Complete & Save Exercise',
            onPressed: _isSaving ? null : () async {
              setState(() => _isSaving = true);

              try {
                final duration = _exerciseStartTime != null
                    ? DateTime.now().difference(_exerciseStartTime!).inSeconds
                    : 0;

                final sensoryInputs = <int, List<String>>{};
                final counts = [5, 4, 3, 2, 1];

                for (int categoryIndex = 0; categoryIndex < counts.length; categoryIndex++) {
                  final startIndex = _getStartingIndex(categoryIndex);
                  final inputs = <String>[];
                  for (int i = 0; i < counts[categoryIndex]; i++) {
                    final text = _sensoryControllers[startIndex + i].text.trim();
                    if (text.isNotEmpty) inputs.add(text);
                  }
                  sensoryInputs[categoryIndex] = inputs;
                }

                final afterMood = await _showMoodDialog('After Exercise');
                if (afterMood == null) {
                  setState(() => _isSaving = false);
                  return;
                }

                setState(() => _afterMood = afterMood);

                await _groundingService.save54321Exercise(
                  sensoryInputs: sensoryInputs,
                  duration: duration,
                  beforeMood: _beforeMood,
                  afterMood: _afterMood,
                );

                for (var controller in _sensoryControllers) {
                  controller.clear();
                }
                _completedInputs.clear();
                _beforeMood = null;
                _afterMood = null;
                _openExercise = null;

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Exercise saved successfully! 🎉',
                              style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: AppColors.gentleGreen70,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.all(16),
                    ),
                  );
                }
              } catch (e) {
                print('Error: $e');
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error saving exercise. Please try again.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } finally {
                if (mounted) {
                  setState(() => _isSaving = false);
                }
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEnhancedSensoryCard({
    required int count,
    required String label,
    required IconData icon,
    required String emoji,
    required Color color,
    required Color lightColor,
    required int categoryIndex,
  }) {
    final completed = _completedInputs[categoryIndex] ?? 0;
    final startIndex = _getStartingIndex(categoryIndex);
    final controllers = List.generate(count, (i) => _sensoryControllers[startIndex + i]);
    final progress = count > 0 ? completed / count : 0.0;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (categoryIndex * 100)),
      curve: Curves.easeOutCubic,
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, animValue, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - animValue)),
          child: Opacity(
            opacity: animValue,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: lightColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [color, color.withOpacity(0.7)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(icon, color: Colors.white, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$count $label',
                                style: GoogleFonts.urbanist(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.gentleGreen90,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  ...List.generate(count, (i) {
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 4),
                                      child: AnimatedContainer(
                                        duration: const Duration(milliseconds: 300),
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: i < completed ? color : color.withOpacity(0.2),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Text(
                          emoji,
                          style: const TextStyle(fontSize: 32),
                        ),
                      ],
                    ),
                  ),

                  // Input fields
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: List.generate(count, (i) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            decoration: BoxDecoration(
                              color: controllers[i].text.isNotEmpty
                                  ? lightColor
                                  : AppColors.optimisticGray10,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: controllers[i].text.isNotEmpty
                                    ? color.withOpacity(0.3)
                                    : AppColors.optimisticGray30,
                                width: 1.5,
                              ),
                            ),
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
                                hintText: '${i + 1}. Type here...',
                                hintStyle: GoogleFonts.urbanist(
                                  color: AppColors.gentleGreen60.withOpacity(0.4),
                                  fontSize: 15,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                suffixIcon: controllers[i].text.isNotEmpty
                                    ? Icon(Icons.check_circle, color: color, size: 20)
                                    : null,
                              ),
                              style: GoogleFonts.urbanist(
                                color: AppColors.gentleGreen90,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSuccessCard() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 600),
      curve: Curves.elasticOut,
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value,
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.zenYellow60.withOpacity(0.2),
                    AppColors.zenYellow70.withOpacity(0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.zenYellow60.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.zenYellow60.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '✨',
                        style: TextStyle(fontSize: 48),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Excellent Work!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.urbanist(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.gentleGreen90,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You\'ve completed all sensory checks.\nYou are grounded and present.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.urbanist(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.gentleGreen70,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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

  // ============================================================================
  // TEXTURE FOCUS
  // ============================================================================

  Widget _buildTextureFocus() {
    final wordCount = _textureController.text.split(' ').where((w) => w.isNotEmpty).length;
    final hasContent = _textureController.text.trim().isNotEmpty;

    return Stack(
      children: [
        // Background gradient
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.gentleGreen10.withOpacity(0.3),
                  AppColors.optimisticGray10,
                ],
              ),
            ),
          ),
        ),

        Column(
          children: [
            // Header
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.gentleGreen60, AppColors.gentleGreen80],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => setState(() => _openExercise = null),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (hasContent)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.edit_rounded, color: Colors.white, size: 16),
                                  const SizedBox(width: 6),
                                  Text(
                                    '$wordCount words',
                                    style: GoogleFonts.urbanist(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Texture Focus',
                            style: GoogleFonts.urbanist(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.8,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Explore the world through touch',
                            style: GoogleFonts.urbanist(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withOpacity(0.9),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
                child: Column(
                  children: [
                    // Animated pulse circle
                    AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        return Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppColors.gentleGreen60.withOpacity(0.25 + (_pulseController.value * 0.15)),
                                AppColors.gentleGreen60.withOpacity(0.1),
                                Colors.transparent,
                              ],
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: AppColors.gentleGreen60.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.touch_app_rounded,
                                size: 50,
                                color: AppColors.gentleGreen80,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 40),

                    // Instruction card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.gentleGreen10,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.gentleGreen60.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.lightbulb_rounded,
                            color: AppColors.gentleGreen70,
                            size: 32,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Find an object near you',
                            style: GoogleFonts.urbanist(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.gentleGreen90,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Close your eyes and touch it. Focus on the texture, temperature, and weight. Describe every detail you notice.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.urbanist(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.gentleGreen70,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Main text input
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gentleGreen60.withOpacity(0.15),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.description_rounded,
                                  color: AppColors.gentleGreen70,
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Describe the texture',
                                  style: GoogleFonts.urbanist(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.gentleGreen90,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                            child: TextField(
                              controller: _textureController,
                              maxLines: 8,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: 'Is it rough or smooth? Hard or soft? Warm or cool?\n\nDescribe the weight, shape, and any unique features...\n\nHow does it make you feel?',
                                hintStyle: GoogleFonts.urbanist(
                                  color: AppColors.gentleGreen60.withOpacity(0.4),
                                  fontSize: 15,
                                  height: 1.6,
                                ),
                                filled: true,
                                fillColor: AppColors.gentleGreen10,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.all(18),
                              ),
                              style: GoogleFonts.urbanist(
                                color: AppColors.gentleGreen90,
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                height: 1.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Texture suggestions
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.tips_and_updates_rounded,
                                color: AppColors.gentleGreen70,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Texture suggestions',
                                style: GoogleFonts.urbanist(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.gentleGreen90,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              {'label': '🪵 Wood', 'color': AppColors.gentleGreen60},
                              {'label': '🧵 Fabric', 'color': AppColors.gentleGreen70},
                              {'label': '🪨 Stone', 'color': AppColors.gentleGreen60},
                              {'label': '🔩 Metal', 'color': AppColors.gentleGreen70},
                              {'label': '📄 Paper', 'color': AppColors.gentleGreen60},
                              {'label': '🧴 Plastic', 'color': AppColors.gentleGreen70},
                              {'label': '🪟 Glass', 'color': AppColors.gentleGreen60},
                              {'label': '🎒 Leather', 'color': AppColors.gentleGreen70},
                            ].map((item) {
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: (item['color'] as Color).withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: (item['color'] as Color).withOpacity(0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  item['label'] as String,
                                  style: GoogleFonts.urbanist(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.gentleGreen80,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        // Floating save button
        Positioned(
          left: 20,
          right: 20,
          bottom: 32,
          child: _buildFloatingSaveButton(
            label: 'Complete & Save Exercise',
            onPressed: _isSaving ? null : () async {
              setState(() => _isSaving = true);

              try {
                final duration = _exerciseStartTime != null
                    ? DateTime.now().difference(_exerciseStartTime!).inSeconds
                    : 0;
                final description = _textureController.text.trim();

                final afterMood = await _showMoodDialog('After Exercise');
                if (afterMood == null) {
                  setState(() => _isSaving = false);
                  return;
                }

                setState(() => _afterMood = afterMood);

                await _groundingService.saveTextureFocusExercise(
                  textureDescription: description,
                  duration: duration,
                  beforeMood: _beforeMood,
                  afterMood: _afterMood,
                );

                _textureController.clear();
                _beforeMood = null;
                _afterMood = null;
                _openExercise = null;

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Exercise saved successfully! 🎉',
                              style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: AppColors.gentleGreen70,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.all(16),
                    ),
                  );
                }
              } catch (e) {
                print('Error: $e');
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error saving exercise. Please try again.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } finally {
                if (mounted) {
                  setState(() => _isSaving = false);
                }
              }
            },
          ),
        ),
      ],
    );
  }

  // ============================================================================
  // MENTAL GROUNDING
  // ============================================================================

  Widget _buildMentalGrounding() {
    return Stack(
      children: [
        // Background gradient
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.gentleGreen10.withOpacity(0.3),
                  AppColors.optimisticGray10,
                ],
              ),
            ),
          ),
        ),

        Column(
          children: [
            // Header
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.gentleGreen60, AppColors.gentleGreen80],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () => setState(() => _openExercise = null),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.visibility_rounded, color: Colors.white, size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  '$_promptsViewedCount viewed',
                                  style: GoogleFonts.urbanist(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mental Grounding',
                            style: GoogleFonts.urbanist(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.8,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Center your thoughts and awareness',
                            style: GoogleFonts.urbanist(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withOpacity(0.9),
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 32, 20, 120),
                child: Column(
                  children: [
                    // Animated prompt card
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(
                            scale: Tween<double>(begin: 0.8, end: 1.0).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        key: ValueKey(_currentPrompt),
                        width: double.infinity,
                        padding: const EdgeInsets.all(36),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white,
                              AppColors.gentleGreen10.withOpacity(0.5),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.gentleGreen60.withOpacity(0.2),
                              blurRadius: 30,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: AppColors.gentleGreen60.withOpacity(0.15),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.psychology_rounded,
                                size: 44,
                                color: AppColors.gentleGreen80,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              _currentPrompt,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.urbanist(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.gentleGreen90,
                                height: 1.4,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Next prompt button
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gentleGreen60.withOpacity(0.3),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              final availablePrompts = _mentalPrompts
                                  .where((p) => p != _currentPrompt)
                                  .toList();
                              availablePrompts.shuffle();
                              _currentPrompt = availablePrompts.first;
                              _promptsViewedCount++;
                            });
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [AppColors.gentleGreen60, AppColors.gentleGreen70],
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.shuffle_rounded, color: Colors.white, size: 24),
                                const SizedBox(width: 12),
                                Text(
                                  'Next Prompt',
                                  style: GoogleFonts.urbanist(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Info card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.tips_and_updates_rounded,
                            color: AppColors.gentleGreen70,
                            size: 32,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'How it works',
                            style: GoogleFonts.urbanist(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.gentleGreen90,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Take a moment to think about each prompt. There\'s no right answer—just focus on engaging your mind and staying present.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.urbanist(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.gentleGreen70,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        // Floating save button
        Positioned(
          left: 20,
          right: 20,
          bottom: 32,
          child: _buildFloatingSaveButton(
            label: 'Complete & Save Exercise',
            onPressed: _isSaving ? null : () async {
              setState(() => _isSaving = true);

              try {
                final duration = _exerciseStartTime != null
                    ? DateTime.now().difference(_exerciseStartTime!).inSeconds
                    : 0;

                final afterMood = await _showMoodDialog('After Exercise');
                if (afterMood == null) {
                  setState(() => _isSaving = false);
                  return;
                }

                setState(() => _afterMood = afterMood);

                await _groundingService.saveMentalGroundingExercise(
                  prompt: _currentPrompt,
                  promptsViewed: _promptsViewedCount,
                  duration: duration,
                  beforeMood: _beforeMood,
                  afterMood: _afterMood,
                );

                final availablePrompts = _mentalPrompts.where((p) => p != _currentPrompt).toList();
                availablePrompts.shuffle();
                _currentPrompt = availablePrompts.first;
                _promptsViewedCount = 1;
                _beforeMood = null;
                _afterMood = null;
                _openExercise = null;

                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Exercise saved successfully! 🎉',
                              style: GoogleFonts.urbanist(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      backgroundColor: AppColors.gentleGreen70,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      margin: const EdgeInsets.all(16),
                    ),
                  );
                }
              } catch (e) {
                print('Error: $e');
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error saving exercise. Please try again.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } finally {
                if (mounted) {
                  setState(() => _isSaving = false);
                }
              }
            },
          ),
        ),
      ],
    );
  }

  // Floating save button
  Widget _buildFloatingSaveButton({
    required String label,
    required Function()? onPressed,
  }) {
    final isDisabled = onPressed == null || _isSaving;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: isDisabled
            ? []
            : [
                BoxShadow(
                  color: AppColors.gentleGreen80.withOpacity(0.4),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isDisabled ? null : onPressed,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDisabled
                    ? [AppColors.gentleGreen60.withOpacity(0.5), AppColors.gentleGreen70.withOpacity(0.5)]
                    : [AppColors.gentleGreen70, AppColors.gentleGreen80],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: _isSaving
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Saving...',
                        style: GoogleFonts.urbanist(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_rounded, color: Colors.white, size: 24),
                      const SizedBox(width: 12),
                      Text(
                        label,
                        style: GoogleFonts.urbanist(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// Custom painter for subtle doodle background pattern
class _DoodleBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.serenityBlue60.withOpacity(0.03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final random = math.Random(456); // Fixed seed for consistent patterns

    // Draw subtle geometric doodles
    for (int i = 0; i < 15; i++) {
      final x = size.width * random.nextDouble();
      final y = size.height * random.nextDouble();
      final radius = 20.0 + (random.nextDouble() * 40);

      // Draw circles
      if (i % 3 == 0) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
      // Draw arcs
      else if (i % 3 == 1) {
        final rect = Rect.fromCircle(center: Offset(x, y), radius: radius);
        canvas.drawArc(rect, 0, math.pi * 1.5, false, paint);
      }
      // Draw lines
      else {
        final endX = x + (random.nextDouble() * 60 - 30);
        final endY = y + (random.nextDouble() * 60 - 30);
        canvas.drawLine(Offset(x, y), Offset(endX, endY), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DoodleBackgroundPainter oldDelegate) => false;
}

// Curved header painter with gradient shader (Green theme)
class _CurvedHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [AppColors.gentleGreen60, AppColors.gentleGreen80],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(0, size.height * 0.70)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 1.05,
        size.width,
        size.height * 0.70,
      )
      ..lineTo(size.width, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Curved clipper for the SVG background
class _CurvedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(0, size.height * 0.70)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 1.05,
        size.width,
        size.height * 0.70,
      )
      ..lineTo(size.width, 0)
      ..close();

    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
