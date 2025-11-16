import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import '../services/mindfulness_service.dart';
import 'dart:async';
import 'dart:math' as math;

class MindfulnessMeditationScreen extends StatefulWidget {
  final int? initialModuleIndex;
  
  const MindfulnessMeditationScreen({super.key, this.initialModuleIndex});

  @override
  State<MindfulnessMeditationScreen> createState() => _MindfulnessMeditationScreenState();
}

class _MindfulnessMeditationScreenState extends State<MindfulnessMeditationScreen> 
    with TickerProviderStateMixin {
  int? _openModule;
  bool _sessionActive = false;
  bool _isPaused = false;
  
  int _selectedDuration = 5; // minutes
  double _clockAngle = (5 / 60) * 2 * math.pi; // 5 minutes on the clock
  int _elapsedSeconds = 0;
  Timer? _sessionTimer;
  
  String? _beforeMood;
  String? _afterMood;
  String _reflection = '';
  
  // Session tracking
  DateTime? _sessionStartTime;
  int _pauseCount = 0;
  List<String> _guidanceStepsCompleted = [];
  int _currentStepIndex = 0;
  final MindfulnessService _mindfulnessService = MindfulnessService();
  
  late AnimationController _floatingController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _clockRotationController;
  
  final List<Map<String, dynamic>> _meditationModules = [
    {
      'name': 'Body Scan Meditation',
      'subtitle': 'Progressive relaxation',
      'caption': 'Release tension from head to toe',
      'color': const Color(0xFFE8F5E9), // Light green
      'icon': Icons.spa_outlined,
      'emoji': '',
      'description': 'Systematically focus on different parts of your body, releasing tension and promoting deep relaxation from head to toe.',
      'durationOptions': [5, 10, 15, 20],
      'audioSteps': [
        'Settle into a comfortable position...',
        'Focus on your breath, letting it flow naturally...',
        'Bring attention to the top of your head...',
        'Scan down through your face, releasing tension...',
        'Notice your neck and shoulders...',
        'Move awareness through your arms and hands...',
        'Bring attention to your chest and back...',
        'Feel your abdomen rising and falling...',
        'Scan through your hips and legs...',
        'Finally, notice your feet and toes...',
        'Take a moment to feel your whole body...',
      ],
    },
    {
      'name': 'Mindful Walking',
      'subtitle': 'Moving meditation',
      'caption': 'Connect with each step',
      'color': const Color(0xFFFFF9C4), // Soft yellow
      'icon': Icons.directions_walk,
      'emoji': '',
      'description': 'Practice awareness while walking, feeling each step, breath, and sensation as you move slowly and deliberately.',
      'durationOptions': [5, 10, 15, 20],
      'audioSteps': [
        'Stand comfortably, feeling grounded...',
        'Notice your weight distributed on both feet...',
        'Take a deep breath and prepare to walk...',
        'Lift your right foot slowly and mindfully...',
        'Feel the movement through your leg...',
        'Place your foot down with awareness...',
        'Notice the sensation of contact...',
        'Now lift your left foot...',
        'Continue this rhythm, step by step...',
        'Feel the rhythm of your breath with each step...',
        'Stay present with every movement...',
      ],
    },
    {
      'name': 'Mindful Eating',
      'subtitle': 'Sensory awareness',
      'caption': 'Savor each moment',
      'color': const Color(0xFFFFE0B2), // Soft orange
      'icon': Icons.restaurant_menu,
      'emoji': '',
      'description': 'Engage all your senses while eating, appreciating colors, textures, aromas, and flavors with complete presence.',
      'durationOptions': [5, 10, 15],
      'audioSteps': [
        'Place your food in front of you...',
        'Take a moment to observe its appearance...',
        'Notice the colors, shapes, and textures...',
        'Bring the food close and smell its aroma...',
        'Take a small bite and pause...',
        'Feel the texture on your tongue...',
        'Notice the flavors as they unfold...',
        'Chew slowly and deliberately...',
        'Observe the sensations of swallowing...',
        'Feel gratitude for this nourishment...',
        'Continue eating with full awareness...',
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    
    // Open specific module if provided
    if (widget.initialModuleIndex != null) {
      _openModule = widget.initialModuleIndex;
    }
    
    _floatingController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();
    
    _pulseController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _clockRotationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _floatingController.dispose();
    _pulseController.dispose();
    _clockRotationController.dispose();
    _sessionTimer?.cancel();
    super.dispose();
  }

  void _startMeditation() async {
    // Show before mood dialog
    final beforeMood = await _showMoodDialog('Before Meditation');
    if (beforeMood == null) return;
    
    setState(() {
      _beforeMood = beforeMood;
      _sessionActive = true;
      _isPaused = false;
      _elapsedSeconds = 0;
      _sessionStartTime = DateTime.now();
      _pauseCount = 0;
      _guidanceStepsCompleted = [];
      _currentStepIndex = 0;
    });
    
    _startTimer();
  }

  void _startTimer() {
    _sessionTimer?.cancel();
    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sessionActive && !_isPaused) {
        setState(() {
          _elapsedSeconds++;
          
          // Track guidance step progress
          final module = _meditationModules[_openModule!];
          final steps = module['audioSteps'] as List<String>;
          final totalSeconds = _selectedDuration * 60;
          final progress = _elapsedSeconds / totalSeconds;
          final stepIndex = (progress * steps.length).floor().clamp(0, steps.length - 1);
          
          if (stepIndex > _currentStepIndex) {
            _currentStepIndex = stepIndex;
            if (!_guidanceStepsCompleted.contains(steps[stepIndex])) {
              _guidanceStepsCompleted.add(steps[stepIndex]);
            }
          }
          
          // Check if session completed
          if (_elapsedSeconds >= _selectedDuration * 60) {
            _endSession();
          }
        });
      }
    });
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _pauseCount++;
      }
    });
  }

  void _endSession() async {
    _sessionTimer?.cancel();
    setState(() => _sessionActive = false);
    
    // Show after mood dialog
    final afterMood = await _showMoodDialog('After Meditation');
    if (afterMood != null) {
      setState(() => _afterMood = afterMood);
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
    final module = _meditationModules[_openModule!];
    final minutes = (_elapsedSeconds / 60).floor();
    final seconds = _elapsedSeconds % 60;
    
    // Mindful words based on session completion
    final completionRate = _elapsedSeconds / (_selectedDuration * 60);
    String mindfulMessage;
    String encouragement;
    
    if (completionRate >= 0.9) {
      mindfulMessage = "You've completed your practice with dedication and presence.";
      encouragement = "Your commitment to mindfulness brings peace to your day.";
    } else if (completionRate >= 0.5) {
      mindfulMessage = "Every moment of practice is valuable and meaningful.";
      encouragement = "You showed up for yourself today. That's what matters most.";
    } else {
      mindfulMessage = "Even a brief moment of mindfulness makes a difference.";
      encouragement = "Be gentle with yourself. Progress, not perfection.";
    }
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                module['color'] as Color,
                (module['color'] as Color).withOpacity(0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(28),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Celebration icon
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '',
                    style: const TextStyle(fontSize: 64),
                  ),
                ),
                const SizedBox(height: 20),
                
                Text(
                  'Session Complete',
                  style: GoogleFonts.poppins(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.darkGreen,
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Mindful message
                Text(
                  mindfulMessage,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.deepGreen.withOpacity(0.9),
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 28),
                
                // Time meditated card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.access_time,
                            color: AppColors.sageGreen,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Time Meditated',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.deepGreen.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '$minutes:${seconds.toString().padLeft(2, '0')}',
                        style: GoogleFonts.poppins(
                          fontSize: 48,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkGreen,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'minutes of presence',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.deepGreen.withOpacity(0.6),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Mood comparison
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Your Journey',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.deepGreen.withOpacity(0.7),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  'Before',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.deepGreen.withOpacity(0.7),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildMoodIcon(_beforeMood ?? 'Neutral'),
                                const SizedBox(height: 4),
                                Text(
                                  _beforeMood ?? 'Neutral',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: AppColors.deepGreen.withOpacity(0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward,
                            color: AppColors.sageGreen,
                            size: 24,
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  'After',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.deepGreen.withOpacity(0.7),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildMoodIcon(_afterMood ?? 'Neutral'),
                                const SizedBox(height: 4),
                                Text(
                                  _afterMood ?? 'Neutral',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    color: AppColors.deepGreen.withOpacity(0.7),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Encouragement message
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.sageGreen.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.sageGreen.withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: Text(
                    encouragement,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.w500,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Reflection input
                TextField(
                  decoration: InputDecoration(
                    hintText: 'How do you feel? Share your thoughts...',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 13,
                      color: AppColors.deepGreen.withOpacity(0.5),
                    ),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.7),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.all(16),
                    prefixIcon: Icon(
                      Icons.edit_note,
                      color: AppColors.sageGreen,
                    ),
                  ),
                  maxLines: 3,
                  style: GoogleFonts.poppins(fontSize: 14),
                  onChanged: (value) => _reflection = value,
                ),
                
                const SizedBox(height: 28),
                
                // Done button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      // Save meditation session to Firebase
                      if (_sessionStartTime != null && _beforeMood != null && _afterMood != null) {
                        final module = _meditationModules[_openModule!];
                        final steps = module['audioSteps'] as List<String>;
                        final completed = _elapsedSeconds >= (_selectedDuration * 60 * 0.9);
                        
                        try {
                          await _mindfulnessService.saveMindfulnessSession(
                            techniqueUsed: module['name'] as String,
                            startTime: _sessionStartTime!,
                            endTime: DateTime.now(),
                            durationMinutes: _selectedDuration,
                            actualDurationSeconds: _elapsedSeconds,
                            customDurationSet: true, // Clock allows custom durations
                            backgroundSound: null, // Can be added later
                            moodBefore: _beforeMood!,
                            moodAfter: _afterMood!,
                            reflectionNote: _reflection.isEmpty ? null : _reflection,
                            completed: completed,
                            pauseCount: _pauseCount,
                            guidanceStepsCompleted: _guidanceStepsCompleted,
                            currentStepReached: _currentStepIndex + 1,
                            totalSteps: steps.length,
                          );
                          
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Meditation session saved successfully!',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: AppColors.sageGreen,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        } catch (e) {
                          print('Error saving session: $e');
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Could not save session. Please check your connection.',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: Colors.red,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        }
                      }
                      
                      Navigator.of(context).pop();
                      setState(() {
                        _openModule = null;
                        _reflection = '';
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.sageGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                    ),
                    child: Text(
                      'Complete & Return',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
      body: _openModule == null
          ? _buildModuleSelection()
          : _buildMeditationSession(),
    );
  }

  Widget _buildModuleSelection() {
    return Stack(
      children: [
        // Animated background
        AnimatedBuilder(
          animation: _floatingController,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                color: AppColors.lightBeige,
              ),
              child: CustomPaint(
                painter: _FloatingParticlesPainter(_floatingController.value),
                size: Size.infinite,
              ),
            );
          },
        ),
        
        // Content
        SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          color: AppColors.darkGreen,
                          size: 20,
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Mindfulness Meditation',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          Text(
                            'Find peace in the present moment',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: AppColors.deepGreen.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // Welcome message
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.sageGreen.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text('', style: const TextStyle(fontSize: 32)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Choose a meditation practice to begin your mindfulness journey',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.deepGreen,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Modules list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  itemCount: _meditationModules.length,
                  itemBuilder: (context, index) {
                    return _buildModuleCard(_meditationModules[index], index);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModuleCard(Map<String, dynamic> module, int index) {
    return GestureDetector(
      onTap: () {
        setState(() => _openModule = index);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: module['color'],
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(16),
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
    );
  }

  Widget _buildMeditationSession() {
    final module = _meditationModules[_openModule!];
    
    return Stack(
      children: [
        // Animated background
        AnimatedBuilder(
          animation: _floatingController,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                color: module['color'],
              ),
              child: CustomPaint(
                painter: _FloatingParticlesPainter(_floatingController.value),
                size: Size.infinite,
              ),
            );
          },
        ),
        
        // Back button
        Positioned(
          top: 16,
          left: 16,
          child: SafeArea(
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(Icons.arrow_back_rounded, color: AppColors.darkGreen, size: 24),
              ),
              onPressed: () {
                if (_sessionActive) {
                  // Show confirmation dialog if session is active
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      title: Text('End Session?', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                      content: Text(
                        'Are you sure you want to end this meditation session?',
                        style: GoogleFonts.poppins(),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('Continue', style: GoogleFonts.poppins(color: AppColors.sageGreen)),
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _sessionTimer?.cancel();
                            setState(() {
                              _sessionActive = false;
                              _openModule = null;
                            });
                          },
                          child: Text('End Session', style: GoogleFonts.poppins(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                } else {
                  // Simply go back if not in active session
                  setState(() {
                    _openModule = null;
                    _selectedDuration = 5;
                    _clockAngle = (5 / 60) * 2 * math.pi;
                  });
                }
              },
            ),
          ),
        ),
        
        // Main content
        Column(
          children: [
            Expanded(
              child: Center(
                child: _sessionActive 
                    ? _buildActiveSession()
                    : _buildPreSession(),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPreSession() {
    final module = _meditationModules[_openModule!];
    
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 600),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * value),
          child: Opacity(
            opacity: value,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 80),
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
                  
                  // Module info
                  Container(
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
                  
                  const SizedBox(height: 32),
                  
                  // Interactive Clock Timer
                  Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.6),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Set Your Duration',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Rotate the hand to choose',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.deepGreen.withOpacity(0.7),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // Interactive Clock Widget
                        GestureDetector(
                          onPanUpdate: (details) {
                            // Calculate center of the clock (280x280 widget)
                            const clockSize = 280.0;
                            
                            // Calculate angle from center of clock
                            final dx = details.localPosition.dx - (clockSize / 2);
                            final dy = details.localPosition.dy - (clockSize / 2);
                            double angle = math.atan2(dy, dx) + math.pi / 2;
                            
                            // Normalize angle to 0-2π
                            if (angle < 0) angle += 2 * math.pi;
                            
                            // Convert angle to minutes (1-60 minutes, any value)
                            final totalMinutes = ((angle / (2 * math.pi)) * 60).round().clamp(1, 60);
                            
                            setState(() {
                              _clockAngle = angle;
                              _selectedDuration = totalMinutes;
                            });
                          },
                          child: _buildInteractiveClock(),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Duration display
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppColors.sageGreen,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.sageGreen.withOpacity(0.3),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Text(
                            '$_selectedDuration minutes',
                            style: GoogleFonts.poppins(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40),
                  
                  // Start button
                  ElevatedButton(
                    onPressed: _startMeditation,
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
                          'Start Meditation',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.spa, size: 24),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActiveSession() {
    final module = _meditationModules[_openModule!];
    final totalSeconds = _selectedDuration * 60;
    final progress = _elapsedSeconds / totalSeconds;
    final remainingSeconds = totalSeconds - _elapsedSeconds;
    final minutes = (remainingSeconds / 60).floor();
    final seconds = remainingSeconds % 60;
    
    // Get current step based on progress
    final steps = module['audioSteps'] as List<String>;
    final currentStepIndex = (progress * steps.length).floor().clamp(0, steps.length - 1);
    final currentStep = steps[currentStepIndex];
    
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(height: 80),
        
        // Pulsing meditation orb
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _pulseAnimation.value,
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withOpacity(0.9),
                      Colors.white.withOpacity(0.5),
                      Colors.white.withOpacity(0.1),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white.withOpacity(0.5),
                      blurRadius: 60,
                      spreadRadius: 20,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    module['emoji'],
                    style: const TextStyle(fontSize: 80),
                  ),
                ),
              ),
            );
          },
        ),
        
        const SizedBox(height: 60),
        
        // Timer display
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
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
            '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
            style: GoogleFonts.poppins(
              fontSize: 48,
              fontWeight: FontWeight.w300,
              color: AppColors.darkGreen,
            ),
          ),
        ),
        
        const SizedBox(height: 20),
        
        // Progress bar
        Container(
          width: 300,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 40),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.3),
            borderRadius: BorderRadius.circular(4),
          ),
          child: FractionallySizedBox(
            widthFactor: progress,
            alignment: Alignment.centerLeft,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.sageGreen,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        
        const SizedBox(height: 40),
        
        // Current guidance step
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 40),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.6),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            currentStep,
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: AppColors.deepGreen,
              height: 1.6,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        
        const SizedBox(height: 40),
        
        // Play/Pause button
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: _togglePause,
              icon: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  _isPaused ? Icons.play_arrow : Icons.pause,
                  size: 32,
                  color: AppColors.darkGreen,
                ),
              ),
            ),
            const SizedBox(width: 20),
            IconButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('End Session?', style: GoogleFonts.poppins()),
                    content: Text(
                      'Do you want to end this meditation session now?',
                      style: GoogleFonts.poppins(),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Continue', style: GoogleFonts.poppins()),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _endSession();
                        },
                        child: Text('End Now', style: GoogleFonts.poppins()),
                      ),
                    ],
                  ),
                );
              },
              icon: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.stop,
                  size: 32,
                  color: AppColors.darkGreen,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Build Interactive Clock Widget
  Widget _buildInteractiveClock() {
    return Container(
      width: 280,
      height: 280,
      child: CustomPaint(
        painter: _ClockTimerPainter(
          angle: _clockAngle,
          selectedMinutes: _selectedDuration,
        ),
      ),
    );
  }
}

