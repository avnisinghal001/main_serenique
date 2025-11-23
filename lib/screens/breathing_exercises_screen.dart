import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../utils/app_colors.dart';
import '../services/breathing_service.dart';
import 'dart:async';
import 'dart:math' as math;

class BreathingExercisesScreen extends StatefulWidget {
  final int? initialExerciseIndex;

  const BreathingExercisesScreen({super.key, this.initialExerciseIndex});

  @override
  State<BreathingExercisesScreen> createState() =>
      _BreathingExercisesScreenState();
}

class _BreathingExercisesScreenState extends State<BreathingExercisesScreen>
    with TickerProviderStateMixin {
  int? _openExercise;
  late AnimationController _breatheController;
  late Animation<double> _breatheAnimation;
  late AnimationController _floatingController;
  late AnimationController _glowController;
  late AnimationController _fadeController;
  Timer? _sessionTimer;

  String _currentPhase = '';
  int _currentCycle = 0;
  int _totalCycles = 5;
  bool _isPaused = false;
  bool _sessionActive = false;
  int _remainingSeconds = 0;
  int _elapsedSecondsInPhase = 0;
  int _totalPhaseSeconds = 0;
  VoidCallback? _pausedPhaseCompletion;

  String? _beforeMood;
  String? _afterMood;
  DateTime? _sessionStartTime;
  int _pauseCount = 0;

  // Loading state
  bool _isSaving = false;

  final BreathingService _breathingService = BreathingService();

  // Affirmations to show during breathing
  final List<String> _affirmations = [
    "You're doing great",
    "Each breath brings peace",
    "This moment is yours",
    "Feel the calm within",
    "Breathe in serenity",
  ];
  String _currentAffirmation = '';

  final List<Map<String, dynamic>> _breathingModules = [
    {
      'name': 'Diaphragmatic Breathing',
      'subtitle': 'Deep belly relaxation',
      'caption': 'Connect with your core breath',
      'color': AppColors.empathyOrange10,
      'accentColor': AppColors.empathyOrange70,
      'icon': Iconsax.wind_2,
      'emoji': '🌬️',
      'description':
          'Focus on breathing deeply into your belly, allowing it to expand on inhale and contract on exhale.',
      'inhale': 4,
      'hold1': 0,
      'exhale': 6,
      'hold2': 0,
    },
    {
      'name': 'Box Breathing',
      'subtitle': '4-4-4-4 technique',
      'caption': 'Find your mental clarity',
      'color': AppColors.empathyOrange20,
      'accentColor': AppColors.empathyOrange80,
      'icon': Iconsax.box,
      'emoji': '⚡',
      'description':
          'Equal duration for inhale, hold, exhale, and hold. Used by athletes and Navy SEALs for focus.',
      'inhale': 4,
      'hold1': 4,
      'exhale': 4,
      'hold2': 4,
    },
    {
      'name': '4-7-8 Breathing',
      'subtitle': 'Sleep & relaxation',
      'caption': 'Drift into peaceful rest',
      'color': AppColors.empathyOrange10,
      'accentColor': AppColors.empathyOrange60,
      'icon': Iconsax.moon,
      'emoji': '🌙',
      'description':
          'Inhale for 4, hold for 7, exhale for 8. Promotes deep relaxation and helps with sleep.',
      'inhale': 4,
      'hold1': 7,
      'exhale': 8,
      'hold2': 0,
    },
    {
      'name': 'Pursed-Lip Breathing',
      'subtitle': 'Gentle release',
      'caption': 'Let tension melt away',
      'color': AppColors.empathyOrange20,
      'accentColor': AppColors.empathyOrange70,
      'icon': Iconsax.sun_1,
      'emoji': '☀️',
      'description':
          'Inhale through nose, exhale slowly through pursed lips. Reduces anxiety and improves focus.',
      'inhale': 4,
      'hold1': 0,
      'exhale': 8,
      'hold2': 0,
    },
  ];

  @override
  void initState() {
    super.initState();

    // Open specific exercise if provided
    if (widget.initialExerciseIndex != null) {
      _openExercise = widget.initialExerciseIndex;
    }

    // Breathing animation with sine curve for natural feel
    _breatheController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _breatheAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _breatheController, curve: Curves.easeInOutSine),
    );

    // Floating background particles animation
    _floatingController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat(reverse: true);

    // Glow pulse animation for breathing circle
    _glowController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    // Text fade animation
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Random affirmation
    _affirmations.shuffle();
    _currentAffirmation = _affirmations.first;
  }

  @override
  void dispose() {
    _breatheController.dispose();
    _floatingController.dispose();
    _glowController.dispose();
    _fadeController.dispose();
    _sessionTimer?.cancel();
    super.dispose();
  }

  void _startBreathingSession() async {
    // Show before mood dialog
    final beforeMood = await _showMoodDialog('Before Exercise');
    if (beforeMood == null) return;

    setState(() {
      _beforeMood = beforeMood;
      _sessionActive = true;
      _currentCycle = 0;
      _isPaused = false;
      _sessionStartTime = DateTime.now();
      _pauseCount = 0;
    });

    _runBreathingCycle();
  }

  void _runBreathingCycle() {
    if (!_sessionActive || _isPaused || _currentCycle >= _totalCycles) {
      if (_currentCycle >= _totalCycles) {
        _endSession();
      }
      return;
    }

    final module = _breathingModules[_openExercise!];
    final inhale = module['inhale'] as int;
    final hold1 = module['hold1'] as int;
    final exhale = module['exhale'] as int;
    final hold2 = module['hold2'] as int;

    setState(() {
      _currentCycle++;
      // Rotate affirmation every 2 cycles
      if (_currentCycle % 2 == 0 && _currentCycle > 1) {
        _affirmations.shuffle();
        _currentAffirmation = _affirmations.first;
      }
    });

    // Inhale phase
    _executePhase(
      'Inhale...',
      inhale,
      () {
        _fadeController.forward(from: 0.0);
        _breatheController.duration = Duration(seconds: inhale);
        _breatheController.forward(from: 0.0);
      },
      () {
        // Hold after inhale
        if (hold1 > 0) {
          _executePhase('Hold...', hold1, null, () {
            // Exhale phase
            _executePhase(
              'Exhale...',
              exhale,
              () {
                _breatheController.duration = Duration(seconds: exhale);
                _breatheController.reverse(from: 1.0);
              },
              () {
                // Hold after exhale
                if (hold2 > 0) {
                  _executePhase('Hold...', hold2, null, () {
                    _runBreathingCycle(); // Next cycle
                  });
                } else {
                  _runBreathingCycle(); // Next cycle
                }
              },
            );
          });
        } else {
          // Exhale phase (no hold1)
          _executePhase(
            'Exhale...',
            exhale,
            () {
              _breatheController.duration = Duration(seconds: exhale);
              _breatheController.reverse(from: 1.0);
            },
            () {
              // Hold after exhale
              if (hold2 > 0) {
                _executePhase('Hold...', hold2, null, () {
                  _runBreathingCycle(); // Next cycle
                });
              } else {
                _runBreathingCycle(); // Next cycle
              }
            },
          );
        }
      },
    );
  }

  void _executePhase(
    String phase,
    int duration,
    VoidCallback? animation,
    VoidCallback onComplete,
  ) {
    setState(() {
      _currentPhase = phase;
      _remainingSeconds = duration;
      _elapsedSecondsInPhase = 0;
      _totalPhaseSeconds = duration;
      _pausedPhaseCompletion = onComplete;
    });
    animation?.call();

    _sessionTimer?.cancel();

    // Update countdown every second
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sessionActive && !_isPaused) {
        _elapsedSecondsInPhase++;
        setState(() {
          _remainingSeconds = duration - _elapsedSecondsInPhase;
        });

        if (_elapsedSecondsInPhase >= duration) {
          timer.cancel();
          _pausedPhaseCompletion = null;
          onComplete();
        }
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _pauseCount++;
        _breatheController.stop();
        _sessionTimer?.cancel();
      } else {
        // Resume from where we paused
        if (_pausedPhaseCompletion != null && _totalPhaseSeconds > 0) {
          // Calculate how much of the original animation has completed
          final double animationProgress =
              _elapsedSecondsInPhase / _totalPhaseSeconds;

          // Resume the breathing animation from current position
          if (_currentPhase.contains('Inhale')) {
            _breatheController.duration = Duration(seconds: _remainingSeconds);
            _breatheController.forward(from: animationProgress);
          } else if (_currentPhase.contains('Exhale')) {
            _breatheController.duration = Duration(seconds: _remainingSeconds);
            _breatheController.reverse(from: 1.0 - animationProgress);
          }

          // Continue the timer from where it was
          _sessionTimer?.cancel();
          _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
            if (_sessionActive && !_isPaused) {
              _elapsedSecondsInPhase++;
              setState(() {
                _remainingSeconds = _totalPhaseSeconds - _elapsedSecondsInPhase;
              });

              if (_elapsedSecondsInPhase >= _totalPhaseSeconds) {
                timer.cancel();
                final completion = _pausedPhaseCompletion;
                _pausedPhaseCompletion = null;
                completion?.call();
              }
            }
          });
        } else {
          // Fallback if phase completion callback is lost
          _runBreathingCycle();
        }
      }
    });
  }

  // Get dynamic background color based on breathing phase (using orange tones only)
  Color _getPhaseColor() {
    if (!_sessionActive) {
      return _breathingModules[_openExercise!]['color'];
    }

    if (_currentPhase.contains('Inhale')) {
      // Light warm orange for inhale (calming, energizing)
      return AppColors.empathyOrange20; // Soft peach
    } else if (_currentPhase.contains('Hold')) {
      // Deep rich orange for hold (focus, grounding)
      return AppColors.empathyOrange90; // Deep burnt orange
    } else if (_currentPhase.contains('Exhale')) {
      // Medium vibrant orange for exhale (releasing, warmth)
      return AppColors.empathyOrange60; // Vibrant orange
    }
    return _breathingModules[_openExercise!]['color'];
  }

  void _endSession() async {
    if (_isSaving) return; // Prevent multiple saves

    _sessionTimer?.cancel();
    _breatheController.reset();

    setState(() {
      _sessionActive = false;
      _isSaving = true;
    });

    try {
      // Show after mood dialog
      final afterMood = await _showMoodDialog('After Exercise');
      if (afterMood != null) {
        setState(() => _afterMood = afterMood);

        // Save to Firebase
        if (_sessionStartTime != null && _beforeMood != null) {
          try {
            final module = _breathingModules[_openExercise!];
            await _breathingService.saveBreathingExercise(
              technique: module['name'],
              beforeMood: _beforeMood!,
              afterMood: afterMood,
              startTime: _sessionStartTime!,
              endTime: DateTime.now(),
              roundsCompleted: _currentCycle,
              totalRounds: _totalCycles,
              pausedTimes: _pauseCount,
              voiceGuidanceEnabled: false,
              backgroundSound: null,
              completed: _currentCycle >= _totalCycles,
            );
          } catch (e) {
            print('Error saving breathing exercise: $e');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Error saving exercise. Please try again.'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        }

        _showSessionSummary();
      } else {
        // User cancelled mood dialog, reset state
        setState(() {
          _sessionActive = false;
          _isSaving = false;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<String?> _showMoodDialog(String title) async {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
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

  void _showSessionSummary() {
    final module = _breathingModules[_openExercise!];

    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.3),
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.empathyOrange10, AppColors.empathyOrange20],
            ),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Celebration icon
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppColors.empathyOrange10,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.empathyOrange60.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Iconsax.medal_star5,
                    size: 52,
                    color: AppColors.empathyOrange70,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Excellent Work!',
                style: GoogleFonts.urbanist(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.empathyOrange90,
                  letterSpacing: -0.8,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'You completed $_currentCycle rounds of\n${module['name']}',
                style: GoogleFonts.urbanist(
                  fontSize: 16,
                  color: AppColors.empathyOrange80,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              // Mood journey card flat
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.empathyOrange70.withOpacity(0.2),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildMoodIcon(_beforeMood!),
                        const SizedBox(width: 20),
                        Icon(
                          Iconsax.arrow_right_1,
                          color: AppColors.empathyOrange70,
                          size: 28,
                        ),
                        const SizedBox(width: 20),
                        _buildMoodIcon(_afterMood!),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Your breath brought you peace',
                      style: GoogleFonts.urbanist(
                        fontSize: 15,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                        color: AppColors.empathyOrange70,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              _buildStyledButton(
                label: 'Continue Your Journey',
                onPressed: _isSaving
                    ? null
                    : () {
                        Navigator.pop(context);
                        setState(() {
                          _openExercise = null;
                          _beforeMood = null;
                          _afterMood = null;
                          _currentCycle = 0;
                        });
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMoodIcon(String mood) {
    String emoji;
    switch (mood) {
      case 'Calm':
        emoji = '';
        break;
      case 'Happy':
        emoji = '';
        break;
      case 'Sad':
        emoji = '';
        break;
      case 'Anxious':
        emoji = '';
        break;
      case 'Stressed':
        emoji = '';
        break;
      case 'Tired':
        emoji = '';
        break;
      case 'Energized':
        emoji = '';
        break;
      case 'Peaceful':
        emoji = '';
        break;
      case 'Overwhelmed':
        emoji = '';
        break;
      case 'Focused':
        emoji = '';
        break;
      case 'Neutral':
      default:
        emoji = '';
    }
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(child: Text(emoji, style: const TextStyle(fontSize: 28))),
    );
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

          _openExercise == null
              ? _buildToolSelection()
              : _buildBreathingSession(),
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
            opacity: 0.15,
            child: SvgPicture.asset(
              'assets/Group_2.svg',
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
                itemCount: _breathingModules.length,
                itemBuilder: (context, index) {
                  return _buildToolCard(_breathingModules[index], index);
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
                opacity: 0.15,
                child: SvgPicture.asset(
                  'assets/doodle_2.svg',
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
                          color: AppColors.empathyOrange70.withOpacity(0.3),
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
                        color: AppColors.empathyOrange80,
                        size: 20,
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Title
                  Text(
                    'Breathing Exercises',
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
                    'Take a moment to find your calm',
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

  Widget _buildToolCard(Map<String, dynamic> tool, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _openExercise = index),
          borderRadius: BorderRadius.circular(20),
          splashColor: AppColors.empathyOrange70.withOpacity(0.1),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.empathyOrange70.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                // Flat icon container
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.empathyOrange10,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.empathyOrange60.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    tool['icon'] as IconData,
                    color: AppColors.empathyOrange70,
                    size: 26,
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
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.empathyOrange90,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tool['subtitle'] as String,
                        style: GoogleFonts.urbanist(
                          fontSize: 14,
                          color: AppColors.empathyOrange70,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0,
                        ),
                      ),
                    ],
                  ),
                ),
                // Arrow with Iconsax
                Icon(
                  Iconsax.arrow_right_3,
                  color: AppColors.empathyOrange70,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBreathingSession() {
    final module = _breathingModules[_openExercise!];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
      color: _getPhaseColor(),
      child: Stack(
        children: [
          // Subtle doodle background
          Positioned.fill(
            child: Opacity(
              opacity: 0.03,
              child: CustomPaint(painter: _DoodleBackgroundPainter()),
            ),
          ),

          // Back button (visible on both pre-session and active session)
          Positioned(
            top: 16,
            left: 16,
            child: SafeArea(
              child: GestureDetector(
                onTap: () {
                  if (_sessionActive) {
                    // Show confirmation dialog for active session
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        title: Text(
                          'End Session?',
                          style: GoogleFonts.urbanist(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: AppColors.empathyOrange90,
                          ),
                        ),
                        content: Text(
                          'Are you sure you want to end this breathing session?',
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            color: AppColors.empathyOrange80,
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              'Cancel',
                              style: GoogleFonts.urbanist(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.empathyOrange70,
                              ),
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);
                              setState(() {
                                _sessionTimer?.cancel();
                                _breatheController.reset();
                                _sessionActive = false;
                                _openExercise = null;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.empathyOrange70,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'End Session',
                              style: GoogleFonts.urbanist(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  } else {
                    setState(() {
                      _openExercise = null;
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.empathyOrange10,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.empathyOrange70.withOpacity(0.25),

                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Iconsax.arrow_left,
                    color: AppColors.empathyOrange90,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),

          // Phase indicator at top center
          if (_sessionActive)
            Positioned(
              top: 16,
              right: 16,
              child: SafeArea(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.empathyOrange10,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: AppColors.empathyOrange70.withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _currentPhase.contains('Inhale')
                              ? Iconsax.arrow_up_1
                              : _currentPhase.contains('Hold')
                              ? Iconsax.pause
                              : Iconsax.arrow_down,
                          color: AppColors.empathyOrange80,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          module['name'],
                          style: GoogleFonts.urbanist(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.empathyOrange90,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // Main content
          Column(
            children: [
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!_sessionActive) ...[
                        // Pre-session view - flat design
                        TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 600),
                          tween: Tween(begin: 0.0, end: 1.0),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: 0.8 + (0.2 * value),
                              child: Opacity(opacity: value, child: child),
                            );
                          },
                          child: Column(
                            children: [
                              // Emoji circle flat bordered
                              Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: AppColors.empathyOrange10,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.empathyOrange60
                                        .withOpacity(0.3),
                                    width: 2,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    module['emoji'],
                                    style: const TextStyle(fontSize: 56),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 40),
                              // Description card flat bordered
                              Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 40,
                                ),
                                padding: const EdgeInsets.all(32),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                    color: AppColors.empathyOrange70
                                        .withOpacity(0.2),
                                    width: 1.5,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      module['name'],
                                      style: GoogleFonts.urbanist(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.empathyOrange90,
                                        height: 1.2,
                                        letterSpacing: -0.5,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      module['description'],
                                      style: GoogleFonts.urbanist(
                                        fontSize: 16,
                                        color: AppColors.empathyOrange70,
                                        fontWeight: FontWeight.w500,
                                        height: 1.6,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 48),
                              // Start button pill-shaped
                              GestureDetector(
                                onTap: _startBreathingSession,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 56,
                                    vertical: 20,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.empathyOrange70,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: AppColors.empathyOrange80
                                          .withOpacity(0.3),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Start Session',
                                        style: GoogleFonts.urbanist(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          letterSpacing: -0.3,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Icon(
                                        Iconsax.play_circle5,
                                        size: 26,
                                        color: Colors.white,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        // Active breathing session - flat animated circle
                        const Spacer(flex: 2),
                        AnimatedBuilder(
                          animation: _breatheAnimation,
                          builder: (context, child) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Breathing circle flat bordered
                                Container(
                                  width: 280 * _breatheAnimation.value,
                                  height: 280 * _breatheAnimation.value,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: _currentPhase.contains('Inhale')
                                        ? AppColors.empathyOrange40
                                        : _currentPhase.contains('Hold')
                                        ? AppColors.empathyOrange90
                                        : AppColors.empathyOrange70,
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.3),
                                      width: 3,
                                    ),
                                  ),
                                  child: Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '$_remainingSeconds',
                                          style: GoogleFonts.urbanist(
                                            fontSize: 72,
                                            fontWeight: FontWeight.w300,
                                            color: AppColors.optimisticGray10,
                                            height: 1.0,
                                          ),
                                        ),
                                        Text(
                                          'sec',
                                          style: GoogleFonts.urbanist(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: AppColors.optimisticGray10
                                                .withOpacity(0.7),
                                            letterSpacing: 1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 60),
                        // Phase text flat bordered
                        FadeTransition(
                          opacity: _fadeController,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 48,
                              vertical: 20,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.empathyOrange70.withOpacity(
                                  0.3,
                                ),
                                width: 2,
                              ),
                            ),
                            child: Text(
                              _currentPhase,
                              style: GoogleFonts.urbanist(
                                fontSize: 36,
                                fontWeight: FontWeight.w800,
                                color: AppColors.empathyOrange80,
                                letterSpacing: -0.8,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Progress indicator flat bordered
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 28,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.95),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.4),
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            'Cycle $_currentCycle of $_totalCycles',
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.empathyOrange80,
                              letterSpacing: -0.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        // Affirmation text with white background
                        if (_currentCycle > 1)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 40),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              _currentAffirmation,
                              style: GoogleFonts.urbanist(
                                fontSize: 16,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        const Spacer(flex: 1),
                      ],
                    ],
                  ),
                ),
              ),
              if (_sessionActive)
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Pause/resume button with Iconsax
                        _buildActionButton(
                          label: _isPaused ? 'Resume' : 'Pause',
                          icon: _isPaused ? Iconsax.play : Iconsax.pause,
                          onPressed: _togglePause,
                        ),
                        // End button with Iconsax
                        _buildActionButton(
                          label: 'End Session',
                          icon: Iconsax.stop_circle,
                          onPressed: _isSaving ? null : _endSession,
                          isDisabled: _isSaving,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // Styled button widget - pill shaped
  Widget _buildStyledButton({
    required String label,
    required Function()? onPressed,
  }) {
    final isDisabled = onPressed == null || _isSaving;

    return GestureDetector(
      onTap: isDisabled ? null : onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 18),
        decoration: BoxDecoration(
          color: isDisabled
              ? AppColors.empathyOrange60.withOpacity(0.5)
              : AppColors.empathyOrange70,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isDisabled
                ? AppColors.empathyOrange70.withOpacity(0.3)
                : AppColors.empathyOrange80.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: _isSaving
            ? Row(
                mainAxisSize: MainAxisSize.min,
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
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              )
            : Text(
                label,
                style: GoogleFonts.urbanist(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
              ),
      ),
    );
  }

  // Action button widget - pill shaped
  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Function()? onPressed,
    bool isDisabled = false,
  }) {
    return GestureDetector(
      onTap: isDisabled ? null : onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        decoration: BoxDecoration(
          color: isDisabled ? Colors.white.withOpacity(0.5) : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withOpacity(0.4), width: 1.5),
        ),
        child: isDisabled && _isSaving
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.empathyOrange70,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Saving...',
                    style: GoogleFonts.urbanist(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.empathyOrange70,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    color: isDisabled
                        ? AppColors.empathyOrange60.withOpacity(0.5)
                        : AppColors.empathyOrange80,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    label,
                    style: GoogleFonts.urbanist(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: isDisabled
                          ? AppColors.empathyOrange60.withOpacity(0.5)
                          : AppColors.empathyOrange80,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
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

    final random = math.Random(123); // Fixed seed for consistent patterns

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

// Curved header painter with gradient shader
class _CurvedHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [AppColors.empathyOrange60, AppColors.empathyOrange80],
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
