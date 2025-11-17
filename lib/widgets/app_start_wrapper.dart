import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_wrapper.dart';
import '../screens/onboarding_screen.dart';
import '../widgets/rotating_loader.dart';
import '../utils/app_colors.dart';

/// App Start Wrapper - Decides whether to show onboarding or auth flow
/// 
/// Shows onboarding screen on first launch, then auth wrapper for subsequent launches
class AppStartWrapper extends StatefulWidget {
  const AppStartWrapper({super.key});

  @override
  State<AppStartWrapper> createState() => _AppStartWrapperState();
}

class _AppStartWrapperState extends State<AppStartWrapper> {
  bool _isLoading = true;
  bool _hasSeenOnboarding = false;

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  Future<void> _checkOnboardingStatus() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasSeenOnboarding = prefs.getBool('hasSeenOnboarding') ?? false;
      
      if (mounted) {
        setState(() {
          _hasSeenOnboarding = hasSeenOnboarding;
          _isLoading = false;
        });
      }
    } catch (e) {
      // If there's an error, show onboarding to be safe
      if (mounted) {
        setState(() {
          _hasSeenOnboarding = false;
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.serenityBlue60,
        body: Center(
          child: RotatingLoader(
            color: Colors.white,
            size: 100,
          ),
        ),
      );
    }

    // Show onboarding if user hasn't seen it yet
    if (!_hasSeenOnboarding) {
      return const OnboardingScreen();
    }

    // Otherwise, show auth wrapper (login/dashboard)
    return const AuthWrapper();
  }
}
