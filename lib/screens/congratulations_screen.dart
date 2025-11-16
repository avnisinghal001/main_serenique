import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../utils/app_colors.dart';
import '../services/persona_service.dart';
import 'main_navigation_screen.dart';

class CongratulationsScreen extends StatefulWidget {
  const CongratulationsScreen({super.key});

  @override
  State<CongratulationsScreen> createState() => _CongratulationsScreenState();
}

class _CongratulationsScreenState extends State<CongratulationsScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _shimmerController;
  
  final PersonaService _personaService = PersonaService();
  Map<String, dynamic>? _persona;
  bool _isLoading = true;
  String _personaMessage = '';
  bool _isPersonaSummaryExpanded = false;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    );

    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );

    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat();

    _scaleController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _fadeController.forward();
    });
    
    // Fetch persona
    _fetchPersona();
  }
  
  Future<void> _fetchPersona() async {
    try {
      print('🔄 CongratulationsScreen: Fetching generated persona...');
      
      // Add a delay to ensure the persona generation has completed
      // and the backend has saved it to Firestore
      await Future.delayed(const Duration(milliseconds: 2500));
      
      print('🔍 CongratulationsScreen: Attempting to retrieve persona from backend...');
      final persona = await _personaService.getPersona();
      
      if (persona != null && mounted) {
        print('✅ CongratulationsScreen: Persona retrieved successfully!');
        print('   Communication Style: ${persona['personality_profile']['communication_style']}');
        
        setState(() {
          _persona = persona;
          _personaMessage = _buildPersonaMessage(persona);
          _isLoading = false;
        });
        print('✅ CongratulationsScreen: Persona message generated and UI updated');
      } else {
        print('⚠️  CongratulationsScreen: No persona found, using default message');
        setState(() {
          _isLoading = false;
          _personaMessage = 'Your responses will help us personalize your experience and provide better support tailored to your needs.';
        });
      }
    } catch (e, stackTrace) {
      print('❌ CongratulationsScreen: Error fetching persona');
      print('   Error: $e');
      print('   Stack trace: $stackTrace');
      
      if (mounted) {
        setState(() {
          _isLoading = false;
          _personaMessage = 'Your responses will help us personalize your experience and provide better support tailored to your needs.';
        });
      }
    }
  }
  
  String _buildPersonaMessage(Map<String, dynamic> persona) {
    final profile = persona['personality_profile'];
    final strengths = (profile['strengths'] as List).join(', ');
    final commStyle = profile['communication_style'];
    final stressor = profile['primary_stressor'];
    
    return 'Based on your responses, we\'ve created a personalized experience just for you. '
           'You have a $commStyle communication style and we understand that $stressor '
           'can sometimes feel challenging. Your natural strengths include $strengths, '
           'which are wonderful qualities that will guide our journey together. '
           'Think of me as your companion in this wellness journey. '
           'I\'m here to listen, understand and walk alongside you, offering gentle guidance whenever you need it. '
           'Together, we\'ll explore tools and insights tailored specifically to help you feel more balanced, '
           'calm and empowered in your daily life.';
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _fadeController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _navigateToHome() {
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MainNavigationScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.optimisticGray10,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 32.0,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),

                // Animated success icon with modern design
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.serenityBlue60,
                          AppColors.serenityBlue70,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.serenityBlue60.withOpacity(0.4),
                          blurRadius: 32,
                          spreadRadius: 0,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    
                      child: Icon(
                        Icons.check_circle_rounded,
                        size: 80,
                        color: Colors.white,
                      ),
                  ),
                ),

                const SizedBox(height: 40),

                // Title section with modern typography
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      Text(
                        'You\'re all Set Up!',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: AppColors.serenityBlue80,
                          height: 1.2,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Achievement cards with modern icons
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      _buildModernCheckItem(
                        title: 'Profile setup complete',
                        color: AppColors.gentleGreen60,
                        gradientColors: [
                          AppColors.gentleGreen60.withOpacity(0.15),
                          AppColors.gentleGreen70.withOpacity(0.08),
                        ],
                        shimmerColors: [
                          Colors.white.withOpacity(0.0),
                          Colors.white.withOpacity(0.4),
                          Colors.white.withOpacity(0.0),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildModernCheckItem(
                        title: 'Preferences saved',
                        color: AppColors.serenityBlue60,
                        gradientColors: [
                          AppColors.serenityBlue60.withOpacity(0.15),
                          AppColors.serenityBlue70.withOpacity(0.08),
                        ],
                        shimmerColors: [
                          Colors.white.withOpacity(0.0),
                          Colors.white.withOpacity(0.5),
                          Colors.white.withOpacity(0.0),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildModernCheckItem(
                        title: 'Ready to explore',
                        color: AppColors.mindfulPeach60,
                        gradientColors: [
                          AppColors.mindfulPeach60.withOpacity(0.15),
                          AppColors.mindfulPeach70.withOpacity(0.08),
                        ],
                        shimmerColors: [
                          Colors.white.withOpacity(0.0),
                          Colors.white.withOpacity(0.35),
                          Colors.white.withOpacity(0.0),
                        ],
                      ),
                    ],
                  ),
                ),


                const SizedBox(height: 40),

                // Modern continue button
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.serenityBlue60,
                          AppColors.serenityBlue70,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.serenityBlue60.withOpacity(0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _navigateToHome,
                        borderRadius: BorderRadius.circular(16),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Continue to Home',
                                style: GoogleFonts.inter(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Iconsax.arrow_right_34,
                                color: Colors.white,
                                size: 22,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModernCheckItem({
    required String title,
    required Color color,
    required List<Color> gradientColors,
    required List<Color> shimmerColors,
  }) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 600),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(20 * (1 - value), 0),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: AnimatedBuilder(
        animation: _shimmerController,
        builder: (context, child) {
          return Container(
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradientColors,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: color.withOpacity(0.25),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Shimmer effect overlay - Full container
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: AnimatedBuilder(
                      animation: _shimmerController,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(
                            400 * (_shimmerController.value * 2 - 1),
                            0,
                          ),
                          child: Container(
                            width: double.infinity,
                            height: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: shimmerColors,
                                stops: const [0.0, 0.5, 1.0],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                // Content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: GoogleFonts.urbanist(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            letterSpacing: 0.3,
                            height: 1.2,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Iconsax.tick_circle5,
                        color: color,
                        size: 26,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
