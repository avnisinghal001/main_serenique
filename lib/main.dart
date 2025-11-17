import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'widgets/app_start_wrapper.dart';
import 'utils/app_colors.dart';
import 'screens/email_verification_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); //Always call this BEFORE any Firebase/native operations in main()
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Serenique',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.serenityBlue10,
        textTheme: GoogleFonts.urbanistTextTheme(
          Theme.of(context).textTheme.apply(
            bodyColor: AppColors.serenityBlue90,
            displayColor: AppColors.serenityBlue90,
          ),
        ),
      ),
      home: const AppStartWrapper(),
      routes: {
        '/onboarding': (context) => const OnboardingScreen(),
        '/email-verification': (context) => const EmailVerificationScreen(),
        '/welcome': (context) => const WelcomeScreen(),
        '/quiz': (context) => const QuizScreen(),
        '/dashboard': (context) => const MainNavigationScreen(),
      },
    );
  }
}
