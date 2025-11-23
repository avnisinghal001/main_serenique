import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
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
      'color': AppColors.serenityBlue10,
      'accentColor': AppColors.serenityBlue70,
      'description':
          'Tap on body areas to identify and release tension. Color-code how each part feels.',
    },
    {
      'name': 'Wave Breathing',
      'subtitle': 'Breathe with the ocean',
      'icon': Icons.waves,
      'emoji': '',
      'color': AppColors.serenityBlue10,
      'accentColor': AppColors.serenityBlue70,
      'description':
          'Follow the gentle wave animation to regulate your breath and calm your nervous system.',
    },
    {
      'name': 'Self-Hug',
      'subtitle': 'Closed loop connection',
      'icon': Icons.favorite_outline,
      'emoji': '',
      'color': AppColors.serenityBlue10,
      'accentColor': AppColors.serenityBlue70,
      'description':
          'Practice gentle self-soothing through bilateral stimulation and self-compassion.',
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

          _selectedTool == null ? _buildToolSelection() : _buildToolScreen(),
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
              'assets/Group.svg',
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
                itemCount: _tools.length,
                itemBuilder: (context, index) {
                  return _buildToolCard(_tools[index], index);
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
                  'assets/doodle_1.svg',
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
                          color: AppColors.serenityBlue70.withOpacity(0.3),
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
                        Icons.arrow_back_rounded,
                        color: AppColors.serenityBlue80,
                        size: 20,
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Title
                  Text(
                    'Body Relaxation',
                    style: GoogleFonts.inter(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.1,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Reconnect with your body',
                    style: GoogleFonts.inter(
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
          onTap: () async {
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
          borderRadius: BorderRadius.circular(16),
          splashColor: tool['accentColor'].withOpacity(0.1),
          child: Stack(
            children: [
              // Doodle background
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Opacity(
                    opacity: 1,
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
                  color: tool['color'].withOpacity(0.6),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.serenityBlue30,
                    width: 1.0,
                  ),
                ),
                child: Row(
                  children: [
                    // Flat icon container
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        // color: AppColors.serenityBlue40.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        tool['icon'],
                        color: AppColors.serenityBlue80,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tool['name'],
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.serenityBlue80,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            tool['subtitle'],
                            style: GoogleFonts.urbanist(
                              fontSize: 13,
                              color: AppColors.optimisticGray70,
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
                      color: tool['accentColor'],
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
          // Serenity blue gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.serenityBlue10,
                  AppColors.serenityBlue20.withOpacity(0.3),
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
                        const SizedBox(height: 30),

                        // Title and instructions card
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppColors.serenityBlue70.withOpacity(0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'Body Tension Mapping',
                                  style: GoogleFonts.urbanist(
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.serenityBlue90,
                                    height: 1.2,
                                    letterSpacing: -0.5,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Tap different parts of your body to identify areas of tension. Become aware of where you hold stress.',
                                  style: GoogleFonts.urbanist(
                                    fontSize: 16,
                                    color: AppColors.serenityBlue70,
                                    fontWeight: FontWeight.w500,
                                    height: 1.6,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 36),

                        // Body outline with interactive areas
                        _buildBodyOutline(),

                        const SizedBox(height: 36),

                        // Modern legend with serenity blue theme
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.serenityBlue60.withOpacity(0.2),
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Tension Level Guide',
                                  style: GoogleFonts.urbanist(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.serenityBlue90,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _buildLegendItem('Relaxed', AppColors.serenityBlue30),
                                const SizedBox(height: 8),
                                _buildLegendItem('Neutral', AppColors.serenityBlue50),
                                const SizedBox(height: 8),
                                _buildLegendItem('Tense', AppColors.serenityBlue70),
                                const SizedBox(height: 8),
                                _buildLegendItem('Very Tense', AppColors.serenityBlue90),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 48),

                        // Complete button with 999px rounded borders
                        GestureDetector(
                          onTap: () async {
                            final afterMood =
                                await _showMoodDialog('After Body Mapping');
                            if (afterMood != null) {
                              setState(() => _afterMood = afterMood);
                              _showCompletionDialog();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 56,
                              vertical: 20,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.serenityBlue70,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.serenityBlue80.withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Complete Mapping',
                                  style: GoogleFonts.urbanist(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Icon(
                                  Icons.check_circle,
                                  size: 26,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 40),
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
          style: GoogleFonts.urbanist(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: AppColors.serenityBlue90,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTensionOption(
              'Relaxed',
              'relaxed',
              bodyPart,
              AppColors.serenityBlue30,
            ),
            const SizedBox(height: 12),
            _buildTensionOption(
              'Neutral',
              'neutral',
              bodyPart,
              AppColors.serenityBlue50,
            ),
            const SizedBox(height: 12),
            _buildTensionOption(
              'Tense',
              'tense',
              bodyPart,
              AppColors.serenityBlue70,
            ),
            const SizedBox(height: 12),
            _buildTensionOption(
              'Very Tense',
              'veryTense',
              bodyPart,
              AppColors.serenityBlue90,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTensionOption(
    String label,
    String value,
    String bodyPart,
    Color color,
  ) {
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
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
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

  Widget _buildLegendItem(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.5), width: 2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.urbanist(
                fontSize: 15,
                color: AppColors.serenityBlue80,
                fontWeight: FontWeight.w500,
              ),
            ),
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
          // Serenity blue animated gradient background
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
                        AppColors.serenityBlue10,
                        AppColors.serenityBlue30,
                        _waveAnimation.value,
                      )!,
                      Color.lerp(
                        AppColors.serenityBlue20,
                        AppColors.serenityBlue40,
                        _waveAnimation.value,
                      )!,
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

                if (!_breathingActive) ...[
                  // Initial setup screen
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            const SizedBox(height: 80),

                            // Title card
                            Container(
                              padding: const EdgeInsets.all(28),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: AppColors.serenityBlue70.withOpacity(0.2),
                                  width: 1.5,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    'Wave Breathing',
                                    style: GoogleFonts.urbanist(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.serenityBlue90,
                                      height: 1.2,
                                      letterSpacing: -0.5,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Follow the gentle ocean wave to guide your breathing. Inhale as the wave rises, exhale as it falls.',
                                    style: GoogleFonts.urbanist(
                                      fontSize: 16,
                                      color: AppColors.serenityBlue70,
                                      fontWeight: FontWeight.w500,
                                      height: 1.6,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 48),

                            // Start button with 999px rounded borders
                            GestureDetector(
                              onTap: _toggleBreathing,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 56,
                                  vertical: 20,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.serenityBlue70,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: AppColors.serenityBlue80.withOpacity(0.3),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Start Breathing',
                                      style: GoogleFonts.urbanist(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        letterSpacing: -0.3,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Icon(
                                      Icons.play_circle_filled,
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
                    ),
                  ),
                ] else ...[
                  // Active breathing session with perfect wave
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(flex: 2),

                          // Breathing phase indicator
                          AnimatedBuilder(
                            animation: _waveAnimation,
                            builder: (context, child) {
                              return Text(
                                _breathingPhase,
                                style: GoogleFonts.urbanist(
                                  fontSize: 36,
                                  fontWeight: FontWeight.w300,
                                  color: AppColors.serenityBlue90,
                                  letterSpacing: 1.5,
                                ),
                              );
                            },
                          ),

                          const SizedBox(height: 60),

                          // Perfect wave visualization
                          AnimatedBuilder(
                            animation: _waveAnimation,
                            builder: (context, child) {
                              return Container(
                                width: double.infinity,
                                height: 320,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(24),
                                  
                                ),
                                child: CustomPaint(
                                  painter: _WavePainter(
                                    progress: _waveAnimation.value,
                                  ),
                                ),
                              );
                            },
                          ),

                          const Spacer(flex: 2),

                          // Calming affirmation
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Text(
                              'You are safe in your body',
                              style: GoogleFonts.urbanist(
                                fontSize: 16,
                                fontStyle: FontStyle.italic,
                                color: AppColors.serenityBlue80,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),

                          const SizedBox(height: 40),

                          // Stop button
                          GestureDetector(
                            onTap: _toggleBreathing,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 56,
                                vertical: 20,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.serenityBlue70,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: AppColors.serenityBlue80.withOpacity(0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Complete Session',
                                    style: GoogleFonts.urbanist(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(
                                    Icons.stop_circle,
                                    size: 26,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 60),
                        ],
                      ),
                    ),
                  ),
                ],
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
          // Serenity blue gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.serenityBlue10,
                  AppColors.serenityBlue20.withOpacity(0.4),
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
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const SizedBox(height: 30),

                        // Animated heart/hug illustration
                        AnimatedBuilder(
                          animation: _hugController,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: 1.0 + (_hugController.value * 0.08),
                              child: Container(
                                width: 220,
                                height: 220,
                                decoration: BoxDecoration(
                                  color: AppColors.serenityBlue40.withOpacity(0.3),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.serenityBlue60.withOpacity(0.4),
                                    width: 3,
                                  ),
                                ),
                                child: Center(
                                  child: Icon(
                                    Icons.favorite,
                                    size: 100,
                                    color: AppColors.serenityBlue70,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 48),

                        // Title card
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppColors.serenityBlue70.withOpacity(0.2),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                'Self-Soothing Hug',
                                style: GoogleFonts.urbanist(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.serenityBlue90,
                                  height: 1.2,
                                  letterSpacing: -0.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Give yourself the compassion you deserve',
                                style: GoogleFonts.urbanist(
                                  fontSize: 16,
                                  color: AppColors.serenityBlue70,
                                  fontWeight: FontWeight.w500,
                                  height: 1.6,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 36),

                        // Instructions card
                        Container(
                          padding: const EdgeInsets.all(26),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.serenityBlue60.withOpacity(0.2),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'How to Practice:',
                                style: GoogleFonts.urbanist(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.serenityBlue90,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _buildInstruction(
                                '1',
                                'Cross your arms gently over your chest',
                              ),
                              const SizedBox(height: 12),
                              _buildInstruction(
                                '2',
                                'Place each hand on the opposite shoulder',
                              ),
                              const SizedBox(height: 12),
                              _buildInstruction(
                                '3',
                                'Close your eyes and breathe slowly',
                              ),
                              const SizedBox(height: 12),
                              _buildInstruction(
                                '4',
                                'Feel your heartbeat settle',
                              ),
                              const SizedBox(height: 12),
                              _buildInstruction(
                                '5',
                                'Stay here for 2-3 minutes',
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 36),

                        // Affirmation card
                        Container(
                          padding: const EdgeInsets.all(26),
                          decoration: BoxDecoration(
                            color: AppColors.serenityBlue30.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.serenityBlue60.withOpacity(0.4),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.auto_awesome,
                                color: AppColors.serenityBlue70,
                                size: 36,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '"It\'s okay to relax. You are safe in your body."',
                                style: GoogleFonts.urbanist(
                                  fontSize: 17,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.serenityBlue90,
                                  height: 1.6,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 48),

                        // Start/Complete button with 999px rounded borders
                        GestureDetector(
                          onTap: _startSelfHug,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 56,
                              vertical: 20,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.serenityBlue70,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: AppColors.serenityBlue80.withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _selfHugActive
                                      ? 'Complete Practice'
                                      : 'Begin Self-Hug',
                                  style: GoogleFonts.urbanist(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Icon(
                                  _selfHugActive
                                      ? Icons.check_circle
                                      : Icons.play_circle_filled,
                                  size: 26,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 40),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.serenityBlue70,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: GoogleFonts.urbanist(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              text,
              style: GoogleFonts.urbanist(
                fontSize: 15,
                color: AppColors.serenityBlue80,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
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

  // Completion Dialog with mood comparison
  void _showCompletionDialog() async {
    // Save session to Firebase
    if (_beforeMood != null &&
        _afterMood != null &&
        _selectedTool != null &&
        _sessionStartTime != null) {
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
          breathingCycles: toolName == 'Wave Breathing'
              ? _breathingCycles
              : null,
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

    final randomAffirmation =
        affirmations[DateTime.now().millisecond % affirmations.length];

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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(36),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppColors.serenityBlue20,
                AppColors.serenityBlue30,
              ],
            ),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: AppColors.serenityBlue60.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Star icon with glow effect
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.serenityBlue60.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '✨',
                    style: TextStyle(fontSize: 50),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Title
              Text(
                'Session\nComplete',
                style: GoogleFonts.urbanist(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: AppColors.serenityBlue90,
                  height: 1.2,
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 20),
              
              // Mood comparison card
              if (moodComparisonText.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 24,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.serenityBlue50.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    moodComparisonText,
                    style: GoogleFonts.urbanist(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.serenityBlue80,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 20),
              ],
              
              // Affirmation text
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  randomAffirmation,
                  style: GoogleFonts.urbanist(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.serenityBlue80,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              
              const SizedBox(height: 36),
              
              // Return button with 999px rounded
              GestureDetector(
                onTap: () {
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
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: AppColors.serenityBlue50.withOpacity(0.3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.serenityBlue60.withOpacity(0.2),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    'Return to Tools',
                    style: GoogleFonts.urbanist(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.serenityBlue80,
                      letterSpacing: -0.3,
                    ),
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
              child: Icon(Icons.arrow_back_rounded, color: AppColors.serenityBlue80),
            ),
            onPressed: () {
              setState(() {
                _selectedTool = null;
                _breathingActive = false;
                _selfHugActive = false;
                _waveController.stop();
                _hugController.stop();
              });
            },
          ),
          const SizedBox(width: 12),
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.serenityBlue80,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Painters

// Custom painter for subtle doodle background pattern
class _DoodleBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.serenityBlue60.withOpacity(0.03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final random = math.Random(321); // Fixed seed for consistent patterns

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

class _BodyOutlinePainter extends CustomPainter {
  final Map<String, String> tensionMap;

  _BodyOutlinePainter({required this.tensionMap});

  Color _getTensionColor(String tensionLevel) {
    switch (tensionLevel) {
      case 'relaxed':
        return AppColors.serenityBlue30;
      case 'neutral':
        return AppColors.serenityBlue50;
      case 'tense':
        return AppColors.serenityBlue70;
      case 'veryTense':
        return AppColors.serenityBlue90;
      default:
        return AppColors.serenityBlue20;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = AppColors.serenityBlue70.withOpacity(0.85)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()..style = PaintingStyle.fill;

    final centerX = size.width / 2;
    final scale = size.height / 480; // Scale factor for responsive sizing

    // Head - perfectly round
    final headRadius = 28.0 * scale;
    final headCenter = Offset(centerX, 50 * scale);
    
    if (tensionMap.containsKey('Head')) {
      fillPaint.color = _getTensionColor(tensionMap['Head']!).withOpacity(0.75);
      canvas.drawCircle(headCenter, headRadius, fillPaint);
    }
    canvas.drawCircle(headCenter, headRadius, paint);

    // Neck - elegant taper
    final neckPath = Path()
      ..moveTo(centerX - 12 * scale, headCenter.dy + headRadius - 2)
      ..quadraticBezierTo(
        centerX - 14 * scale,
        headCenter.dy + headRadius + 10,
        centerX - 18 * scale,
        headCenter.dy + headRadius + 20,
      )
      ..lineTo(centerX + 18 * scale, headCenter.dy + headRadius + 20)
      ..quadraticBezierTo(
        centerX + 14 * scale,
        headCenter.dy + headRadius + 10,
        centerX + 12 * scale,
        headCenter.dy + headRadius - 2,
      )
      ..close();

    if (tensionMap.containsKey('Neck')) {
      fillPaint.color = _getTensionColor(tensionMap['Neck']!).withOpacity(0.75);
      canvas.drawPath(neckPath, fillPaint);
    }
    canvas.drawPath(neckPath, paint);

    final shoulderY = headCenter.dy + headRadius + 20;

    // Left Shoulder - smooth organic curve
    final leftShoulderPath = Path()
      ..moveTo(centerX - 18 * scale, shoulderY)
      ..quadraticBezierTo(
        centerX - 42 * scale,
        shoulderY + 2,
        centerX - 62 * scale,
        shoulderY + 12,
      )
      ..quadraticBezierTo(
        centerX - 68 * scale,
        shoulderY + 20,
        centerX - 67 * scale,
        shoulderY + 30,
      )
      ..lineTo(centerX - 58 * scale, shoulderY + 32)
      ..quadraticBezierTo(
        centerX - 50 * scale,
        shoulderY + 25,
        centerX - 40 * scale,
        shoulderY + 22,
      )
      ..lineTo(centerX - 32 * scale, shoulderY + 8)
      ..close();

    if (tensionMap.containsKey('Left Shoulder')) {
      fillPaint.color = _getTensionColor(tensionMap['Left Shoulder']!).withOpacity(0.75);
      canvas.drawPath(leftShoulderPath, fillPaint);
    }
    canvas.drawPath(leftShoulderPath, paint);

    // Right Shoulder - mirrored
    final rightShoulderPath = Path()
      ..moveTo(centerX + 18 * scale, shoulderY)
      ..quadraticBezierTo(
        centerX + 42 * scale,
        shoulderY + 2,
        centerX + 62 * scale,
        shoulderY + 12,
      )
      ..quadraticBezierTo(
        centerX + 68 * scale,
        shoulderY + 20,
        centerX + 67 * scale,
        shoulderY + 30,
      )
      ..lineTo(centerX + 58 * scale, shoulderY + 32)
      ..quadraticBezierTo(
        centerX + 50 * scale,
        shoulderY + 25,
        centerX + 40 * scale,
        shoulderY + 22,
      )
      ..lineTo(centerX + 32 * scale, shoulderY + 8)
      ..close();

    if (tensionMap.containsKey('Right Shoulder')) {
      fillPaint.color = _getTensionColor(tensionMap['Right Shoulder']!).withOpacity(0.75);
      canvas.drawPath(rightShoulderPath, fillPaint);
    }
    canvas.drawPath(rightShoulderPath, paint);

    // Chest/Torso - rounded rectangle with subtle waist
    final torsoPath = Path()
      ..moveTo(centerX - 32 * scale, shoulderY + 8)
      ..lineTo(centerX - 36 * scale, shoulderY + 80)
      ..quadraticBezierTo(
        centerX - 34 * scale,
        shoulderY + 95,
        centerX - 32 * scale,
        shoulderY + 108,
      )
      ..lineTo(centerX + 32 * scale, shoulderY + 108)
      ..quadraticBezierTo(
        centerX + 34 * scale,
        shoulderY + 95,
        centerX + 36 * scale,
        shoulderY + 80,
      )
      ..lineTo(centerX + 32 * scale, shoulderY + 8)
      ..close();

    if (tensionMap.containsKey('Chest')) {
      fillPaint.color = _getTensionColor(tensionMap['Chest']!).withOpacity(0.75);
      canvas.drawPath(torsoPath, fillPaint);
    }
    canvas.drawPath(torsoPath, paint);

    // Abdomen - natural taper
    final abdomenPath = Path()
      ..moveTo(centerX - 32 * scale, shoulderY + 108)
      ..quadraticBezierTo(
        centerX - 30 * scale,
        shoulderY + 130,
        centerX - 28 * scale,
        shoulderY + 155,
      )
      ..lineTo(centerX + 28 * scale, shoulderY + 155)
      ..quadraticBezierTo(
        centerX + 30 * scale,
        shoulderY + 130,
        centerX + 32 * scale,
        shoulderY + 108,
      )
      ..close();

    if (tensionMap.containsKey('Abdomen')) {
      fillPaint.color = _getTensionColor(tensionMap['Abdomen']!).withOpacity(0.75);
      canvas.drawPath(abdomenPath, fillPaint);
    }
    canvas.drawPath(abdomenPath, paint);

    // Left Arm - natural proportions
    final leftArmPath = Path()
      ..moveTo(centerX - 67 * scale, shoulderY + 30)
      ..quadraticBezierTo(
        centerX - 74 * scale,
        shoulderY + 60,
        centerX - 76 * scale,
        shoulderY + 90,
      )
      ..quadraticBezierTo(
        centerX - 77 * scale,
        shoulderY + 110,
        centerX - 76 * scale,
        shoulderY + 125,
      )
      ..lineTo(centerX - 68 * scale, shoulderY + 127)
      ..quadraticBezierTo(
        centerX - 67 * scale,
        shoulderY + 112,
        centerX - 66 * scale,
        shoulderY + 92,
      )
      ..quadraticBezierTo(
        centerX - 64 * scale,
        shoulderY + 62,
        centerX - 58 * scale,
        shoulderY + 32,
      )
      ..close();

    if (tensionMap.containsKey('Left Arm')) {
      fillPaint.color = _getTensionColor(tensionMap['Left Arm']!).withOpacity(0.75);
      canvas.drawPath(leftArmPath, fillPaint);
    }
    canvas.drawPath(leftArmPath, paint);

    // Right Arm - mirrored
    final rightArmPath = Path()
      ..moveTo(centerX + 67 * scale, shoulderY + 30)
      ..quadraticBezierTo(
        centerX + 74 * scale,
        shoulderY + 60,
        centerX + 76 * scale,
        shoulderY + 90,
      )
      ..quadraticBezierTo(
        centerX + 77 * scale,
        shoulderY + 110,
        centerX + 76 * scale,
        shoulderY + 125,
      )
      ..lineTo(centerX + 68 * scale, shoulderY + 127)
      ..quadraticBezierTo(
        centerX + 67 * scale,
        shoulderY + 112,
        centerX + 66 * scale,
        shoulderY + 92,
      )
      ..quadraticBezierTo(
        centerX + 64 * scale,
        shoulderY + 62,
        centerX + 58 * scale,
        shoulderY + 32,
      )
      ..close();

    if (tensionMap.containsKey('Right Arm')) {
      fillPaint.color = _getTensionColor(tensionMap['Right Arm']!).withOpacity(0.75);
      canvas.drawPath(rightArmPath, fillPaint);
    }
    canvas.drawPath(rightArmPath, paint);

    // Left Leg - anatomically correct taper
    final leftLegPath = Path()
      ..moveTo(centerX - 28 * scale, shoulderY + 155)
      ..lineTo(centerX - 26 * scale, shoulderY + 220)
      ..quadraticBezierTo(
        centerX - 24 * scale,
        shoulderY + 260,
        centerX - 23 * scale,
        shoulderY + 295,
      )
      ..lineTo(centerX - 16 * scale, shoulderY + 296)
      ..quadraticBezierTo(
        centerX - 14 * scale,
        shoulderY + 262,
        centerX - 12 * scale,
        shoulderY + 222,
      )
      ..lineTo(centerX - 8 * scale, shoulderY + 155)
      ..close();

    if (tensionMap.containsKey('Left Leg')) {
      fillPaint.color = _getTensionColor(tensionMap['Left Leg']!).withOpacity(0.75);
      canvas.drawPath(leftLegPath, fillPaint);
    }
    canvas.drawPath(leftLegPath, paint);

    // Right Leg - mirrored
    final rightLegPath = Path()
      ..moveTo(centerX + 28 * scale, shoulderY + 155)
      ..lineTo(centerX + 26 * scale, shoulderY + 220)
      ..quadraticBezierTo(
        centerX + 24 * scale,
        shoulderY + 260,
        centerX + 23 * scale,
        shoulderY + 295,
      )
      ..lineTo(centerX + 16 * scale, shoulderY + 296)
      ..quadraticBezierTo(
        centerX + 14 * scale,
        shoulderY + 262,
        centerX + 12 * scale,
        shoulderY + 222,
      )
      ..lineTo(centerX + 8 * scale, shoulderY + 155)
      ..close();

    if (tensionMap.containsKey('Right Leg')) {
      fillPaint.color = _getTensionColor(tensionMap['Right Leg']!).withOpacity(0.75);
      canvas.drawPath(rightLegPath, fillPaint);
    }
    canvas.drawPath(rightLegPath, paint);

    // Left Foot - elegant rounded shape
    final leftFootPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(centerX - 19.5 * scale, shoulderY + 310),
            width: 15 * scale,
            height: 24 * scale,
          ),
          Radius.circular(6 * scale),
        ),
      );

    if (tensionMap.containsKey('Left Foot')) {
      fillPaint.color = _getTensionColor(tensionMap['Left Foot']!).withOpacity(0.75);
      canvas.drawPath(leftFootPath, fillPaint);
    }
    canvas.drawPath(leftFootPath, paint);

    // Right Foot - mirrored
    final rightFootPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(centerX + 19.5 * scale, shoulderY + 310),
            width: 15 * scale,
            height: 24 * scale,
          ),
          Radius.circular(6 * scale),
        ),
      );

    if (tensionMap.containsKey('Right Foot')) {
      fillPaint.color = _getTensionColor(tensionMap['Right Foot']!).withOpacity(0.75);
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
    // Beautiful serenity blue wave layers
    final wavePaint1 = Paint()
      ..color = AppColors.serenityBlue60.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final wavePaint2 = Paint()
      ..color = AppColors.serenityBlue70.withOpacity(0.4)
      ..style = PaintingStyle.fill;

    final wavePaint3 = Paint()
      ..color = AppColors.serenityBlue80.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    // First wave (main wave)
    final path1 = Path();
    final waveHeight = size.height * 0.5 * progress;
    path1.moveTo(0, size.height);

    for (double i = 0; i <= size.width; i++) {
      final x = i;
      final y = size.height -
          waveHeight +
          math.sin((i / size.width) * 4 * math.pi + (progress * 2 * math.pi)) *
              30;
      path1.lineTo(x, y);
    }

    path1.lineTo(size.width, size.height);
    path1.close();
    canvas.drawPath(path1, wavePaint1);

    // Second wave (mid-depth wave)
    final path2 = Path();
    path2.moveTo(0, size.height);

    for (double i = 0; i <= size.width; i++) {
      final x = i;
      final y = size.height -
          waveHeight * 0.75 +
          math.sin(
                (i / size.width) * 3 * math.pi +
                    (progress * 2 * math.pi) +
                    math.pi / 3,
              ) *
              25;
      path2.lineTo(x, y);
    }

    path2.lineTo(size.width, size.height);
    path2.close();
    canvas.drawPath(path2, wavePaint2);

    // Third wave (background wave)
    final path3 = Path();
    path3.moveTo(0, size.height);

    for (double i = 0; i <= size.width; i++) {
      final x = i;
      final y = size.height -
          waveHeight * 0.5 +
          math.sin(
                (i / size.width) * 2 * math.pi +
                    (progress * 2 * math.pi) +
                    math.pi / 2,
              ) *
              20;
      path3.lineTo(x, y);
    }

    path3.lineTo(size.width, size.height);
    path3.close();
    canvas.drawPath(path3, wavePaint3);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// Curved header painter with gradient shader
class _CurvedHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [AppColors.serenityBlue60, AppColors.serenityBlue80],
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
