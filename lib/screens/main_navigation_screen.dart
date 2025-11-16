import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import '../utils/app_colors.dart';
import 'dashboard_screen.dart';
import 'toolkit_screen.dart';
import 'profile_screen.dart';

/// Main Navigation Screen - Flat UI Design
/// 
/// Modern SF-company grade bottom nav with:
/// - Center floating Toolkit FAB
/// - Smooth curved wave indentation
/// - Dashboard (left) & Profile (right) tabs
/// - Ultra-flat, silhouette-style design
/// - Bluish-whitish Serenique theme
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late PageController _pageController;
  late AnimationController _fabAnimationController;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const ToolkitScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _onNavItemTapped(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onFABTapped() {
    // Animate FAB press
    _fabAnimationController.forward().then((_) {
      _fabAnimationController.reverse();
    });
    
    // Navigate to Toolkit
    _onNavItemTapped(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: _onPageChanged,
        physics: const BouncingScrollPhysics(),
        children: _screens,
      ),
      extendBody: true,
      bottomNavigationBar: _buildModernNavBar(),
      floatingActionButton: _buildCenterFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  /// Modern Flat Bottom Navigation Bar with Curved Wave
  Widget _buildModernNavBar() {
    return ClipPath(
      clipper: _NavBarNotchClipper(),
      child: Container(
        height: 75,
        decoration: BoxDecoration(
          color: AppColors.serenityBlue10,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left - Dashboard
                Expanded(
                  child: _buildNavTab(
                    icon: Iconsax.home,
                    activeIcon: Iconsax.home_15,
                    label: 'Dashboard',
                    index: 0,
                  ),
                ),
                
                // Center spacer for FAB
                const SizedBox(width: 120),
                
                // Right - Profile
                Expanded(
                  child: _buildNavTab(
                    icon: Iconsax.profile_circle,
                    activeIcon: Iconsax.profile_circle5,
                    label: 'Profile',
                    index: 2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Center Floating Action Button - Toolkit
  Widget _buildCenterFAB() {
    final isActive = _currentIndex == 1;
    
    return AnimatedBuilder(
      animation: _fabAnimationController,
      builder: (context, child) {
        final scale = 1.0 - (_fabAnimationController.value * 0.03);
        
        return Transform.translate(
          offset: const Offset(0, -12),
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: isActive 
                    ? AppColors.serenityBlue70 
                    : AppColors.serenityBlue60,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (isActive 
                        ? AppColors.serenityBlue70 
                        : AppColors.serenityBlue60).withOpacity(0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _onFABTapped,
                  customBorder: const CircleBorder(),
                  splashColor: AppColors.optimisticGray10.withOpacity(0.2),
                  highlightColor: AppColors.optimisticGray10.withOpacity(0.1),
                  child: Center(
                    child: Icon(
                      Iconsax.health,
                      color: AppColors.optimisticGray10,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Navigation Tab Item (Left/Right)
  Widget _buildNavTab({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
  }) {
    final isActive = _currentIndex == index;
    
    return GestureDetector(
      onTap: () => _onNavItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon - stroke when inactive, filled when active
            AnimatedScale(
              scale: isActive ? 1.0 : 0.97,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              child: Icon(
                isActive ? activeIcon : icon,
                size: 24,
                color: isActive
                    ? AppColors.serenityBlue70
                    : AppColors.serenityBlue60,
              ),
            ),
            
            const SizedBox(height: 4),
            
            // Label
            Text(
              label,
              style: GoogleFonts.urbanist(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive
                    ? AppColors.serenityBlue70
                    : AppColors.serenityBlue60,
                letterSpacing: 0.2,
              ),
            ),
            
            const SizedBox(height: 4),
            
            // Active indicator - minimal dot
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: isActive ? 4 : 0,
              height: isActive ? 4 : 0,
              decoration: BoxDecoration(
                color: AppColors.serenityBlue70,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom Clipper for Smooth Curved Notch
class _NavBarNotchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    
    // Notch parameters - smooth and elevated
    final centerX = size.width / 2;
    final fabRadius = 32.0; // Half of 64px FAB
    final notchRadius = fabRadius + 12.0; // Extra space around FAB
    final smoothCurve = 20.0; // Smooth transition curve
    
    // Start from top left with rounded corner
    path.moveTo(0, 24);
    path.quadraticBezierTo(0, 0, 24, 0);
    
    // Left flat section
    path.lineTo(centerX - notchRadius - smoothCurve, 0);
    
    // Smooth curve into the notch (left side)
    path.quadraticBezierTo(
      centerX - notchRadius,
      0,
      centerX - notchRadius + 10,
      10,
    );
    
    // Create the circular notch using arc
    path.arcToPoint(
      Offset(centerX + notchRadius - 10, 10),
      radius: Radius.circular(notchRadius),
      clockwise: false,
    );
    
    // Smooth curve out of the notch (right side)
    path.quadraticBezierTo(
      centerX + notchRadius,
      0,
      centerX + notchRadius + smoothCurve,
      0,
    );
    
    // Right flat section
    path.lineTo(size.width - 24, 0);
    
    // Top right rounded corner
    path.quadraticBezierTo(size.width, 0, size.width, 24);
    
    // Bottom edge
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
