import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import '../services/body_relaxation_service.dart';
import 'dart:async';
import 'dart:math' as math;

class BodyRelaxationScreen extends StatefulWidget {
  final int? initialToolIndex;
  
  const BodyRelaxationScreen({super.key, this.initialToolIndex});

  @override
  State<BodyRelaxationScreen> createState() => _BodyRelaxationScreenState();
}

class _BodyRelaxationScreenState extends State<BodyRelaxationScreen>
    with TickerProviderStateMixin {
  final BodyRelaxationService _relaxationService = BodyRelaxationService();
  
  int? _selectedTool;
  
  // Mood tracking
  String? _beforeMood;
  String? _afterMood;
  
  // Session tracking
  DateTime? _sessionStartTime;
  int _breathingCycles = 0; // For Wave Breathing
  
  // Body Mapping state
  Map<String, String> _bodyTensionMap = {}; // bodyPart -> tensionLevel
  
  // Wave Breathing state
  bool _breathingActive = false;
  String _breathingPhase = 'Inhale...';
  late AnimationController _waveController;
  late Animation<double> _waveAnimation;
  
  // Self-Hug state
  bool _selfHugActive = false;
  late AnimationController _hugController;
  
  // Floating background
  late AnimationController _floatingController;

  final List<Map<String, dynamic>> _tools = [
    {
      'name': 'Body Mapping',
      'subtitle': 'Visualize your tension',
      'icon': Icons.person_outline,
      'emoji': '',
      'color': const Color(0xFFB2DFDB), // Soft teal
      'description': 'Tap on body areas to identify and release tension. Color-code how each part feels.',
    },
    {
      'name': 'Wave Breathing',
      'subtitle': 'Breathe with the ocean',
      'icon': Icons.waves,
      'emoji': '',
      'color': const Color(0xFFB3E5FC), // Soft blue
      'description': 'Follow the gentle wave animation to regulate your breath and calm your nervous system.',
    },
    {
      'name': 'Self-Hug',
      'subtitle': 'Closed loop connection',
      'icon': Icons.favorite_outline,
      'emoji': '',
      'color': const Color(0xFFFFF9C4), // Soft yellow
      'description': 'Practice gentle self-soothing through bilateral stimulation and self-compassion.',
    },
  ];

  @override
  void initState() {
    super.initState();
    
    // Open specific tool if provided
    if (widget.initialToolIndex != null) {
      _selectedTool = widget.initialToolIndex;
    }
    
    _floatingController = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat();
    
    _waveController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    
    _waveAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.easeInOut),
    );
    
    _hugController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _floatingController.dispose();
    _waveController.dispose();
    _hugController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _selectedTool == null
          ? _buildToolSelection()
          : _buildToolScreen(),
    );
  }

  Widget _buildToolSelection() {
    return Stack(
      children: [
        // Animated background
        AnimatedBuilder(
          animation: _floatingController,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFE8F5E9),
                    const Color(0xFFE0F2F1),
                  ],
                ),
              ),
              child: CustomPaint(
                painter: _FloatingParticlesPainter(_floatingController.value),
                size: Size.infinite,
              ),
            );
          },
        ),
        
        SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.arrow_back_rounded, color: AppColors.darkGreen),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Body Relaxation Tools',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          Text(
                            'Reconnect with your body',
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
              
              // Tools list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  itemCount: _tools.length,
                  itemBuilder: (context, index) {
                    return _buildToolCard(_tools[index], index);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToolCard(Map<String, dynamic> tool, int index) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 400 + (index * 100)),
      tween: Tween(begin: 0.0, end: 1.0),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 30 * (1 - value)),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        child: InkWell(
          onTap: () async {
            // For Body Mapping (index 0), ask for before mood first
            if (index == 0) {
              final beforeMood = await _showMoodDialog('Before Body Mapping');
              if (beforeMood != null) {
                setState(() {
                  _beforeMood = beforeMood;
                  _selectedTool = index;
                  _sessionStartTime = DateTime.now();
                });
              }
            } else {
              setState(() {
                _selectedTool = index;
                _sessionStartTime = DateTime.now();
              });
            }
          },
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: tool['color'].withOpacity(0.6),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withOpacity(0.8),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: tool['color'].withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      tool['emoji'],
                      style: const TextStyle(fontSize: 36),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tool['name'],
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.darkGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tool['subtitle'],
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: AppColors.deepGreen.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        tool['description'],
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: AppColors.deepGreen.withOpacity(0.7),
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.darkGreen,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToolScreen() {
    switch (_selectedTool) {
      case 0:
        return _buildBodyMappingTool();
      case 1:
        return _buildWaveBreathingTool();
      case 2:
        return _buildSelfHugTool();
      default:
        return Container();
    }
  }

  // Body Mapping Tool
  Widget _buildBodyMappingTool() {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFB2DFDB).withOpacity(0.3),
                  const Color(0xFFE0F2F1),
                ],
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                // Header
                _buildToolHeader('Body Mapping', ''),
                
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        
                        // Instructions
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.7),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Tap on body areas to mark tension levels. Use colors to express how each part feels.',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: AppColors.deepGreen,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Body outline with interactive areas
                        _buildBodyOutline(),
                        
                        const SizedBox(height: 30),
                        
                        // Color legend
                        _buildColorLegend(),
                        
                        const SizedBox(height: 30),
                        
                        // Action buttons
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    setState(() => _bodyTensionMap.clear());
                                  },
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    side: BorderSide(color: AppColors.sageGreen, width: 2),
                                  ),
                                  child: Text(
                                    'Clear Map',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.sageGreen,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () async {
                                    final afterMood = await _showMoodDialog('After Body Mapping');
                                    if (afterMood != null) {
                                      setState(() => _afterMood = afterMood);
                                      _showCompletionDialog();
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.sageGreen,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Text(
                                    'Save & Reflect',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyOutline() {
    return Container(
      height: 500,
      margin: const EdgeInsets.symmetric(horizontal: 40),
      child: CustomPaint(
        painter: _BodyOutlinePainter(tensionMap: _bodyTensionMap),
        child: GestureDetector(
          onTapDown: (details) {
            _handleBodyTap(details.localPosition);
          },
        ),
      ),
    );
  }

  void _handleBodyTap(Offset position) {
    // Determine which body part was tapped based on position
    final bodyPart = _getBodyPartFromPosition(position);
    if (bodyPart != null) {
      _showTensionDialog(bodyPart);
    }
  }

  String? _getBodyPartFromPosition(Offset position) {
    // Simple region detection (can be refined)
    final height = 500.0;
    final width = 200.0;
    final relativeY = position.dy / height;
    final relativeX = position.dx / width;
    
    // Head region
    if (relativeY < 0.15) return 'Head';
    
    // Neck/shoulders
    if (relativeY < 0.25) {
      if (relativeX < 0.3) return 'Left Shoulder';
      if (relativeX > 0.7) return 'Right Shoulder';
      return 'Neck';
    }
    
    // Chest/arms
    if (relativeY < 0.45) {
      if (relativeX < 0.25) return 'Left Arm';
      if (relativeX > 0.75) return 'Right Arm';
      return 'Chest';
    }
    
    // Abdomen
    if (relativeY < 0.60) return 'Abdomen';
    
    // Legs
    if (relativeY < 0.85) {
      if (relativeX < 0.5) return 'Left Leg';
      return 'Right Leg';
    }
    
    // Feet
    if (relativeX < 0.5) return 'Left Foot';
    return 'Right Foot';
  }

  void _showTensionDialog(String bodyPart) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'How does your $bodyPart feel?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTensionOption('Relaxed', 'relaxed', bodyPart, Colors.blue.shade200),
            const SizedBox(height: 12),
            _buildTensionOption('Neutral', 'neutral', bodyPart, Colors.green.shade200),
            const SizedBox(height: 12),
            _buildTensionOption('Tense', 'tense', bodyPart, Colors.orange.shade200),
            const SizedBox(height: 12),
            _buildTensionOption('Very Tense', 'veryTense', bodyPart, Colors.red.shade300),
          ],
        ),
      ),
    );
  }

  Widget _buildTensionOption(String label, String value, String bodyPart, Color color) {
    return InkWell(
      onTap: () {
        setState(() {
          _bodyTensionMap[bodyPart] = value;
        });
        Navigator.pop(context);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 2),
        ),
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorLegend() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tension Level Guide',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 12),
          _buildLegendItem('Relaxed', Colors.blue.shade200),
          _buildLegendItem('Neutral', Colors.green.shade200),
          _buildLegendItem('Tense', Colors.orange.shade200),
          _buildLegendItem('Very Tense', Colors.red.shade300),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.5), width: 2),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.poppins(fontSize: 13),
          ),
        ],
      ),
    );
  }

  // Wave Breathing Tool
  Widget _buildWaveBreathingTool() {
    return Scaffold(
      body: Stack(
        children: [
          // Animated wave background
          AnimatedBuilder(
            animation: _waveAnimation,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.lerp(
                        const Color(0xFFB3E5FC),
                        const Color(0xFF81D4FA),
                        _waveAnimation.value,
                      )!,
                      const Color(0xFFE1F5FE),
                    ],
                  ),
                ),
              );
            },
          ),
          
          SafeArea(
            child: Column(
              children: [
                _buildToolHeader('Wave Breathing', ''),
                
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Breathing instruction
                        AnimatedBuilder(
                          animation: _waveAnimation,
                          builder: (context, child) {
                            return Text(
                              _breathingPhase,
                              style: GoogleFonts.poppins(
                                fontSize: 32,
                                fontWeight: FontWeight.w300,
                                color: AppColors.darkGreen,
                              ),
                            );
                          },
                        ),
                        
                        const SizedBox(height: 60),
                        
                        // Wave visualization
                        AnimatedBuilder(
                          animation: _waveAnimation,
                          builder: (context, child) {
                            return Container(
                              width: 300,
                              height: 300,
                              child: CustomPaint(
                                painter: _WavePainter(progress: _waveAnimation.value),
                              ),
                            );
                          },
                        ),
                        
                        const SizedBox(height: 60),
                        
                        // Start/Stop button
                        ElevatedButton(
                          onPressed: _toggleBreathing,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.sageGreen,
                            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Text(
                            _breathingActive ? 'Stop' : 'Start Breathing',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        if (_breathingActive)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Text(
                              'You are safe in your body',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                                color: AppColors.deepGreen.withOpacity(0.7),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _toggleBreathing() async {
    if (!_breathingActive) {
      // Starting - ask for before mood
      final beforeMood = await _showMoodDialog('Before Wave Breathing');
      if (beforeMood == null) return;
      
      setState(() {
        _beforeMood = beforeMood;
        _breathingActive = true;
      });
      _startBreathingCycle();
    } else {
      // Stopping - ask for after mood
      setState(() => _breathingActive = false);
      _waveController.stop();
      
      final afterMood = await _showMoodDialog('After Wave Breathing');
      if (afterMood != null) {
        setState(() => _afterMood = afterMood);
        _showCompletionDialog();
      }
    }
  }

  void _startBreathingCycle() async {
    while (_breathingActive) {
      // Inhale (4 seconds)
      setState(() => _breathingPhase = 'Inhale...');
      await _waveController.forward();
      if (!_breathingActive) break;
      
      // Hold (2 seconds)
      setState(() => _breathingPhase = 'Hold...');
      await Future.delayed(const Duration(seconds: 2));
      if (!_breathingActive) break;
      
      // Exhale (4 seconds)
      setState(() => _breathingPhase = 'Exhale...');
      await _waveController.reverse();
      if (!_breathingActive) break;
      
      // Pause (1 second)
      await Future.delayed(const Duration(seconds: 1));
      
      // Increment cycle count
      if (_breathingActive) {
        setState(() => _breathingCycles++);
      }
    }
  }

  // Self-Hug Tool
  Widget _buildSelfHugTool() {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  const Color(0xFFFFF9C4).withOpacity(0.4),
                  const Color(0xFFFFF59D).withOpacity(0.3),
                ],
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                _buildToolHeader('Self-Hug', ''),
                
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const SizedBox(height: 30),
                        
                        // Illustration
                        AnimatedBuilder(
                          animation: _hugController,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: 1.0 + (_hugController.value * 0.05),
                              child: Container(
                                width: 200,
                                height: 200,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.7),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFFFF59D).withOpacity(0.3),
                                      blurRadius: 30,
                                      spreadRadius: 10,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    '',
                                    style: const TextStyle(fontSize: 100),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        
                        const SizedBox(height: 40),
                        
                        // Instructions
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'How to Practice:',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildInstruction('1', 'Cross your arms gently over your chest'),
                              _buildInstruction('2', 'Place each hand on the opposite shoulder'),
                              _buildInstruction('3', 'Close your eyes and breathe slowly'),
                              _buildInstruction('4', 'Feel your heartbeat settle'),
                              _buildInstruction('5', 'Stay here for 2-3 minutes'),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Affirmation
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.sageGreen.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.sageGreen.withOpacity(0.4),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.spa_outlined,
                                color: AppColors.sageGreen,
                                size: 32,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '"It\'s okay to relax. You are safe in your body."',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.darkGreen,
                                  height: 1.6,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Start button
                        ElevatedButton(
                          onPressed: _startSelfHug,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.sageGreen,
                            padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Text(
                            _selfHugActive ? 'Complete Practice' : 'Begin Self-Hug',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstruction(String number, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppColors.sageGreen,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: AppColors.deepGreen,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _startSelfHug() async {
    if (_selfHugActive) {
      // Completing - ask for after mood
      _hugController.stop();
      setState(() => _selfHugActive = false);
      
      final afterMood = await _showMoodDialog('After Self-Hug');
      if (afterMood != null) {
        setState(() => _afterMood = afterMood);
        _showCompletionDialog();
      }
    } else {
      // Starting - ask for before mood
      final beforeMood = await _showMoodDialog('Before Self-Hug');
      if (beforeMood == null) return;
      
      setState(() {
        _beforeMood = beforeMood;
        _selfHugActive = true;
      });
      _hugController.repeat(reverse: true);
    }
  }

  // Mood Dialog (standardized 11 options)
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

  // Completion Dialog with mood comparison
  void _showCompletionDialog() async {
    // Save session to Firebase
    if (_beforeMood != null && _afterMood != null && _selectedTool != null && _sessionStartTime != null) {
      try {
        final endTime = DateTime.now();
        final duration = endTime.difference(_sessionStartTime!).inSeconds;
        final toolName = _tools[_selectedTool!]['name'] as String;

        await _relaxationService.saveBodyRelaxationSession(
          toolUsed: toolName,
          startTime: _sessionStartTime!,
          endTime: endTime,
          durationSeconds: duration,
          moodBefore: _beforeMood!,
          moodAfter: _afterMood!,
          bodyTensionMap: toolName == 'Body Mapping' ? _bodyTensionMap : null,
          breathingCycles: toolName == 'Wave Breathing' ? _breathingCycles : null,
          completed: true,
        );
        print('✅ Body relaxation session saved successfully');
      } catch (e) {
        print('❌ Error saving session: $e');
        // Show error but don't block the completion dialog
      }
    }

    final List<String> affirmations = [
      "You are doing amazing!",
      "Your body thanks you for this care",
      "Peace flows through you naturally",
      "You are worthy of relaxation and rest",
      "Each breath brings you closer to calm",
      "You have the power to release tension",
      "Your well-being matters deeply",
      "You are safe and supported right now",
      "Relaxation is your natural state",
      "You deserve this moment of peace",
    ];

    final randomAffirmation = affirmations[DateTime.now().millisecond % affirmations.length];

    String moodComparisonText = "";
    if (_beforeMood != null && _afterMood != null) {
      if (_beforeMood == _afterMood) {
        moodComparisonText = "You maintained a $_beforeMood state 💚";
      } else {
        moodComparisonText = "You went from $_beforeMood to $_afterMood 🌈";
      }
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
                AppColors.sageGreen.withOpacity(0.8),
                AppColors.mintGreen.withOpacity(0.6),
              ],
            ),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: const Text('✨', style: TextStyle(fontSize: 64)),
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
              const SizedBox(height: 16),
              if (moodComparisonText.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    moodComparisonText,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkGreen,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 20),
              ],
              Text(
                randomAffirmation,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedTool = null;
                    _beforeMood = null;
                    _afterMood = null;
                    _sessionStartTime = null;
                    _breathingCycles = 0;
                    _bodyTensionMap.clear();
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.darkGreen,
                  padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 5,
                ),
                child: Text(
                  'Return to Tools',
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

  Widget _buildToolHeader(String title, String emoji) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.arrow_back_rounded, color: AppColors.darkGreen),
            ),
            onPressed: () => setState(() {
              _selectedTool = null;
              _breathingActive = false;
              _selfHugActive = false;
              _waveController.stop();
              _hugController.stop();
            }),
          ),
          const SizedBox(width: 12),
          Text(
            emoji,
            style: const TextStyle(fontSize: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.darkGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Painters

class _FloatingParticlesPainter extends CustomPainter {
  final double animationValue;

  _FloatingParticlesPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 20; i++) {
      final x = (size.width / 20) * i;
      final y = size.height * 0.3 + 
          math.sin((animationValue * 2 * math.pi) + (i * 0.5)) * 50;
      canvas.drawCircle(Offset(x, y), 3, paint);
    }
  }

  @override
  bool shouldRepaint(_FloatingParticlesPainter oldDelegate) => true;
}

class _BodyOutlinePainter extends CustomPainter {
  final Map<String, String> tensionMap;

  _BodyOutlinePainter({required this.tensionMap});

  Color _getTensionColor(String tensionLevel) {
    switch (tensionLevel) {
      case 'relaxed':
        return Colors.blue.shade200;
      case 'neutral':
        return Colors.green.shade200;
      case 'tense':
        return Colors.orange.shade200;
      case 'veryTense':
        return Colors.red.shade300;
      default:
        return Colors.grey.shade200;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = AppColors.darkGreen.withOpacity(0.4)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..style = PaintingStyle.fill;

    final centerX = size.width / 2;

    // Head - smooth oval
    final headPath = Path();
    final headRect = Rect.fromCenter(
      center: Offset(centerX, size.height * 0.08),
      width: 55,
      height: 65,
    );
    headPath.addOval(headRect);
    
    if (tensionMap.containsKey('Head')) {
      fillPaint.color = _getTensionColor(tensionMap['Head']!).withOpacity(0.6);
      canvas.drawPath(headPath, fillPaint);
    }
    canvas.drawPath(headPath, paint);

    // Neck - smooth trapezoid
    final neckPath = Path()
      ..moveTo(centerX - 12, size.height * 0.115)
      ..quadraticBezierTo(
        centerX - 14, size.height * 0.14,
        centerX - 16, size.height * 0.18,
      )
      ..lineTo(centerX + 16, size.height * 0.18)
      ..quadraticBezierTo(
        centerX + 14, size.height * 0.14,
        centerX + 12, size.height * 0.115,
      )
      ..close();
    
    if (tensionMap.containsKey('Neck')) {
      fillPaint.color = _getTensionColor(tensionMap['Neck']!).withOpacity(0.6);
      canvas.drawPath(neckPath, fillPaint);
    }
    canvas.drawPath(neckPath, paint);

    // Left Shoulder - rounded
    final leftShoulderPath = Path()
      ..moveTo(centerX - 16, size.height * 0.18)
      ..quadraticBezierTo(
        centerX - 45, size.height * 0.17,
        centerX - 65, size.height * 0.21,
      )
      ..quadraticBezierTo(
        centerX - 68, size.height * 0.25,
        centerX - 65, size.height * 0.29,
      )
      ..lineTo(centerX - 45, size.height * 0.30)
      ..quadraticBezierTo(
        centerX - 35, size.height * 0.28,
        centerX - 30, size.height * 0.25,
      )
      ..lineTo(centerX - 28, size.height * 0.20)
      ..close();
    
    if (tensionMap.containsKey('Left Shoulder')) {
      fillPaint.color = _getTensionColor(tensionMap['Left Shoulder']!).withOpacity(0.6);
      canvas.drawPath(leftShoulderPath, fillPaint);
    }
    canvas.drawPath(leftShoulderPath, paint);

    // Right Shoulder - rounded
    final rightShoulderPath = Path()
      ..moveTo(centerX + 16, size.height * 0.18)
      ..quadraticBezierTo(
        centerX + 45, size.height * 0.17,
        centerX + 65, size.height * 0.21,
      )
      ..quadraticBezierTo(
        centerX + 68, size.height * 0.25,
        centerX + 65, size.height * 0.29,
      )
      ..lineTo(centerX + 45, size.height * 0.30)
      ..quadraticBezierTo(
        centerX + 35, size.height * 0.28,
        centerX + 30, size.height * 0.25,
      )
      ..lineTo(centerX + 28, size.height * 0.20)
      ..close();
    
    if (tensionMap.containsKey('Right Shoulder')) {
      fillPaint.color = _getTensionColor(tensionMap['Right Shoulder']!).withOpacity(0.6);
      canvas.drawPath(rightShoulderPath, fillPaint);
    }
    canvas.drawPath(rightShoulderPath, paint);

    // Chest/Torso - smooth curved body
    final torsoPath = Path()
      ..moveTo(centerX - 28, size.height * 0.20)
      ..lineTo(centerX - 30, size.height * 0.25)
      ..quadraticBezierTo(
        centerX - 32, size.height * 0.32,
        centerX - 32, size.height * 0.40,
      )
      ..lineTo(centerX - 30, size.height * 0.43)
      ..lineTo(centerX + 30, size.height * 0.43)
      ..lineTo(centerX + 32, size.height * 0.40)
      ..quadraticBezierTo(
        centerX + 32, size.height * 0.32,
        centerX + 30, size.height * 0.25,
      )
      ..lineTo(centerX + 28, size.height * 0.20)
      ..close();
    
    if (tensionMap.containsKey('Chest')) {
      fillPaint.color = _getTensionColor(tensionMap['Chest']!).withOpacity(0.6);
      canvas.drawPath(torsoPath, fillPaint);
    }
    canvas.drawPath(torsoPath, paint);

    // Abdomen - smooth curved
    final abdomenPath = Path()
      ..moveTo(centerX - 30, size.height * 0.43)
      ..quadraticBezierTo(
        centerX - 28, size.height * 0.50,
        centerX - 26, size.height * 0.58,
      )
      ..lineTo(centerX + 26, size.height * 0.58)
      ..quadraticBezierTo(
        centerX + 28, size.height * 0.50,
        centerX + 30, size.height * 0.43,
      )
      ..close();
    
    if (tensionMap.containsKey('Abdomen')) {
      fillPaint.color = _getTensionColor(tensionMap['Abdomen']!).withOpacity(0.6);
      canvas.drawPath(abdomenPath, fillPaint);
    }
    canvas.drawPath(abdomenPath, paint);

    // Left Arm - natural curve
    final leftArmPath = Path()
      ..moveTo(centerX - 45, size.height * 0.30)
      ..quadraticBezierTo(
        centerX - 58, size.height * 0.35,
        centerX - 65, size.height * 0.42,
      )
      ..quadraticBezierTo(
        centerX - 68, size.height * 0.46,
        centerX - 68, size.height * 0.52,
      )
      ..lineTo(centerX - 62, size.height * 0.53)
      ..quadraticBezierTo(
        centerX - 60, size.height * 0.47,
        centerX - 56, size.height * 0.43,
      )
      ..quadraticBezierTo(
        centerX - 50, size.height * 0.36,
        centerX - 42, size.height * 0.32,
      )
      ..close();
    
    if (tensionMap.containsKey('Left Arm')) {
      fillPaint.color = _getTensionColor(tensionMap['Left Arm']!).withOpacity(0.6);
      canvas.drawPath(leftArmPath, fillPaint);
    }
    canvas.drawPath(leftArmPath, paint);

    // Right Arm - natural curve
    final rightArmPath = Path()
      ..moveTo(centerX + 45, size.height * 0.30)
      ..quadraticBezierTo(
        centerX + 58, size.height * 0.35,
        centerX + 65, size.height * 0.42,
      )
      ..quadraticBezierTo(
        centerX + 68, size.height * 0.46,
        centerX + 68, size.height * 0.52,
      )
      ..lineTo(centerX + 62, size.height * 0.53)
      ..quadraticBezierTo(
        centerX + 60, size.height * 0.47,
        centerX + 56, size.height * 0.43,
      )
      ..quadraticBezierTo(
        centerX + 50, size.height * 0.36,
        centerX + 42, size.height * 0.32,
      )
      ..close();
    
    if (tensionMap.containsKey('Right Arm')) {
      fillPaint.color = _getTensionColor(tensionMap['Right Arm']!).withOpacity(0.6);
      canvas.drawPath(rightArmPath, fillPaint);
    }
    canvas.drawPath(rightArmPath, paint);

    // Left Leg - natural shape
    final leftLegPath = Path()
      ..moveTo(centerX - 26, size.height * 0.58)
      ..lineTo(centerX - 24, size.height * 0.70)
      ..quadraticBezierTo(
        centerX - 22, size.height * 0.80,
        centerX - 20, size.height * 0.90,
      )
      ..lineTo(centerX - 12, size.height * 0.91)
      ..lineTo(centerX - 10, size.height * 0.90)
      ..quadraticBezierTo(
        centerX - 8, size.height * 0.80,
        centerX - 6, size.height * 0.70,
      )
      ..lineTo(centerX - 4, size.height * 0.58)
      ..close();
    
    if (tensionMap.containsKey('Left Leg')) {
      fillPaint.color = _getTensionColor(tensionMap['Left Leg']!).withOpacity(0.6);
      canvas.drawPath(leftLegPath, fillPaint);
    }
    canvas.drawPath(leftLegPath, paint);

    // Right Leg - natural shape
    final rightLegPath = Path()
      ..moveTo(centerX + 26, size.height * 0.58)
      ..lineTo(centerX + 24, size.height * 0.70)
      ..quadraticBezierTo(
        centerX + 22, size.height * 0.80,
        centerX + 20, size.height * 0.90,
      )
      ..lineTo(centerX + 12, size.height * 0.91)
      ..lineTo(centerX + 10, size.height * 0.90)
      ..quadraticBezierTo(
        centerX + 8, size.height * 0.80,
        centerX + 6, size.height * 0.70,
      )
      ..lineTo(centerX + 4, size.height * 0.58)
      ..close();
    
    if (tensionMap.containsKey('Right Leg')) {
      fillPaint.color = _getTensionColor(tensionMap['Right Leg']!).withOpacity(0.6);
      canvas.drawPath(rightLegPath, fillPaint);
    }
    canvas.drawPath(rightLegPath, paint);

    // Left Foot - rounded
    final leftFootPath = Path();
    final leftFootRect = Rect.fromCenter(
      center: Offset(centerX - 16, size.height * 0.94),
      width: 18,
      height: 30,
    );
    leftFootPath.addRRect(
      RRect.fromRectAndRadius(leftFootRect, const Radius.circular(10)),
    );
    
    if (tensionMap.containsKey('Left Foot')) {
      fillPaint.color = _getTensionColor(tensionMap['Left Foot']!).withOpacity(0.6);
      canvas.drawPath(leftFootPath, fillPaint);
    }
    canvas.drawPath(leftFootPath, paint);

    // Right Foot - rounded
    final rightFootPath = Path();
    final rightFootRect = Rect.fromCenter(
      center: Offset(centerX + 16, size.height * 0.94),
      width: 18,
      height: 30,
    );
    rightFootPath.addRRect(
      RRect.fromRectAndRadius(rightFootRect, const Radius.circular(10)),
    );
    
    if (tensionMap.containsKey('Right Foot')) {
      fillPaint.color = _getTensionColor(tensionMap['Right Foot']!).withOpacity(0.6);
      canvas.drawPath(rightFootPath, fillPaint);
    }
    canvas.drawPath(rightFootPath, paint);
  }

  @override
  bool shouldRepaint(_BodyOutlinePainter oldDelegate) {
    return oldDelegate.tensionMap != tensionMap;
  }
}

class _WavePainter extends CustomPainter {
  final double progress;

  _WavePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.7)
      ..style = PaintingStyle.fill;

    final path = Path();
    final waveHeight = size.height * 0.6 * progress;
    
    path.moveTo(0, size.height);
    
    for (double i = 0; i <= size.width; i++) {
      final x = i;
      final y = size.height - waveHeight + 
          math.sin((i / size.width) * 4 * math.pi + (progress * 2 * math.pi)) * 20;
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
    
    canvas.drawPath(path, paint);

    // Draw second wave for depth
    final paint2 = Paint()
      ..color = Colors.white.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    final path2 = Path();
    path2.moveTo(0, size.height);
    
    for (double i = 0; i <= size.width; i++) {
      final x = i;
      final y = size.height - waveHeight * 0.8 + 
          math.sin((i / size.width) * 3 * math.pi + (progress * 2 * math.pi) + 1) * 15;
      path2.lineTo(x, y);
    }
    
    path2.lineTo(size.width, size.height);
    path2.close();
    
    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) => oldDelegate.progress != progress;
}
