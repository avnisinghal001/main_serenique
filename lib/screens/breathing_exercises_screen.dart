import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import '../services/breathing_service.dart';
import 'dart:async';
import 'dart:math' as math;

class BreathingExercisesScreen extends StatefulWidget {
  final int? initialExerciseIndex;
  
  const BreathingExercisesScreen({super.key, this.initialExerciseIndex});

  @override
  State<BreathingExercisesScreen> createState() => _BreathingExercisesScreenState();
}

class _BreathingExercisesScreenState extends State<BreathingExercisesScreen> with TickerProviderStateMixin {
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
      'color': const Color(0xFFC8E6C9), // Medium green for better contrast
      'icon': Icons.air_rounded,
      'emoji': '',
      'description': 'Focus on breathing deeply into your belly, allowing it to expand on inhale and contract on exhale.',
      'inhale': 4,
      'hold1': 0,
      'exhale': 6,
      'hold2': 0,
    },
    {
      'name': 'Box Breathing',
      'subtitle': '4-4-4-4 technique',
      'caption': 'Find your mental clarity',
      'color': const Color(0xFFFFF59D), // Brighter yellow for better contrast
      'icon': Icons.crop_square_rounded,
      'emoji': '',
      'description': 'Equal duration for inhale, hold, exhale, and hold. Used by athletes and Navy SEALs for focus.',
      'inhale': 4,
      'hold1': 4,
      'exhale': 4,
      'hold2': 4,
    },
    {
      'name': '4-7-8 Breathing',
      'subtitle': 'Sleep & relaxation',
      'caption': 'Drift into peaceful rest',
      'color': const Color(0xFFB2DFDB), // Deeper mint for better contrast
      'icon': Icons.nightlight_round,
      'emoji': '',
      'description': 'Inhale for 4, hold for 7, exhale for 8. Promotes deep relaxation and helps with sleep.',
      'inhale': 4,
      'hold1': 7,
      'exhale': 8,
      'hold2': 0,
    },
    {
      'name': 'Pursed-Lip Breathing',
      'subtitle': 'Gentle release',
      'caption': 'Let tension melt away',
      'color': AppColors.lightBeige, // Beige
      'icon': Icons.wb_twilight_rounded,
      'emoji': '',
      'description': 'Inhale through nose, exhale slowly through pursed lips. Reduces anxiety and improves focus.',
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
    _executePhase('Inhale...', inhale, () {
      _fadeController.forward(from: 0.0);
      _breatheController.duration = Duration(seconds: inhale);
      _breatheController.forward(from: 0.0);
    }, () {
      // Hold after inhale
      if (hold1 > 0) {
        _executePhase('Hold...', hold1, null, () {
          // Exhale phase
          _executePhase('Exhale...', exhale, () {
            _breatheController.duration = Duration(seconds: exhale);
            _breatheController.reverse(from: 1.0);
          }, () {
            // Hold after exhale
            if (hold2 > 0) {
              _executePhase('Hold...', hold2, null, () {
                _runBreathingCycle(); // Next cycle
              });
            } else {
              _runBreathingCycle(); // Next cycle
            }
          });
        });
      } else {
        // Exhale phase (no hold1)
        _executePhase('Exhale...', exhale, () {
          _breatheController.duration = Duration(seconds: exhale);
          _breatheController.reverse(from: 1.0);
        }, () {
          // Hold after exhale
          if (hold2 > 0) {
            _executePhase('Hold...', hold2, null, () {
              _runBreathingCycle(); // Next cycle
            });
          } else {
            _runBreathingCycle(); // Next cycle
          }
        });
      }
    });
  }

  void _executePhase(String phase, int duration, VoidCallback? animation, VoidCallback onComplete) {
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
          final double animationProgress = _elapsedSecondsInPhase / _totalPhaseSeconds;
          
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

  void _endSession() async {
    _sessionTimer?.cancel();
    _breatheController.reset();
    
    setState(() => _sessionActive = false);
    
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
            voiceGuidanceEnabled: false, // Can be added as a feature later
            backgroundSound: null, // Can be added as a feature later
            completed: _currentCycle >= _totalCycles,
          );
        } catch (e) {
          print('Error saving breathing exercise: $e');
        }
      }
      
      _showSessionSummary();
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
            color: module['color'],
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Celebration emoji
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text('', style: TextStyle(fontSize: 40)),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Beautiful!',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: AppColors.darkGreen,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'You completed $_currentCycle rounds of\n${module['name']}',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  color: AppColors.deepGreen.withOpacity(0.8),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              // Mood journey card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.8),
                    width: 2,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildMoodIcon(_beforeMood!),
                        const SizedBox(width: 16),
                        Icon(Icons.arrow_forward_rounded, color: AppColors.sageGreen, size: 24),
                        const SizedBox(width: 16),
                        _buildMoodIcon(_afterMood!),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Your breath brought you peace',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        color: AppColors.deepGreen.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _openExercise = null;
                    _beforeMood = null;
                    _afterMood = null;
                    _currentCycle = 0;
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.darkGreen,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Continue Your Journey',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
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
      child: Center(
        child: Text(emoji, style: const TextStyle(fontSize: 28)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: _openExercise != null ? null : AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(Icons.arrow_back_rounded, color: AppColors.darkGreen, size: 20),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: null,
      ),
      body: Stack(
        children: [
          // Animated gradient background
          _buildAnimatedBackground(),
          
          // Floating particles
          _buildFloatingParticles(),
          
          // Content
          SafeArea(
            child: _openExercise == null ? _buildModuleCards() : _buildBreathingSession(),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 800),
      decoration: BoxDecoration(
        color: _openExercise != null
            ? _breathingModules[_openExercise!]['color']
            : AppColors.lightBeige,
      ),
    );
  }

  Widget _buildFloatingParticles() {
    return AnimatedBuilder(
      animation: _floatingController,
      builder: (context, child) {
        return CustomPaint(
          painter: _FloatingParticlesPainter(_floatingController.value),
          child: Container(),
        );
      },
    );
  }

  Widget _buildModuleCards() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcoming header
          Text(
            'Welcome back',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: AppColors.darkGreen.withOpacity(0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ready to take a\ncalming breath?',
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: AppColors.darkGreen,
              height: 1.2,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Choose your breathing technique',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.darkGreen.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 32),
          ..._breathingModules.asMap().entries.map((entry) {
            return _buildModuleCard(entry.key, entry.value);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildModuleCard(int index, Map<String, dynamic> module) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 20 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              setState(() => _openExercise = index);
            },
            borderRadius: BorderRadius.circular(24),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: module['color'],
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Icon with emoji
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        module['emoji'],
                        style: const TextStyle(fontSize: 32),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          module['name'],
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          module['subtitle'],
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.deepGreen,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          module['caption'],
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.darkGreen.withOpacity(0.7),
                            fontStyle: FontStyle.italic,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.darkGreen,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBreathingSession() {
    final module = _breathingModules[_openExercise!];
    
    return Stack(
      children: [
        // Back button
        Positioned(
          top: 16,
          left: 16,
          child: SafeArea(
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.arrow_back_rounded, color: AppColors.darkGreen, size: 20),
              ),
              onPressed: () {
                setState(() {
                  _sessionTimer?.cancel();
                  _breatheController.reset();
                  _sessionActive = false;
                  _openExercise = null;
                });
              },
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
                      // Pre-session view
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
                            // Module emoji
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.5),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.3),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Text(
                                  module['emoji'],
                                  style: const TextStyle(fontSize: 50),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 40),
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.6),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    module['name'],
                                    style: GoogleFonts.poppins(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.darkGreen,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    module['description'],
                                    style: GoogleFonts.poppins(
                                      fontSize: 15,
                                      color: AppColors.deepGreen.withOpacity(0.8),
                                      height: 1.6,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40),
                            ElevatedButton(
                              onPressed: _startBreathingSession,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.darkGreen,
                                padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 18),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                elevation: 8,
                                shadowColor: Colors.black.withOpacity(0.2),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Breathe with Me',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(Icons.air_rounded, size: 24),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      // Active breathing session - Animated breathing orb
                      AnimatedBuilder(
                        animation: Listenable.merge([_breatheAnimation, _glowController]),
                        builder: (context, child) {
                          final glowIntensity = 0.5 + (_glowController.value * 0.3);
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              // Outer glow rings
                              ...List.generate(3, (index) {
                                final scale = 1.0 + ((1 - _breatheAnimation.value) * (index + 1) * 0.15);
                                return Container(
                                  width: 220 * scale,
                                  height: 220 * scale,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.darkGreen.withOpacity(0.2 / (index + 1)),
                                      width: 3,
                                    ),
                                  ),
                                );
                              }),
                              // Main breathing circle
                              Container(
                                width: 220 * _breatheAnimation.value,
                                height: 220 * _breatheAnimation.value,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      Colors.white.withOpacity(0.9),
                                      Colors.white.withOpacity(0.6),
                                      Colors.white.withOpacity(0.2),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(glowIntensity),
                                      blurRadius: 60 * _breatheAnimation.value,
                                      spreadRadius: 20 * _breatheAnimation.value,
                                    ),
                                  ],
                                ),
                              ),
                              // Inner orb
                              Container(
                                width: 120 * _breatheAnimation.value,
                                height: 120 * _breatheAnimation.value,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.white.withOpacity(0.6),
                                      blurRadius: 40,
                                      spreadRadius: 10,
                                    ),
                                  ],
                                ),
                              ),
                              // Timer display in center
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$_remainingSeconds',
                                    style: GoogleFonts.poppins(
                                      fontSize: 72,
                                      fontWeight: FontWeight.w300,
                                      color: AppColors.darkGreen,
                                      height: 1.0,
                                    ),
                                  ),
                                  Text(
                                    'sec',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.darkGreen.withOpacity(0.7),
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 70),
                      // Phase text with fade animation
                      FadeTransition(
                        opacity: _fadeController,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            _currentPhase,
                            style: GoogleFonts.poppins(
                              fontSize: 32,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkGreen,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Progress indicator
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: AppColors.darkGreen.withOpacity(0.2),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          'Cycle $_currentCycle of $_totalCycles',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkGreen,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Affirmation text
                      if (_currentCycle > 1)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 40),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _currentAffirmation,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w500,
                              color: AppColors.deepGreen,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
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
                      ElevatedButton.icon(
                        onPressed: _togglePause,
                        icon: Icon(_isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded),
                        label: Text(_isPaused ? 'Resume' : 'Pause'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.9),
                          foregroundColor: AppColors.darkGreen,
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          elevation: 4,
                          shadowColor: Colors.black.withOpacity(0.2),
                        ),
                      ),
                      ElevatedButton.icon(
                        onPressed: _endSession,
                        icon: const Icon(Icons.stop_rounded),
                        label: const Text('End Session'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.9),
                          foregroundColor: AppColors.darkGreen,
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                          elevation: 4,
                          shadowColor: Colors.black.withOpacity(0.2),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// Custom painter for floating particles background
class _FloatingParticlesPainter extends CustomPainter {
  final double animationValue;

  _FloatingParticlesPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.sageGreen.withOpacity(0.1)
      ..style = PaintingStyle.fill;

    // Generate floating particles
    final random = math.Random(42); // Fixed seed for consistent positions
    for (int i = 0; i < 20; i++) {
      final x = size.width * random.nextDouble();
      final baseY = size.height * random.nextDouble();
      final floatDistance = 30 + (random.nextDouble() * 20);
      final y = baseY + (math.sin(animationValue * 2 * math.pi + i) * floatDistance);
      
      final radius = 2.0 + (random.nextDouble() * 4);
      final opacity = 0.3 + (math.sin(animationValue * 2 * math.pi + i * 0.5) * 0.3);
      
      paint.color = AppColors.sageGreen.withOpacity(opacity.clamp(0.1, 0.4));
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(_FloatingParticlesPainter oldDelegate) => true;
}
