import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iconsax/iconsax.dart';
import '../utils/app_colors.dart';
import '../services/auth_service.dart';
import 'sign_in_screen.dart';

/// Profile Screen - "My Journey"
/// 
/// Flat, silhouette-based design matching Serenique brand:
/// - Ultra-clean flat aesthetic (no gradients, shadows)
/// - Decorative doodle SVGs as background elements
/// - Bluish-whitish serenity palette + mindful maroon accents
/// - High whitespace for premium wellness feel
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  User? user;

  @override
  void initState() {
    super.initState();
    user = _authService.currentUser;
  }

  Future<void> _showLogoutConfirmation() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Sign Out',
          style: GoogleFonts.urbanist(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.serenityBlue90,
          ),
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: GoogleFonts.urbanist(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.serenityBlue70,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'Cancel',
              style: GoogleFonts.urbanist(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.serenityBlue70,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFFFE5E0),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Sign Out',
              style: GoogleFonts.urbanist(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFD84A5C),
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      _signOut();
    }
  }

  Future<void> _signOut() async {
    try {
      await _authService.signOut();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const SignInScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error signing out: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.optimisticGray10,
      body: SafeArea(
        child: Stack(
          children: [
            // Decorative doodle - top section behind avatar (extremely faint)
            Positioned(
              top: 60,
              right: -40,
              child: Opacity(
                opacity: 0.08,
                child: SvgPicture.asset(
                  'assets/doodle_4.svg',
                  width: 300,
                  height: 300,
                ),
              ),
            ),
            
            // Chatbot decoration - bottom-right corner
            Positioned(
              bottom: 40,
              right: -50,
              child: Opacity(
                opacity: 0.12,
                child: SvgPicture.asset(
                  'assets/Chatbot.svg',
                  width: 200,
                  height: 200,
                ),
              ),
            ),
            
            // Main content
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // App Bar Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            // Silhouette user icon
                            Icon(
                              Iconsax.user,
                              color: AppColors.serenityBlue70,
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'My Journey',
                              style: GoogleFonts.urbanist(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: AppColors.serenityBlue90,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                        // Refresh/Sign out button
                        IconButton(
                          icon: Icon(
                            Iconsax.logout,
                            color: AppColors.serenityBlue70,
                            size: 22,
                          ),
                          onPressed: _showLogoutConfirmation,
                          tooltip: 'Sign Out',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                ),

                // Profile Content
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),

                        // Profile Avatar Section (modern, compact)
                        TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 600),
                          tween: Tween<double>(begin: 0.0, end: 1.0),
                          curve: Curves.easeOut,
                          builder: (context, value, child) {
                            return Transform.scale(
                              scale: value,
                              child: Opacity(opacity: value, child: child),
                            );
                          },
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: AppColors.serenityBlue60.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Iconsax.user5,
                              size: 50,
                              color: AppColors.serenityBlue70,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // User Info Card (clean, flat, airy)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.optimisticGray20,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              // Name
                              Text(
                                user?.displayName ?? 'User',
                                style: GoogleFonts.urbanist(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.serenityBlue90,
                                  letterSpacing: -0.3,
                                ),
                              ),
                              const SizedBox(height: 12),
                              // Email with icon
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Iconsax.sms,
                                    size: 16,
                                    color: AppColors.serenityBlue60,
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      user?.email ?? '',
                                      style: GoogleFonts.urbanist(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.serenityBlue70,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Progress & Stats Card (flat pastel with faint doodle)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: AppColors.gentleGreen60.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.gentleGreen60.withOpacity(0.15),
                              width: 1,
                            ),
                          ),
                          child: Stack(
                            children: [
                              // Faint doodle behind this card
                              Positioned(
                                top: -20,
                                left: -30,
                                child: Opacity(
                                  opacity: 0.06,
                                  child: SvgPicture.asset(
                                    'assets/doodle_5.svg',
                                    width: 180,
                                    height: 180,
                                  ),
                                ),
                              ),
                              
                              // Content
                              Column(
                                children: [
                                  // Silhouette analytics icon
                                  Icon(
                                    Iconsax.chart_215,
                                    size: 44,
                                    color: AppColors.gentleGreen70,
                                  ),
                                  const SizedBox(height: 14),
                                  // Title (bold)
                                  Text(
                                    'Your Progress & Stats',
                                    style: GoogleFonts.urbanist(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.serenityBlue90,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Description (muted grey)
                                  Text(
                                    'Track your mental wellness journey with detailed insights and analytics',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.urbanist(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.serenityBlue70,
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  // Coming Soon pill (small, flat, subtle)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.gentleGreen60.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Text(
                                      'Coming Soon',
                                      style: GoogleFonts.urbanist(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.gentleGreen70,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),
                      ],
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
}