// Custom Painter for Clock Timer
class _ClockTimerPainter extends CustomPainter {
  final double angle;
  final int selectedMinutes;

  _ClockTimerPainter({
    required this.angle,
    required this.selectedMinutes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 20;

    // Draw outer circle (clock face)
    final circlePaint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, circlePaint);

    // Draw clock border
    final borderPaint = Paint()
      ..color = AppColors.sageGreen.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, radius, borderPaint);

    // Draw darkened arc (selected duration)
    final arcPaint = Paint()
      ..color = AppColors.sageGreen.withOpacity(0.3)
      ..style = PaintingStyle.fill;
    
    final arcRect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(
      arcRect,
      -math.pi / 2, // Start at 12 o'clock
      angle,
      true,
      arcPaint,
    );

    // Draw hour marks
    for (int i = 0; i < 12; i++) {
      final hourAngle = (i * math.pi / 6) - math.pi / 2;
      final isMainMark = i % 3 == 0;
      
      final startRadius = radius - (isMainMark ? 15 : 10);
      final endRadius = radius - 5;
      
      final startX = center.dx + startRadius * math.cos(hourAngle);
      final startY = center.dy + startRadius * math.sin(hourAngle);
      final endX = center.dx + endRadius * math.cos(hourAngle);
      final endY = center.dy + endRadius * math.sin(hourAngle);
      
      final markPaint = Paint()
        ..color = AppColors.darkGreen.withOpacity(isMainMark ? 0.6 : 0.3)
        ..strokeWidth = isMainMark ? 3 : 2
        ..strokeCap = StrokeCap.round;
      
      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        markPaint,
      );
    }

    // Draw hour numbers (12, 3, 6, 9)
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );
    
    final hourNumbers = [
      {'hour': 12, 'angle': -math.pi / 2},
      {'hour': 3, 'angle': 0.0},
      {'hour': 6, 'angle': math.pi / 2},
      {'hour': 9, 'angle': math.pi},
    ];
    
    for (var hourData in hourNumbers) {
      final hour = hourData['hour'] as int;
      final hourAngle = hourData['angle'] as double;
      final textRadius = radius - 40;
      
      textPainter.text = TextSpan(
        text: '${hour * 5}', // Convert to minutes (12=60, 3=15, 6=30, 9=45)
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.darkGreen.withOpacity(0.7),
        ),
      );
      
      textPainter.layout();
      
      final textX = center.dx + textRadius * math.cos(hourAngle) - textPainter.width / 2;
      final textY = center.dy + textRadius * math.sin(hourAngle) - textPainter.height / 2;
      
      textPainter.paint(canvas, Offset(textX, textY));
    }

    // Draw clock hand
    final handLength = radius - 30;
    final handAngle = angle - math.pi / 2; // Convert to drawing coordinates
    
    final handEndX = center.dx + handLength * math.cos(handAngle);
    final handEndY = center.dy + handLength * math.sin(handAngle);
    
    // Hand shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.15)
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx + 2, center.dy + 2),
      Offset(handEndX + 2, handEndY + 2),
      shadowPaint,
    );
    
    // Hand line
    final handPaint = Paint()
      ..color = AppColors.sageGreen
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, Offset(handEndX, handEndY), handPaint);
    
    // Hand pointer (triangle at end)
    final pointerPath = Path();
    final pointerSize = 12.0;
    
    final perpAngle = handAngle + math.pi / 2;
    final tipX = handEndX + 8 * math.cos(handAngle);
    final tipY = handEndY + 8 * math.sin(handAngle);
    
    pointerPath.moveTo(tipX, tipY);
    pointerPath.lineTo(
      handEndX + pointerSize * math.cos(perpAngle),
      handEndY + pointerSize * math.sin(perpAngle),
    );
    pointerPath.lineTo(
      handEndX - pointerSize * math.cos(perpAngle),
      handEndY - pointerSize * math.sin(perpAngle),
    );
    pointerPath.close();
    
    final pointerPaint = Paint()
      ..color = AppColors.sageGreen
      ..style = PaintingStyle.fill;
    canvas.drawPath(pointerPath, pointerPaint);

    // Center dot
    final centerDotPaint = Paint()
      ..color = AppColors.darkGreen
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 8, centerDotPaint);
    
    // Center dot highlight
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(center.dx - 2, center.dy - 2), 3, highlightPaint);
  }

  @override
  bool shouldRepaint(_ClockTimerPainter oldDelegate) {
    return oldDelegate.angle != angle || oldDelegate.selectedMinutes != selectedMinutes;
  }
}

// Floating particles painter for ambient background
class _FloatingParticlesPainter extends CustomPainter {
  final double animationValue;
  
  _FloatingParticlesPainter(this.animationValue);
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;
    
    final random = math.Random(42); // Fixed seed for consistent particles
    
    for (int i = 0; i < 20; i++) {
      final x = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      final y = baseY + (math.sin(animationValue * 2 * math.pi + i) * 30);
      final radius = 2 + random.nextDouble() * 4;
      final opacity = 0.1 + random.nextDouble() * 0.3;
      
      paint.color = AppColors.sageGreen.withOpacity(opacity);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }
  
  @override
  bool shouldRepaint(_FloatingParticlesPainter oldDelegate) => true;
}
