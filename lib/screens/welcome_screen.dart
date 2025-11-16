import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_colors.dart';
import 'quiz_screen.dart';

/// Welcome Screen - Flat UI Design
/// 
/// Design: Silicon Valley minimalism with inverted circle layout
/// - Flat blue gradient background
/// - Silhouette icon placeholder (user replaceable with SVG)
/// - Clean typography without containers
/// - Flat CTA button with subtle scale animation
/// - Matches Forgot Password / OTP screen aesthetic
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isButtonPressed = false;

  void _navigateToQuiz() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const QuizScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.serenityBlue60,
      body: Stack(
        children: [
          // Flat blue gradient background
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

          // Silhouette icon placeholder (user can replace with SVG)
          Positioned(
            top: MediaQuery.of(context).padding.top,
            left: 0,
            right: 0,
            height: screenHeight * 0.5,
            child: Center(
              child: Icon(
                Icons.celebration_outlined,
                size: 180,
                color: Colors.white.withOpacity(0.15),
              ),
            ),
            // TO USE SVG: Replace with:
            // child: SvgPicture.asset(
            //   'assets/welcome_illustration.svg',
            //   width: MediaQuery.of(context).size.width,
            //   fit: BoxFit.fitWidth,
            // ),
          ),

          // White curved content section (inverted circle top)
          Positioned(
            top: screenHeight * 0.45,
            left: 0,
            right: 0,
            bottom: 0,
            child: CustomPaint(
              painter: InvertedCurvedTopPainter(),
              child: Container(
                padding: const EdgeInsets.fromLTRB(28, 60, 28, 40),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Welcome headline - clean typography
                      Text(
                        'Welcome to\nSerenique!',
                        style: GoogleFonts.urbanist(
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          color: AppColors.serenityBlue90,
                          height: 1.2,
                          letterSpacing: -1,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Subtitle
                      Text(
                        'Let\'s create your personalized wellness journey.',
                        style: GoogleFonts.urbanist(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          color: AppColors.serenityBlue70,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 40),

                      // CTA Button - flat design with subtle scale
                      GestureDetector(
                        onTapDown: (_) => setState(() => _isButtonPressed = true),
                        onTapUp: (_) {
                          setState(() => _isButtonPressed = false);
                          _navigateToQuiz();
                        },
                        onTapCancel: () => setState(() => _isButtonPressed = false),
                        child: AnimatedScale(
                          scale: _isButtonPressed ? 0.98 : 1.0,
                          duration: const Duration(milliseconds: 100),
                          curve: Curves.easeOut,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            decoration: BoxDecoration(
                              color: AppColors.serenityBlue70,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              'Begin Wellness Quiz',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.urbanist(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Time estimate
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            size: 18,
                            color: AppColors.serenityBlue60,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Takes about 2 minutes',
                            style: GoogleFonts.urbanist(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.serenityBlue60,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Privacy reassurance card - flat style
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.optimisticGray10,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.optimisticGray20,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 24,
                              color: AppColors.gentleGreen70,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Your responses are private and help us personalize your experience.',
                                style: GoogleFonts.urbanist(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.serenityBlue80,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Inverted curved top painter (matches other screens)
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

