import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;
import '../utils/app_colors.dart';
import 'congratulations_screen.dart';

/// Persona Generation Loading Screen
/// 
/// Beautiful loading screen shown while AI generates the user's persona
/// Features:
/// - 4 rotating circles animation
/// - Calming colors from app theme
/// - Engaging loading messages
/// - Automatically navigates to congratulations after persona generation
class PersonaLoadingScreen extends StatefulWidget {
  final Future<void> Function() onGeneratePersona;
  
  const PersonaLoadingScreen({
    super.key,
    required this.onGeneratePersona,
  });

  @override
  State<PersonaLoadingScreen> createState() => _PersonaLoadingScreenState();
}

class _PersonaLoadingScreenState extends State<PersonaLoadingScreen>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    // Rotation animation for the 4 circles
    _rotationController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    // Pulse animation for breathing effect
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    // Start persona generation and navigate when complete
    _generatePersonaAndNavigate();
  }
  
  Future<void> _generatePersonaAndNavigate() async {
    try {
      print('🔄 PersonaLoadingScreen: Starting persona generation...');
      
      // Execute the persona generation callback
      await widget.onGeneratePersona();
      
      print('✅ PersonaLoadingScreen: Persona generation complete');
      print('📱 PersonaLoadingScreen: Navigating to congratulations...');
      
      // Navigate to congratulations screen
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const CongratulationsScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                        CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOut,
                        ),
                      ),
                      child: child,
                    ),
                  );
                },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
        print('✅ PersonaLoadingScreen: Successfully navigated to congratulations!');
      } else {
        print('⚠️  PersonaLoadingScreen: Widget unmounted, cannot navigate');
      }
    } catch (e) {
      print('❌ PersonaLoadingScreen: Error during persona generation: $e');
      
      // Even on error, navigate to congratulations
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const CongratulationsScreen(),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.serenityBlue80, // Calm blue background
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Animated rotating circles loader
                AnimatedBuilder(
                  animation: _rotationController,
                  builder: (context, child) {
                    return AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        final scale = 1.0 + (_pulseController.value * 0.1);
                        return Transform.scale(
                          scale: scale,
                          child: CustomPaint(
                            size: const Size(120, 120),
                            painter: RotatingCirclesPainter(
                              rotationValue: _rotationController.value,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 48),

                // "Compiling Data..." text
                Text(
                  'Compiling Data...',
                  style: GoogleFonts.urbanist(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),

                const SizedBox(height: 16),

                // Subtitle text
                Text(
                  'Please wait... We\'re calculating the\ndata based on your assessment inputs. \nIt may take upto 2 minutes \nto setup your personalized experience.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.urbanist(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withOpacity(0.9),
                    height: 1.5,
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

/// Custom painter for 4 rotating circles in a circular pattern
class RotatingCirclesPainter extends CustomPainter {
  final double rotationValue;

  RotatingCirclesPainter({required this.rotationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 4; // Distance from center to each circle (reduced from /3 to /4.5)
    final circleRadius = size.width / 12; // Size of each individual circle

    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Draw 4 circles rotating around the center
    for (int i = 0; i < 4; i++) {
      final angle = (rotationValue * 2 * math.pi) + (i * math.pi / 2);
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);

      // Add subtle scale variation for each circle
      final scale = 1.0 + (math.sin(rotationValue * 2 * math.pi + i) * 0.15);
      canvas.drawCircle(
        Offset(x, y),
        circleRadius * scale,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant RotatingCirclesPainter oldDelegate) {
    return oldDelegate.rotationValue != rotationValue;
  }
}
