import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../services/auth_service.dart';
import '../utils/app_colors.dart';
import '../widgets/rotating_loader.dart';
import 'sign_in_screen.dart';
import 'email_verification_loading_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _authService = AuthService();
  
  // Controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  // State
  int _currentStep = 0; // 0 for personal details, 1 for email & password
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;
  String? _errorMessage;
  String? _selectedGender;
  String? _selectedProfession;
  
  // Error states for individual fields
  String? _nameError;
  String? _ageError;
  String? _genderError;
  String? _professionError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  
  final List<String> _genders = ['Male', 'Female', 'Other', 'Prefer not to say'];
  final List<String> _professions = [
    'Student',
    'Professional',
    'Business Owner',
    'Healthcare Worker',
    'Teacher',
    'Artist',
    'Engineer',
    'Other',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _nextStep() {
    // Clear all errors first
    setState(() {
      _nameError = null;
      _ageError = null;
      _genderError = null;
      _professionError = null;
      _errorMessage = null;
    });

    // Validate Step 1: Personal Details
    bool hasError = false;

    if (_nameController.text.trim().isEmpty) {
      setState(() {
        _nameError = 'Please enter your name';
        hasError = true;
      });
    }

    if (_ageController.text.trim().isEmpty) {
      setState(() {
        _ageError = 'Please enter your age';
        hasError = true;
      });
    } else {
      final age = int.tryParse(_ageController.text.trim());
      if (age == null || age < 13 || age > 120) {
        setState(() {
          _ageError = 'Please enter a valid age (13-120)';
          hasError = true;
        });
      }
    }

    if (_selectedGender == null) {
      setState(() {
        _genderError = 'Please select your gender';
        hasError = true;
      });
    }

    if (_selectedProfession == null) {
      setState(() {
        _professionError = 'Please select your profession';
        hasError = true;
      });
    }

    if (hasError) {
      setState(() {
        _errorMessage = 'Please fill all required fields';
      });
      return;
    }

    // Move to step 2
    setState(() {
      _currentStep = 1;
    });
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep = 0;
        _errorMessage = null;
        _emailError = null;
        _passwordError = null;
        _confirmPasswordError = null;
      });
    }
  }

  Future<void> _signUp() async {
    // Clear all errors first
    setState(() {
      _emailError = null;
      _passwordError = null;
      _confirmPasswordError = null;
      _errorMessage = null;
    });

    // Validate Step 2: Email & Password
    bool hasError = false;

    if (_emailController.text.trim().isEmpty) {
      setState(() {
        _emailError = 'Please enter your email';
        hasError = true;
      });
    }

    if (_passwordController.text.trim().isEmpty) {
      setState(() {
        _passwordError = 'Please enter your password';
        hasError = true;
      });
    } else if (_passwordController.text.trim().length < 6) {
      setState(() {
        _passwordError = 'Password must be at least 6 characters';
        hasError = true;
      });
    }

    if (_confirmPasswordController.text.trim().isEmpty) {
      setState(() {
        _confirmPasswordError = 'Please confirm your password';
        hasError = true;
      });
    } else if (_passwordController.text.trim() != _confirmPasswordController.text.trim()) {
      setState(() {
        _confirmPasswordError = 'Passwords do not match';
        hasError = true;
      });
    }

    if (hasError) {
      setState(() {
        _errorMessage = 'Please fix the errors above';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final age = int.parse(_ageController.text.trim());
      final result = await _authService.registerWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text.trim(),
        _nameController.text.trim(),
        age,
        _selectedGender!,
        _selectedProfession!,
      );

      if (result['success'] && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const EmailVerificationLoadingScreen(),
          ),
        );
      } else if (mounted) {
        setState(() {
          _errorMessage = result['message'] ?? 'Registration failed';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'An error occurred. Please try again.';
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
            top: MediaQuery.of(context).padding.top,
            left: 0,
            right: 0,
            height: screenHeight * 0.5,
            child: SvgPicture.asset(
              'assets/OTP.svg',
              width: MediaQuery.of(context).size.width,
              fit: BoxFit.fitWidth,
            ),
          ),
          
          // White curved content section on top
          Positioned(
            top: screenHeight * 0.38,
            left: 0,
            right: 0,
            bottom: 0,
            child: CustomPaint(
              painter: InvertedCurvedTopPainter(),
              child: Container(
                padding: EdgeInsets.only(top: 50),
                child: _buildSignUpForm(),
              ),
            ),
          ),
          
          // Title on blue background
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 0,
            right: 0,
            child: Text(
              _currentStep == 0 ? 'Personal Details' : 'Account Setup',
              textAlign: TextAlign.center,
              style: GoogleFonts.urbanist(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
          
          // Back Button on top
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(Iconsax.arrow_left_2, color: Colors.white),
                onPressed: () {
                  if (_currentStep == 1) {
                    _previousStep();
                  } else if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignUpForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          
          // Step Indicator
          Row(
            children: [
              _buildStepIndicator(0, 'Personal'),
              Expanded(
                child: Container(
                  height: 2,
                  color: _currentStep >= 1 
                      ? AppColors.serenityBlue60 
                      : AppColors.optimisticGray30,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
              _buildStepIndicator(1, 'Account'),
            ],
          ),

          const SizedBox(height: 32),
          
          // Show different forms based on current step
          if (_currentStep == 0) ..._buildPersonalDetailsForm() else ..._buildAccountSetupForm(),

          if (_errorMessage != null) ...[
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: GoogleFonts.urbanist(
                color: AppColors.empathyOrange60,
                fontSize: 14,
              ),
            ),
          ],

          const SizedBox(height: 32),

          // Next/Sign Up Button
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
              onPressed: _isLoading ? null : (_currentStep == 0 ? _nextStep : _signUp),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: _isLoading
                  ? const RotatingLoader(
                      color: Colors.white,
                      size: 40,
                    )
                  : Text(
                      _currentStep == 0 ? 'Next' : 'Sign Up',
                      style: GoogleFonts.urbanist(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 24),

          // Already have an account
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Already have an account? ",
                style: GoogleFonts.urbanist(
                  fontSize: 14,
                  color: AppColors.optimisticGray60,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const SignInScreen(),
                    ),
                  );
                },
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

  Widget _buildStepIndicator(int step, String label) {
    final isActive = _currentStep == step;
    final isCompleted = _currentStep > step;
    
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted || isActive
                ? AppColors.serenityBlue60
                : AppColors.optimisticGray30,
          ),
          child: Center(
            child: isCompleted
                ? Icon(Icons.check_circle_rounded, color: Colors.white, size: 24)
                : Text(
                    '${step + 1}',
                    style: GoogleFonts.urbanist(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.urbanist(
            fontSize: 12,
            color: isActive || isCompleted
                ? AppColors.serenityBlue60
                : AppColors.optimisticGray60,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildPersonalDetailsForm() {
    return [
      // Name Input
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Full Name',
            style: GoogleFonts.urbanist(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.optimisticGray90,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.optimisticGray20,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: _nameController,
              style: GoogleFonts.urbanist(
                fontSize: 15,
                color: AppColors.optimisticGray90,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Enter your full name...',
                hintStyle: GoogleFonts.urbanist(
                  color: AppColors.optimisticGray50,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
                prefixIcon: Container(
                  padding: const EdgeInsets.all(12),
                  child: Icon(
                    Iconsax.user,
                    color: AppColors.serenityBlue60,
                    size: 22,
                  ),
                ),
                errorText: _nameError,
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
                  borderSide: BorderSide(color: AppColors.empathyOrange60, width: 2),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.empathyOrange60, width: 2),
                ),
                filled: true,
                fillColor: AppColors.optimisticGray20,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ),
        ],
      ),

      const SizedBox(height: 16),

      // Age Input
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Age',
            style: GoogleFonts.urbanist(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.optimisticGray90,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.optimisticGray20,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: _ageController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.urbanist(
                fontSize: 15,
                color: AppColors.optimisticGray90,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Enter your age...',
                hintStyle: GoogleFonts.urbanist(
                  color: AppColors.optimisticGray50,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
                prefixIcon: Container(
                  padding: const EdgeInsets.all(12),
                  child: Icon(
                    Iconsax.calendar,
                    color: AppColors.serenityBlue60,
                    size: 22,
                  ),
                ),
                errorText: _ageError,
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
                  borderSide: BorderSide(color: AppColors.empathyOrange60, width: 2),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.empathyOrange60, width: 2),
                ),
                filled: true,
                fillColor: AppColors.optimisticGray20,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ),
        ],
      ),

      const SizedBox(height: 16),

      // Gender Dropdown
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gender',
            style: GoogleFonts.urbanist(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.optimisticGray90,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.optimisticGray20,
              borderRadius: BorderRadius.circular(16),
              border: _genderError != null 
                  ? Border.all(color: AppColors.empathyOrange60, width: 2)
                  : null,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedGender,
                    hint: Text(
                      'Select your gender...',
                      style: GoogleFonts.urbanist(
                        color: AppColors.optimisticGray50,
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    isExpanded: true,
                    icon: Icon(
                      Iconsax.arrow_down_1,
                      color: AppColors.serenityBlue60,
                    ),
                    style: GoogleFonts.urbanist(
                      fontSize: 15,
                      color: AppColors.optimisticGray90,
                      fontWeight: FontWeight.w500,
                    ),
                    items: _genders.map((String gender) {
                      return DropdownMenuItem<String>(
                        value: gender,
                        child: Text(gender),
                      );
                    }).toList(),
                    onChanged: (String? value) {
                      setState(() {
                        _selectedGender = value;
                        _genderError = null;
                      });
                    },
                  ),
                ),
                if (_genderError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8, left: 0),
                    child: Text(
                      _genderError!,
                      style: GoogleFonts.urbanist(
                        color: AppColors.empathyOrange60,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),

      const SizedBox(height: 16),

      // Profession Dropdown
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profession',
            style: GoogleFonts.urbanist(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.optimisticGray90,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.optimisticGray20,
              borderRadius: BorderRadius.circular(16),
              border: _professionError != null 
                  ? Border.all(color: AppColors.empathyOrange60, width: 2)
                  : null,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedProfession,
                    hint: Text(
                      'Select your profession...',
                      style: GoogleFonts.urbanist(
                        color: AppColors.optimisticGray50,
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    isExpanded: true,
                    icon: Icon(
                      Iconsax.arrow_down_1,
                      color: AppColors.serenityBlue60,
                    ),
                    style: GoogleFonts.urbanist(
                      fontSize: 15,
                      color: AppColors.optimisticGray90,
                      fontWeight: FontWeight.w500,
                    ),
                    items: _professions.map((String profession) {
                      return DropdownMenuItem<String>(
                        value: profession,
                        child: Text(profession),
                      );
                    }).toList(),
                    onChanged: (String? value) {
                      setState(() {
                        _selectedProfession = value;
                        _professionError = null;
                      });
                    },
                  ),
                ),
                if (_professionError != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8, left: 0),
                    child: Text(
                      _professionError!,
                      style: GoogleFonts.urbanist(
                        color: AppColors.empathyOrange60,
                        fontSize: 12,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildAccountSetupForm() {
    return [
      // Email Input
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Email Address',
            style: GoogleFonts.urbanist(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.optimisticGray90,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.optimisticGray20,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: GoogleFonts.urbanist(
                fontSize: 15,
                color: AppColors.optimisticGray90,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Enter your email...',
                hintStyle: GoogleFonts.urbanist(
                  color: AppColors.optimisticGray50,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
                prefixIcon: Container(
                  padding: const EdgeInsets.all(12),
                  child: Icon(
                    Iconsax.sms,
                    color: AppColors.serenityBlue60,
                    size: 22,
                  ),
                ),
                errorText: _emailError,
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
                  borderSide: BorderSide(color: AppColors.empathyOrange60, width: 2),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.empathyOrange60, width: 2),
                ),
                filled: true,
                fillColor: AppColors.optimisticGray20,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ),
        ],
      ),

      const SizedBox(height: 16),

      // Password Input
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Password',
            style: GoogleFonts.urbanist(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.optimisticGray90,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.optimisticGray20,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: _passwordController,
              obscureText: !_isPasswordVisible,
              style: GoogleFonts.urbanist(
                fontSize: 15,
                color: AppColors.optimisticGray90,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Enter your password...',
                hintStyle: GoogleFonts.urbanist(
                  color: AppColors.optimisticGray50,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
                prefixIcon: Container(
                  padding: const EdgeInsets.all(12),
                  child: Icon(
                    Iconsax.lock,
                    color: AppColors.serenityBlue60,
                    size: 22,
                  ),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                    color: AppColors.serenityBlue60,
                  ),
                  onPressed: () {
                    setState(() {
                      _isPasswordVisible = !_isPasswordVisible;
                    });
                  },
                ),
                errorText: _passwordError,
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
                  borderSide: BorderSide(color: AppColors.empathyOrange60, width: 2),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.empathyOrange60, width: 2),
                ),
                filled: true,
                fillColor: AppColors.optimisticGray20,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ),
        ],
      ),

      const SizedBox(height: 16),

      // Confirm Password Input
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Confirm Password',
            style: GoogleFonts.urbanist(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.optimisticGray90,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.optimisticGray20,
              borderRadius: BorderRadius.circular(16),
            ),
            child: TextField(
              controller: _confirmPasswordController,
              obscureText: !_isConfirmPasswordVisible,
              style: GoogleFonts.urbanist(
                fontSize: 15,
                color: AppColors.optimisticGray90,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Confirm your password...',
                hintStyle: GoogleFonts.urbanist(
                  color: AppColors.optimisticGray50,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
                prefixIcon: Container(
                  padding: const EdgeInsets.all(12),
                  child: Icon(
                    Iconsax.lock,
                    color: AppColors.serenityBlue60,
                    size: 22,
                  ),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isConfirmPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                    color: AppColors.serenityBlue60,
                  ),
                  onPressed: () {
                    setState(() {
                      _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                    });
                  },
                ),
                errorText: _confirmPasswordError,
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
                  borderSide: BorderSide(color: AppColors.empathyOrange60, width: 2),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: AppColors.empathyOrange60, width: 2),
                ),
                filled: true,
                fillColor: AppColors.optimisticGray20,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              ),
            ),
          ),
        ],
      ),
    ];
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
