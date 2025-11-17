import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import 'package:iconsax/iconsax.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_colors.dart';
import 'sign_in_screen.dart';

/// Onboarding Screen - Premium Mental Wellness Journey
///
/// Features:
/// - 3 compelling slides with animations & stats
/// - Curved gradient headers matching app theme
/// - Skip & Next navigation
/// - Persuasive UX content about mental health
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: 'Your AI Wellness Companion',
      subtitle: '1 in 4 people struggle with mental health',
      description:
          'Meet Serebot — always here, always listening. Get personalized guidance, calming exercises, and 24/7 emotional support.',
      animationType: AnimationType.lottie,
      assetPath: 'assets/Yog.json',
      doodlePath: 'assets/doodle_1.svg',
      primaryColor: AppColors.serenityBlue60,
      secondaryColor: AppColors.serenityBlue80,
      accentColor: AppColors.serenityBlue70,
      stats: '264M',
      statsLabel: 'people battle depression globally',
    ),
    OnboardingData(
      title: 'Tools That Actually Work',
      subtitle: '80% feel better within 2 weeks',
      description:
          'Use science-backed techniques — breathing, mindfulness, grounding, and deep relaxation crafted by mental health experts.',
      animationType: AnimationType.svg,
      assetPath: 'assets/Group_2.svg',
      doodlePath: 'assets/doodle_2.svg',
      primaryColor: AppColors.empathyOrange60,
      secondaryColor: AppColors.empathyOrange80,
      accentColor: AppColors.empathyOrange70,
      stats: '4 in 5',
      statsLabel: 'users feel calmer after session one',
    ),
    OnboardingData(
      title: 'Your Path to Serenity',
      subtitle: 'Small habits. Big change.',
      description:
          'Track your mood, build routines, and see real progress. Your dashboard gives insights that help you grow—step by step.',
      animationType: AnimationType.svg,
      assetPath: 'assets/Group_1.svg',
      doodlePath: 'assets/doodle_3.svg',
      primaryColor: AppColors.gentleGreen60,
      secondaryColor: AppColors.gentleGreen80,
      accentColor: AppColors.gentleGreen70,
      stats: '73%',
      statsLabel: 'feel better with consistent practice',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      _navigateToSignIn();
    }
  }

  void _skipToSignIn() {
    _navigateToSignIn();
  }

  Future<void> _navigateToSignIn() async {
    // Mark that user has seen onboarding
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenOnboarding', true);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const SignInScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentData = _pages[_currentPage];

    return Scaffold(
      backgroundColor: AppColors.optimisticGray10,
      body: Stack(
        children: [
          // Background doodle overlay
          Positioned.fill(
            child: Opacity(
              opacity: 0.04,
              child: SvgPicture.asset(
                currentData.doodlePath,
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Main content
          Column(
            children: [
              // Curved header with logo
              _buildCurvedHeader(currentData),

              // PageView content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    return _buildPageContent(_pages[index]);
                  },
                ),
              ),

              // Bottom navigation
              _buildBottomNavigation(currentData),
            ],
          ),
        ],
      ),
    );
  }

  /// Curved Header with Gradient & Logo
  Widget _buildCurvedHeader(OnboardingData data) {
    return SizedBox(
      height: 180,
      child: Stack(
        children: [
          // Curved gradient background
          Positioned.fill(
            child: CustomPaint(
              painter: _CurvedHeaderPainter(
                primaryColor: data.primaryColor,
                secondaryColor: data.secondaryColor,
              ),
            ),
          ),

          // Doodle overlay in header
          Positioned.fill(
            child: ClipPath(
              clipper: _CurvedClipper(),
              child: Opacity(
                opacity: 0.25,
                child: SvgPicture.asset(
                  data.doodlePath,
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          // Logo and name
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 54),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgPicture.asset(
                    'assets/Logo.svg',
                    height: 54,
                    colorFilter: const ColorFilter.mode(
                      Colors.white,
                      BlendMode.srcIn,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Serenique',
                    style: GoogleFonts.urbanist(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Page Content
  Widget _buildPageContent(OnboardingData data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
      child: Column(
        children: [
          // Animation/Illustration
          _buildAnimation(data),

          const SizedBox(height: 40),

          // Statistics badge
          _buildStatsBadge(data),

          const SizedBox(height: 24),

          // Title
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: GoogleFonts.urbanist(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: data.accentColor,
              letterSpacing: -0.6,
              height: 1.2,
            ),
          ),

          const SizedBox(height: 12),

          // Subtitle
          Text(
            data.subtitle,
            textAlign: TextAlign.center,
            style: GoogleFonts.urbanist(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: data.primaryColor,
              letterSpacing: 0.2,
            ),
          ),

          const SizedBox(height: 24),

          // Description
          Text(
            data.description,
            textAlign: TextAlign.center,
            style: GoogleFonts.urbanist(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.serenityBlue90,
              height: 1.6,
              letterSpacing: 0.1,
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  /// Animation Widget
  Widget _buildAnimation(OnboardingData data) {
    return Container(
      height: 280,
      width: double.infinity,
      child: data.animationType == AnimationType.lottie
          ? Lottie.asset(
              data.assetPath,
              height: 280,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return _buildFallbackAnimation(data);
              },
            )
          : SvgPicture.asset(data.assetPath, height: 340, fit: BoxFit.contain),
    );
  }

  /// Fallback animation if Lottie fails
  Widget _buildFallbackAnimation(OnboardingData data) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: data.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Icon(Iconsax.heart5, size: 80, color: data.primaryColor),
      ),
    );
  }

  /// Statistics Badge
  Widget _buildStatsBadge(OnboardingData data) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: data.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: data.primaryColor.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Iconsax.chart_215, color: data.accentColor, size: 24),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.stats,
                style: GoogleFonts.urbanist(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: data.accentColor,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                data.statsLabel,
                style: GoogleFonts.urbanist(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: data.primaryColor,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Bottom Navigation
  Widget _buildBottomNavigation(OnboardingData data) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
        child: Column(
          children: [
            // Page indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => _buildPageIndicator(index, data),
              ),
            ),

            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                // Skip button
                if (_currentPage < _pages.length - 1)
                  Expanded(
                    child: GestureDetector(
                      onTap: _skipToSignIn,
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.optimisticGray20,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Center(
                          child: Text(
                            'Skip',
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.serenityBlue70,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                if (_currentPage < _pages.length - 1) const SizedBox(width: 16),

                // Next/Get Started button
                Expanded(
                  flex: _currentPage == _pages.length - 1 ? 1 : 1,
                  child: GestureDetector(
                    onTap: _nextPage,
                    child: Container(
                      height: 56,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [data.primaryColor, data.secondaryColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [
                          BoxShadow(
                            color: data.primaryColor.withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _currentPage == _pages.length - 1
                                  ? 'Get Started'
                                  : 'Next',
                              style: GoogleFonts.urbanist(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(
                              Iconsax.arrow_right_3,
                              color: Colors.white,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Page Indicator Dot
  Widget _buildPageIndicator(int index, OnboardingData data) {
    final isActive = index == _currentPage;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      width: isActive ? 32 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive ? data.primaryColor : AppColors.optimisticGray30,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

/// Onboarding Data Model
class OnboardingData {
  final String title;
  final String subtitle;
  final String description;
  final AnimationType animationType;
  final String assetPath;
  final String doodlePath;
  final Color primaryColor;
  final Color secondaryColor;
  final Color accentColor;
  final String stats;
  final String statsLabel;

  OnboardingData({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.animationType,
    required this.assetPath,
    required this.doodlePath,
    required this.primaryColor,
    required this.secondaryColor,
    required this.accentColor,
    required this.stats,
    required this.statsLabel,
  });
}

enum AnimationType { lottie, svg }

/// Custom Painter for Curved Header
class _CurvedHeaderPainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;

  _CurvedHeaderPainter({
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [primaryColor, secondaryColor],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 15,
      size.width,
      size.height - 40,
    );
    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom Clipper for Curved Header
class _CurvedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 15,
      size.width,
      size.height - 40,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
