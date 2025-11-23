import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:iconsax/iconsax.dart';
import 'dart:ui';
import 'dart:math' as math;
import '../utils/app_colors.dart';
import '../services/auth_service.dart';
import '../services/activity_service.dart';
import '../widgets/rotating_loader.dart';
import 'sign_in_screen.dart';
import 'serebot_chat_screen.dart';

/// Dashboard Screen - Flat UI Design
///
/// SF-company grade minimalist design with:
/// - Clean flat aesthetic (no gradients, no shadows)
/// - Silhouette-style icons and illustrations
/// - Bluish-whitish theme from AppColors
/// - High whitespace discipline
/// - Modern typography
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AuthService _authService = AuthService();
  final ActivityService _activityService = ActivityService();
  User? user;
  late String dailyQuote;
  late String dailyAuthor;
  Map<String, int> _weeklyActivity = {};
  bool _isLoadingActivity = true;
  bool _isRefreshing = false;

  // List of wellness quotes
  final List<Map<String, String>> _quotes = [
    {
      "quote": "Peace comes from within. Do not seek it without.",
      "author": "Buddha",
    },
    {
      "quote": "The present moment is the only moment available to us.",
      "author": "Thich Nhat Hanh",
    },
    {
      "quote": "The mind is everything. What you think, you become.",
      "author": "Buddha",
    },
    {
      "quote": "You must be the change you wish to see in the world.",
      "author": "Mahatma Gandhi",
    },
    {"quote": "Happiness depends upon ourselves.", "author": "Aristotle"},
    {
      "quote": "The greatest wealth is to live content with little.",
      "author": "Plato",
    },
    {
      "quote":
          "What lies behind us and what lies before us are tiny matters compared to what lies within us.",
      "author": "Ralph Waldo Emerson",
    },
    {
      "quote": "The only journey is the one within.",
      "author": "Rainer Maria Rilke",
    },
    {
      "quote":
          "Almost everything will work again if you unplug it for a few minutes.",
      "author": "Anne Lamott",
    },
    {
      "quote": "The wound is the place where the light enters you.",
      "author": "Rumi",
    },
    {
      "quote": "Do every act of your life as if it were your last.",
      "author": "Marcus Aurelius",
    },
    {"quote": "He who is brave is free.", "author": "Seneca"},
    {
      "quote": "If you're going through hell, keep going.",
      "author": "Winston Churchill",
    },
    {"quote": "The only way out is through.", "author": "Robert Frost"},
    {
      "quote": "What you do today can improve all your tomorrows.",
      "author": "Ralph Marston",
    },
    {
      "quote":
          "You yourself, as much as anybody in the entire universe, deserve your love and affection.",
      "author": "Buddha",
    },
    {"quote": "Turn your wounds into wisdom.", "author": "Oprah Winfrey"},
    {"quote": "You are your best thing.", "author": "Toni Morrison"},
    {
      "quote": "To love oneself is the beginning of a lifelong romance.",
      "author": "Oscar Wilde",
    },
    {
      "quote":
          "It is during our darkest moments that we must focus to see the light.",
      "author": "Aristotle Onassis",
    },
    {
      "quote":
          "Keep your face always toward the sunshine, and shadows will fall behind you.",
      "author": "Walt Whitman",
    },
    {"quote": "Every moment is a fresh beginning.", "author": "T.S. Eliot"},
    {
      "quote": "Let him that would move the world first move himself.",
      "author": "Socrates",
    },
    {
      "quote":
          "We are what we repeatedly do. Excellence, then, is not an act, but a habit.",
      "author": "Aristotle",
    },
    {
      "quote": "Pain is inevitable. Suffering is optional.",
      "author": "Haruki Murakami",
    },
    {
      "quote": "Be yourself; everyone else is already taken.",
      "author": "Oscar Wilde",
    },
    {
      "quote": "There is no path to peace. Peace is the path.",
      "author": "Mahatma Gandhi",
    },
    {
      "quote":
          "The greatest glory in living lies not in never falling, but in rising every time we fall.",
      "author": "Nelson Mandela",
    },
    {"quote": "Joy is not in things; it is in us.", "author": "Richard Wagner"},
    {
      "quote": "Out of difficulties grow miracles.",
      "author": "Jean de La Bruyère",
    },
    {"quote": "What we think, we become.", "author": "Buddha"},
    {
      "quote":
          "He who lives in harmony with himself lives in harmony with the universe.",
      "author": "Marcus Aurelius",
    },
    {
      "quote":
          "Success is not final, failure is not fatal: it is the courage to continue that counts.",
      "author": "Winston Churchill",
    },
    {
      "quote":
          "It is not how much we have, but how much we enjoy, that makes happiness.",
      "author": "Charles Spurgeon",
    },
    {
      "quote": "The soul becomes dyed with the color of its thoughts.",
      "author": "Marcus Aurelius",
    },
    {
      "quote":
          "Man is disturbed not by things, but by the views he takes of them.",
      "author": "Epictetus",
    },
    {
      "quote": "Do not let the behavior of others destroy your inner peace.",
      "author": "Dalai Lama",
    },
    {
      "quote":
          "To live is the rarest thing in the world. Most people exist, that is all.",
      "author": "Oscar Wilde",
    },
    {
      "quote": "The future depends on what you do today.",
      "author": "Mahatma Gandhi",
    },
    {
      "quote": "The thing to do is to enjoy the ride while you're on it.",
      "author": "Johnny Depp",
    },
    {
      "quote": "Nothing can dim the light which shines from within.",
      "author": "Maya Angelou",
    },
    {
      "quote": "The best way to predict the future is to create it.",
      "author": "Peter Drucker",
    },
    {
      "quote": "It always seems impossible until it's done.",
      "author": "Nelson Mandela",
    },
    {
      "quote": "You miss 100% of the shots you don't take.",
      "author": "Wayne Gretzky",
    },
    {
      "quote":
          "The greatest mistake you can make is to be continually fearing you will make one.",
      "author": "Elbert Hubbard",
    },
    {
      "quote": "The privilege of a lifetime is being who you are.",
      "author": "Joseph Campbell",
    },
    {
      "quote": "Life begins at the end of your comfort zone.",
      "author": "Neale Donald Walsch",
    },
    {
      "quote": "We acquire the strength we overcome.",
      "author": "Ralph Waldo Emerson",
    },
    {
      "quote": "If you want to lift yourself up, lift up someone else.",
      "author": "Booker T. Washington",
    },
    {
      "quote":
          "Happiness is not something ready-made. It comes from your own actions.",
      "author": "Dalai Lama",
    },
  ];

  @override
  void initState() {
    super.initState();
    user = _authService.currentUser;
    _selectDailyQuote();
    _loadWeeklyActivity();
  }

  @override
  void dispose() {
    super.dispose();
  }

  // Load weekly activity summary
  Future<void> _loadWeeklyActivity() async {
    try {
      final activity = await _activityService.getWeeklyActivitySummary();
      if (mounted) {
        setState(() {
          _weeklyActivity = activity;
          _isLoadingActivity = false;
        });
      }
    } catch (e) {
      print('Error loading activity: $e');
      if (mounted) {
        setState(() {
          _isLoadingActivity = false;
        });
      }
    }
  }

  // Refresh data
  Future<void> _refreshData() async {
    if (!mounted) return;
    setState(() {
      _isRefreshing = true;
    });

    await _loadWeeklyActivity();
    _selectDailyQuote();

    await Future.delayed(const Duration(milliseconds: 300));

    setState(() {
      _isRefreshing = false;
    });
  }

  // Get formatted date
  String _getFormattedDate() {
    final now = DateTime.now();
    return DateFormat('EEE, d MMM yyyy').format(now);
  }

  // Select a random quote based on current date + user ID (different for each user, changes daily)
  void _selectDailyQuote() {
    final today = DateTime.now();
    final dateString = '${today.year}${today.month}${today.day}';
    final userId = user?.uid ?? 'default';

    // Combine date and user ID to create unique seed for each user each day
    final combinedString = '$dateString$userId';
    var hash = 0;
    for (var i = 0; i < combinedString.length; i++) {
      hash = ((hash << 5) - hash) + combinedString.codeUnitAt(i);
      hash = hash & hash; // Convert to 32-bit integer
    }

    // Use absolute value and modulo to get quote index
    final quoteIndex = hash.abs() % _quotes.length;
    dailyQuote = _quotes[quoteIndex]['quote']!;
    dailyAuthor = _quotes[quoteIndex]['author']!;
  }

  // Get time-based greeting
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good Morning';
    } else if (hour < 17) {
      return 'Good Afternoon';
    } else if (hour < 21) {
      return 'Good Evening';
    } else {
      return 'Good Night';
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
      backgroundColor: AppColors.serenityBlue10,
      body: Stack(
        children: [
          // Bottom SVG overlay
          // Positioned(
          //   left: 0,
          //   right: 0,
          //   bottom: 0,
          //   child: Opacity(
          //     opacity: 0.1,
          //     child: SvgPicture.asset(
          //       'assets/Group.svg',
          //       height: 350,
          //       fit: BoxFit.cover,
          //     ),
          //   ),
          // ),
          // // Subtle doodle background
          // Positioned.fill(
          //   child: Opacity(
          //     opacity: 0.03,
          //     child: CustomPaint(painter: _DoodleBackgroundPainter()),
          //   ),
          // ),
          // Main content
          Column(
            children: [
              _buildCurvedHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(0, 20, 0, 120),
                  children: [
                    _buildInsightCard(),
                    const SizedBox(height: 20),
                    _buildSerebotCard(),
                    const SizedBox(height: 20),
                    _buildWeeklySummary(),
                    const SizedBox(height: 20),
                    _buildHelpCard(),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Curved Header with Gradient Background
  Widget _buildCurvedHeader() {
    return SizedBox(
      height: 300,
      child: Stack(
        children: [
          // Curved gradient background
          CustomPaint(
            size: Size(double.infinity, 300),
            painter: _CurvedHeaderPainter(),
          ),
          // Doodle SVG overlay with curved clipping
          ClipPath(
            clipper: _CurvedClipper(),
            child: Opacity(
              opacity: 0.15,
              child: SvgPicture.asset(
                'assets/doodle_1.svg',
                width: double.infinity,
                height: 300,
                fit: BoxFit.cover,
              ),
            ),
          ),
          // Header content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: Logo and Refresh button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Serenique logo
                      Padding(
                        padding: const EdgeInsets.all(
                          8.0,
                        ), // change as you like
                        child: SvgPicture.asset(
                          'assets/Logo.svg',
                          height: 34,
                          colorFilter: const ColorFilter.mode(
                            Colors.white,
                            BlendMode.srcIn,
                          ),
                        ),
                      ),
                      // Refresh button
                      GestureDetector(
                        onTap: _isRefreshing ? null : _refreshData,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: _isRefreshing
                              ? SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Iconsax.refresh,
                                  color: Colors.white,
                                  size: 22,
                                ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Date display
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Iconsax.calendar_1, color: Colors.white, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          _getFormattedDate(),
                          style: GoogleFonts.urbanist(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Greeting
                  Text(
                    '${_getGreeting()},',
                    style: GoogleFonts.urbanist(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.8,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // User name
                  Text(
                    user?.displayName ?? 'User',
                    style: GoogleFonts.urbanist(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.8,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Top App Bar with Logo and Refresh
  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.optimisticGray10,
        border: Border(
          bottom: BorderSide(color: AppColors.optimisticGray30, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo.svg - flat style
          SvgPicture.asset(
            'assets/Logo.svg',
            height: 32,
            colorFilter: ColorFilter.mode(
              AppColors.serenityBlue70,
              BlendMode.srcIn,
            ),
          ),

          // Refresh button - flat circular
          GestureDetector(
            onTap: _isRefreshing ? null : _refreshData,
            child: AnimatedScale(
              scale: _isRefreshing ? 0.97 : 1.0,
              duration: const Duration(milliseconds: 100),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.serenityBlue60.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: _isRefreshing
                    ? Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.serenityBlue70,
                            ),
                          ),
                        ),
                      )
                    : Icon(
                        Icons.refresh_rounded,
                        color: AppColors.serenityBlue70,
                        size: 22,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Chat with Serebot Card - NEW
  Widget _buildSerebotCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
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
      ),
    );
  }

  // Today's Insight Card - Flat style
  Widget _buildInsightCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        children: [
          // Main Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.optimisticGray10,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.serenityBlue30, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Today\'s Insight',
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.serenityBlue70,
                    letterSpacing: 0.8,
                  ).copyWith(fontFeatures: [const FontFeature.enable('smcp')]),
                ),
                const SizedBox(height: 16),
                Text(
                  '"$dailyQuote"',
                  style: GoogleFonts.urbanist(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: AppColors.serenityBlue90,
                    height: 1.6,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '— $dailyAuthor',
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.serenityBlue60,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),

          // Positioned doodle SVG
          Positioned(
            top: 0,
            right: 24,
            child: SvgPicture.asset(
              'assets/quote.svg',
              width: 60, // adjust as needed
              height: 60, // adjust as needed
            ),
          ),
        ],
      ),
    );
  }

  // Weekly Summary - Flat text section
  Widget _buildWeeklySummary() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This Week',
            style: GoogleFonts.urbanist(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.serenityBlue90,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 16),

          // Show loader while loading
          if (_isLoadingActivity)
            Container(
              height: 80,
              alignment: Alignment.centerLeft,
              child: RotatingLoader(color: AppColors.serenityBlue70, size: 60),
            )
          // Show empty state if no activities
          else if (_weeklyActivity.isEmpty)
            Text(
              'No activities yet this week',
              style: GoogleFonts.urbanist(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.serenityBlue60,
              ),
            )
          // Show activity list
          else
            Column(
              children: _weeklyActivity.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: AppColors.gentleGreen70,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          entry.key,
                          style: GoogleFonts.urbanist(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.serenityBlue80,
                          ),
                        ),
                      ),
                      Text(
                        '${entry.value}',
                        style: GoogleFonts.urbanist(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.serenityBlue70,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  // Immediate Help Card - Flat style
  Widget _buildHelpCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.empathyOrange60.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.empathyOrange60.withOpacity(0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            // Silhouette icon
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.empathyOrange60.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.phone_in_talk_rounded,
                color: AppColors.empathyOrange70,
                size: 24,
              ),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Need Immediate Help?',
                    style: GoogleFonts.urbanist(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.serenityBlue90,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        'AASRA: ',
                        style: GoogleFonts.urbanist(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.serenityBlue80,
                        ),
                      ),
                      SelectableText(
                        '91-9820466726',
                        style: GoogleFonts.urbanist(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.empathyOrange70,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom Painter for Doodle Background
class _DoodleBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.serenityBlue60.withOpacity(0.03)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final random = math.Random(42); // Fixed seed for consistency

    for (int i = 0; i < 20; i++) {
      final path = Path();
      final startX = random.nextDouble() * size.width;
      final startY = random.nextDouble() * size.height;

      path.moveTo(startX, startY);

      for (int j = 0; j < 3; j++) {
        final endX = startX + (random.nextDouble() - 0.5) * 100;
        final endY = startY + (random.nextDouble() - 0.5) * 100;
        final controlX = startX + (random.nextDouble() - 0.5) * 150;
        final controlY = startY + (random.nextDouble() - 0.5) * 150;

        path.quadraticBezierTo(controlX, controlY, endX, endY);
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom Painter for Curved Header with Gradient
class _CurvedHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.serenityBlue60, AppColors.serenityBlue80],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    path.lineTo(0, size.height - 60);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 20,
      size.width,
      size.height - 60,
    );
    path.lineTo(size.width, 0);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom Clipper for Curved Header
class _CurvedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 60);
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 60,
      size.width,
      size.height - 60,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
