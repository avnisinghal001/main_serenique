import 'package:flutter/material.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import 'welcome_screen.dart';
import 'sign_in_screen.dart';

/// Email Verification Screen - Flat UI Design
/// 
/// Unified screen for both signup and signin flows
/// Design: Clean, minimal, flat aesthetic with inverted circle layout
/// - No glassmorphism, no floating animations, no glow effects
/// - Flat progress indicator
/// - Simple icon without effects
/// - Clear typography and spacing
/// - Matches app's flat UI theme
class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final AuthService _authService = AuthService();
  Timer? _verificationTimer;
  bool _isVerified = false;
  bool _isResending = false;
  bool _emailResent = false;

  @override
  void initState() {
    super.initState();
    _startVerificationCheck();
  }

  @override
  void dispose() {
    _verificationTimer?.cancel();
    super.dispose();
  }

  void _startVerificationCheck() {
    _verificationTimer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      await _authService.currentUser?.reload();
      final user = _authService.currentUser;

      if (user?.emailVerified ?? false) {
        if (mounted) {
          setState(() {
            _isVerified = true;
          });

          // Navigate to welcome screen after brief delay
          Future.delayed(const Duration(milliseconds: 800), () {
            if (mounted) {
              Navigator.of(context).pushReplacement(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      const WelcomeScreen(),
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
          });

          timer.cancel();
        }
      }
    });
  }

  Future<void> _resendVerificationEmail() async {
    if (_isResending) return;

    setState(() {
      _isResending = true;
      _emailResent = false;
    });

    try {
      await _authService.sendVerificationEmail();
      
      if (mounted) {
        setState(() {
          _emailResent = true;
        });

        // Reset the flag after 3 seconds
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _emailResent = false;
            });
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to resend email: $e'),
            backgroundColor: AppColors.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isResending = false;
        });
      }
    }
  }

  Future<void> _signOut() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const SignInScreen()),
        (route) => false,
      );
    }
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

          // Email icon - simple, no animations
          Positioned(
            top: MediaQuery.of(context).padding.top + 80,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isVerified ? Icons.check_circle_outline : Icons.email_outlined,
                  size: 60,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // White curved content section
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
                      // Status headline
                      Text(
                        _isVerified ? 'Email Verified!' : 'Verify Your Email',
                        style: GoogleFonts.urbanist(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: _isVerified 
                              ? AppColors.gentleGreen80 
                              : AppColors.serenityBlue90,
                          height: 1.2,
                          letterSpacing: -0.5,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Instructions
                      Text(
                        _isVerified
                            ? 'Great! Your email has been verified. Redirecting you...'
                            : 'We\'ve sent a verification link to your email address. Please check your inbox and click the link to continue.',
                        style: GoogleFonts.urbanist(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.serenityBlue70,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Progress indicator - flat style
                      if (!_isVerified) ...[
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
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.serenityBlue70,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  'Waiting for verification...',
                                  style: GoogleFonts.urbanist(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.serenityBlue80,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Resend button - flat design
                        GestureDetector(
                          onTap: _isResending ? null : _resendVerificationEmail,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: _emailResent 
                                  ? AppColors.gentleGreen60 
                                  : AppColors.serenityBlue70,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: _isResending
                                ? const Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white,
                                        ),
                                      ),
                                    ),
                                  )
                                : Text(
                                    _emailResent ? 'Email Sent!' : 'Resend Verification Email',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.urbanist(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Info card - flat style
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppColors.zenYellow60.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.zenYellow60.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 22,
                                color: AppColors.zenYellow80,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Can\'t find the email? Check your spam folder or try resending.',
                                  style: GoogleFonts.urbanist(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.serenityBlue90,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Sign out option
                        Center(
                          child: TextButton(
                            onPressed: _signOut,
                            child: Text(
                              'Sign Out',
                              style: GoogleFonts.urbanist(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.serenityBlue60,
                              ),
                            ),
                          ),
                        ),
                      ],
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

/// Inverted curved top painter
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
