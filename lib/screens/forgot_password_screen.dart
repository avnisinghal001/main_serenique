import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../utils/app_colors.dart';
import '../services/auth_service.dart';
import 'sign_in_screen.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final AuthService _authService = AuthService();
  
  bool _isLoading = false;
  bool _emailSent = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    if (_emailController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your email';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.resetPassword(_emailController.text.trim());

      if (mounted) {
        setState(() {
          _emailSent = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to send reset email. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Scaffold(
      backgroundColor: AppColors.serenityBlue60,
      body: Stack(
        children: [
          // Blue background gradient - full screen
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
          
          // OTP SVG - positioned behind white content
          Positioned(
            top: MediaQuery.of(context).padding.top ,
            left: 0,
            right: 0,
            height: screenHeight * 0.5,
            child: SvgPicture.asset(
              'assets/OTP.svg',
              width: MediaQuery.of(context).size.width,
              fit: BoxFit.fitWidth,
            ),
          ),
          
          // White curved content section on top (index 1)
          Positioned(
            top: screenHeight * 0.45,
            left: 0,
            right: 0,
            bottom: 0,
            child: CustomPaint(
              painter: InvertedCurvedTopPainter(),
              child: Container(
                padding: EdgeInsets.only(top: 40),
                child: _buildContent(context),
              ),
            ),
          ),
          
          
          
          // Back Button on top
          // Positioned(
          //   top: MediaQuery.of(context).padding.top + 10,
          //   left: 16,
          //   child: Container(
          //     decoration: BoxDecoration(
          //       color: Colors.white.withOpacity(0.2),
          //       shape: BoxShape.circle,
          //     ),
          //     child: IconButton(
          //       icon: Icon(Iconsax.arrow_left_2, color: Colors.white),
          //       onPressed: () {
          //         if (Navigator.of(context).canPop()) {
          //           Navigator.of(context).pop();
          //         }
          //       },
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_emailSent) {
      return _buildSuccessScreen(context);
    }
    return _buildEmailInputScreen(context);
  }

  Widget _buildEmailInputScreen(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          
          Text(
            'Enter your email address and we\'ll send you a link to reset your password.',
            style: GoogleFonts.urbanist(
              fontSize: 16,
              color: AppColors.optimisticGray70,
              height: 1.5,
            ),
            
          ),
          
          const SizedBox(height: 32),
          
          // Email Input
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: GoogleFonts.urbanist(fontSize: 16),
            decoration: InputDecoration(
              hintText: 'Email',
              hintStyle: GoogleFonts.urbanist(
                color: AppColors.optimisticGray40,
              ),
              prefixIcon: Icon(
                Iconsax.sms,
                color: AppColors.optimisticGray60,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.serenityBlue60, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.errorColor, width: 2),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.errorColor, width: 2),
              ),
              filled: true,
              fillColor: AppColors.surfaceColor,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),

          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: GoogleFonts.urbanist(
                color: AppColors.empathyOrange60,
                fontSize: 14,
              ),
            ),
          ],

          const SizedBox(height: 32),

          // Send Reset Link Button
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.serenityBlue60,
                  AppColors.serenityBlue80,
                ],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: ElevatedButton(
              onPressed: _isLoading ? null : _sendResetEmail,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      'Send Reset Link',
                      style: GoogleFonts.urbanist(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 24),

          // Back to Sign In
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Remember your password? ",
                style: GoogleFonts.urbanist(
                  fontSize: 14,
                  color: AppColors.optimisticGray60,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Text(
                  'Sign In',
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.empathyOrange60,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessScreen(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 40),
          
          // Success Icon
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.gentleGreen20,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Iconsax.tick_circle,
              size: 60,
              color: AppColors.gentleGreen70,
            ),
          ),
          
          const SizedBox(height: 32),
          
          Text(
            'Check Your Email',
            style: GoogleFonts.urbanist(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.optimisticGray90,
            ),
          ),
          
          const SizedBox(height: 16),
          
          Text(
            'We\'ve sent a password reset link to',
            textAlign: TextAlign.center,
            style: GoogleFonts.urbanist(
              fontSize: 16,
              color: AppColors.optimisticGray70,
            ),
          ),
          
          const SizedBox(height: 8),
          
          Text(
            _emailController.text,
            textAlign: TextAlign.center,
            style: GoogleFonts.urbanist(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.serenityBlue70,
            ),
          ),
          
          const SizedBox(height: 32),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.optimisticGray10,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      Iconsax.information,
                      color: AppColors.serenityBlue60,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Check your spam folder if you don\'t see the email',
                        style: GoogleFonts.urbanist(
                          fontSize: 14,
                          color: AppColors.optimisticGray70,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Iconsax.clock,
                      color: AppColors.empathyOrange60,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'The reset link will expire in 1 hour',
                        style: GoogleFonts.urbanist(
                          fontSize: 14,
                          color: AppColors.optimisticGray70,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),

          // Resend Button
          TextButton(
            onPressed: () {
              setState(() {
                _emailSent = false;
                _errorMessage = null;
              });
            },
            child: Text(
              'Didn\'t receive the email? Resend',
              style: GoogleFonts.urbanist(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.serenityBlue70,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Back to Sign In Button
          Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.serenityBlue60,
                  AppColors.serenityBlue80,
                ],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (context) => SignInScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: Text(
                'Back to Sign In',
                style: GoogleFonts.urbanist(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Inverted white curved top painter
class InvertedCurvedTopPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, size.height * 0.08)  // Start point on left side
      ..quadraticBezierTo(
        size.width * 0.5,           // Control point X (center)
        -size.height * 0.05,        // Control point Y (curved upward/inverted)
        size.width,                 // End point X (right side)
        size.height * 0.08,         // End point Y (same as start)
      )
      ..lineTo(size.width, size.height)  // Draw down to bottom right
      ..lineTo(0, size.height)           // Draw to bottom left
      ..close();                          // Close the path

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
