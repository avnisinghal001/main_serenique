import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax/iconsax.dart';
import '../utils/app_colors.dart';
import 'grounding_techniques_screen.dart';
import 'breathing_exercises_screen.dart';
import 'mindfulness_meditation_screen.dart';
import 'body_relaxation_screen.dart';
import 'serebot_chat_screen.dart';

/// Wellness Toolkit Screen - Flat UI Design
///
/// SF-startup style with:
/// - Ultra-clean flat aesthetic
/// - Silhouette-driven design
/// - Decorative doodle SVGs
/// - Bluish-whitish Serenique theme
/// - High whitespace discipline
///
/// Features:
/// - Grounding Techniques
/// - Breathing Exercises
/// - Mindfulness Meditation
/// - Body Relaxation Tools
class ToolkitScreen extends StatefulWidget {
  const ToolkitScreen({super.key});

  @override
  State<ToolkitScreen> createState() => _ToolkitScreenState();
}

class _ToolkitScreenState extends State<ToolkitScreen> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.optimisticGray10,
      body: Stack(
        children: [
          // Large background doodle - top-right

          // Chatbot decoration - bottom-right
          Positioned(
            bottom: 80,
            right: -60,
            child: Opacity(
              opacity: 0.12,
              child: SvgPicture.asset(
                'assets/Chatbot.svg',
                width: 250,
                height: 250,
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),

                    // Header Section
                    Text(
                      'Wellness Toolkit',
                      style: GoogleFonts.urbanist(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: AppColors.serenityBlue90,
                        letterSpacing: -0.8,
                        height: 1.1,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Choose a tool that feels right for you',
                      style: GoogleFonts.urbanist(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.serenityBlue60,
                        letterSpacing: 0.1,
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Chat with Serebot Card

                    // Toolkit Grid - 2x2
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 20,
                      childAspectRatio: 0.88,
                      children: [
                        _buildToolkitCard(
                          context: context,
                          index: 0,
                          title: 'Grounding',
                          subtitle: 'Stay present',
                          icon: Iconsax.tree,
                          backgroundColor: AppColors.gentleGreen10,
                          iconColor: AppColors.gentleGreen60,
                          titleColor: AppColors.gentleGreen90,
                          subtitleColor: AppColors.gentleGreen70,
                          doodleAsset: 'assets/doodle_6.svg',
                          onTap: () => _navigateToScreen(
                            context,
                            const GroundingTechniquesScreen(),
                          ),
                        ),

                        _buildToolkitCard(
                          context: context,
                          index: 1,
                          title: 'Breathing',
                          subtitle: 'Find calm',
                          icon: Iconsax.wind_2,
                          backgroundColor: AppColors.empathyOrange10,
                          iconColor: AppColors.empathyOrange60,
                          titleColor: AppColors.empathyOrange90,
                          subtitleColor: AppColors.empathyOrange70,
                          doodleAsset: 'assets/doodle_6.svg',
                          onTap: () => _navigateToScreen(
                            context,
                            const BreathingExercisesScreen(),
                          ),
                        ),

                        _buildToolkitCard(
                          context: context,
                          index: 2,
                          title: 'Mindfulness',
                          subtitle: 'Be aware',
                          icon: Iconsax.lovely,
                          backgroundColor: AppColors.mindfulMaroon10,
                          iconColor: AppColors.mindfulMaroon60,
                          titleColor: AppColors.mindfulMaroon90,
                          subtitleColor: AppColors.mindfulMaroon70,
                          doodleAsset: 'assets/doodle_6.svg',
                          onTap: () => _navigateToScreen(
                            context,
                            const MindfulnessMeditationScreen(),
                          ),
                        ),

                        _buildToolkitCard(
                          context: context,
                          index: 3,
                          title: 'Relaxation',
                          subtitle: 'Release tension',
                          icon: Iconsax.heart,
                          backgroundColor: AppColors.serenityBlue10,
                          iconColor: AppColors.serenityBlue60,
                          titleColor: AppColors.serenityBlue90,
                          subtitleColor: AppColors.serenityBlue70,
                          doodleAsset: 'assets/doodle_6.svg',
                          onTap: () => _navigateToScreen(
                            context,
                            const BodyRelaxationScreen(),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),
                    _buildSerebotCard(),

                    const SizedBox(height: 100), // Space for bottom nav
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Navigate with smooth transition
  void _navigateToScreen(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 0.05);
          const end = Offset.zero;
          const curve = Curves.easeOut;

          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));

          var fadeAnimation = Tween(
            begin: 0.0,
            end: 1.0,
          ).animate(CurvedAnimation(parent: animation, curve: curve));

          return SlideTransition(
            position: animation.drive(tween),
            child: FadeTransition(opacity: fadeAnimation, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  /// Chat with Serebot Card
  Widget _buildSerebotCard() {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const SerebotChatScreen()),
        );
      },
      child: Container(
        width: double.infinity,
        height: 150,
        decoration: BoxDecoration(
          color: AppColors.mindfulMaroon60.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.mindfulMaroon60.withOpacity(0.15),
            width: 1.5,
          ),
        ),
        child: Stack(
          children: [
            // Background SVG - fills entire container
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Opacity(
                  opacity: 0.95,
                  child: SvgPicture.asset(
                    'assets/Serebot.svg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),

            // Content on top - z-index 1
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Text content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Chat with Serebot',
                            style: GoogleFonts.urbanist(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.mindfulMaroon90,
                              letterSpacing: -0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Your AI companion',
                            style: GoogleFonts.urbanist(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.mindfulMaroon70,
                              height: 1.2,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Arrow icon
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.mindfulMaroon70,
                      size: 22,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build Flat Toolkit Card
  Widget _buildToolkitCard({
    required BuildContext context,
    required int index,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color backgroundColor,
    required Color iconColor,
    required Color titleColor,
    required Color subtitleColor,
    required String doodleAsset,
    required VoidCallback onTap,
  }) {
    final isHovered = _hoveredIndex == index;

    return GestureDetector(
      onTap: onTap,
      onTapDown: (_) => setState(() => _hoveredIndex = index),
      onTapUp: (_) => setState(() => _hoveredIndex = null),
      onTapCancel: () => setState(() => _hoveredIndex = null),
      child: AnimatedScale(
        scale: isHovered ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        child: Container(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: iconColor.withOpacity(0.15), width: 1.5),
          ),
          child: Stack(
            children: [
              // Background doodle inside card - fills entire container
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Opacity(
                    opacity: 0.25,
                    child: SvgPicture.asset(
                      doodleAsset,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                    ),
                  ),
                ),
              ),

              // Card content on top
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: iconColor.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: iconColor, size: 28),
                    ),

                    const Spacer(),

                    // Title
                    Text(
                      title,
                      style: GoogleFonts.urbanist(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                        letterSpacing: -0.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    // Subtitle
                    Text(
                      subtitle,
                      style: GoogleFonts.urbanist(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: subtitleColor,
                        letterSpacing: 0.1,
                      ),
                    ),

                    const SizedBox(height: 4),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
