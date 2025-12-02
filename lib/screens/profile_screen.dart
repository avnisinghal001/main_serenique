import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:iconsax/iconsax.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../utils/app_colors.dart';
import '../services/auth_service.dart';
import 'sign_in_screen.dart';

/// Profile Screen - Complete Settings & Controls
///
/// Sections:
/// 1. User Profile (editable)
/// 2. Account Settings
/// 3. AI Persona Controls
/// 4. Wellness & App Preferences
/// 5. Safety & Crisis Support
/// 6. Privacy & Data Management
/// 7. About
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? user;
  Map<String, dynamic>? userData;
  Map<String, dynamic>? personaData;
  bool isLoading = true;

  // Profile editing
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _professionController = TextEditingController();
  String? selectedGender;

  // Preferences
  bool isDarkMode = false;
  bool notificationsEnabled = true;
  bool breathingSoundEnabled = true;
  bool crisisSupportEnabled = true;
  String aiSupportStyle = 'balanced';
  String selectedCountry = 'India';
  int profileImageIndex = 1; // Default PR1.svg

  @override
  void initState() {
    super.initState();
    user = _authService.currentUser;
    _loadUserData();
    _loadPreferences();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _ageController.dispose();
    _professionController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    if (user == null) return;

    try {
      // Load user profile data
      final userDoc = await _firestore.collection('users').doc(user!.uid).get();
      if (userDoc.exists) {
        userData = userDoc.data();

        // Populate form controllers
        final fullName = userData?['fullName'] ?? '';
        final nameParts = fullName.split(' ');
        _firstNameController.text = nameParts.isNotEmpty ? nameParts.first : '';
        _lastNameController.text = nameParts.length > 1
            ? nameParts.sublist(1).join(' ')
            : '';
        _ageController.text = (userData?['age'] ?? '').toString();
        _professionController.text = userData?['profession'] ?? '';
        selectedGender = userData?['gender'];
        profileImageIndex = userData?['profileImageIndex'] ?? 1;
      }

      // Load persona data
      final personaDoc = await _firestore
          .collection('user_persona')
          .doc(user!.uid)
          .get();
      if (personaDoc.exists) {
        personaData = personaDoc.data();
      }

      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print('Error loading user data: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isDarkMode = prefs.getBool('darkMode') ?? false;
      notificationsEnabled = prefs.getBool('notifications') ?? true;
      breathingSoundEnabled = prefs.getBool('breathingSound') ?? true;
      crisisSupportEnabled = prefs.getBool('crisisSupport') ?? true;
      aiSupportStyle = prefs.getString('aiSupportStyle') ?? 'balanced';
      selectedCountry = prefs.getString('country') ?? 'India';
    });
  }

  Future<void> _savePreference(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

  Future<void> _updateProfile() async {
    if (user == null) return;

    try {
      final fullName =
          '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}'
              .trim();
      final age = int.tryParse(_ageController.text.trim()) ?? 0;

      if (fullName.isEmpty || age == 0 || selectedGender == null) {
        _showSnackBar('Please fill all required fields', isError: true);
        return;
      }

      await _firestore.collection('users').doc(user!.uid).update({
        'fullName': fullName,
        'age': age,
        'gender': selectedGender,
        'profession': _professionController.text.trim(),
        'profileImageIndex': profileImageIndex,
      });

      await _loadUserData();
      _showSnackBar('Profile updated successfully');
    } catch (e) {
      _showSnackBar('Error updating profile: $e', isError: true);
    }
  }

  Future<void> _changePassword() async {
    try {
      await _authService.resetPassword(user!.email!);
      _showSnackBar('Password reset email sent to ${user!.email}');
    } catch (e) {
      _showSnackBar('Error sending reset email: $e', isError: true);
    }
  }

  Future<void> _logout() async {
    final confirmed = await _showConfirmDialog(
      'Logout',
      'Are you sure you want to logout?',
    );

    if (confirmed == true) {
      try {
        await _authService.signOut();
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const SignInScreen()),
            (route) => false,
          );
        }
      } catch (e) {
        _showSnackBar('Error logging out: $e', isError: true);
      }
    }
  }

  Future<void> _clearChatHistory() async {
    final confirmed = await _showConfirmDialog(
      'Clear Chat History',
      'This will permanently delete all your chat messages. This action cannot be undone.',
      confirmText: 'Clear',
      isDangerous: true,
    );

    if (confirmed == true && user != null) {
      try {
        // Delete all chat messages for this user
        final chatDocs = await _firestore
            .collection('chat_sessions')
            .where('user_id', isEqualTo: user!.uid)
            .get();

        for (var doc in chatDocs.docs) {
          await doc.reference.delete();
        }

        _showSnackBar('Chat history cleared');
      } catch (e) {
        _showSnackBar('Error clearing chat history: $e', isError: true);
      }
    }
  }

  Future<void> _clearActivityHistory() async {
    final confirmed = await _showConfirmDialog(
      'Clear Activity History',
      'This will delete all your practice logs and statistics. This action cannot be undone.',
      confirmText: 'Clear',
      isDangerous: true,
    );

    if (confirmed == true && user != null) {
      try {
        // Clear practice logs subcollection
        final practiceLogs = await _firestore
            .collection('users')
            .doc(user!.uid)
            .collection('practice_logs')
            .get();

        for (var doc in practiceLogs.docs) {
          await doc.reference.delete();
        }

        // Reset practice stats
        await _firestore.collection('users').doc(user!.uid).update({
          'practice_stats': {
            'box_breathing_count': 0,
            'diaphragmatic_count': 0,
            'total_duration_seconds': 0,
          },
          'last_practice_technique': null,
        });

        await _loadUserData();
        _showSnackBar('Activity history cleared');
      } catch (e) {
        _showSnackBar('Error clearing activity history: $e', isError: true);
      }
    }
  }

  Future<void> _deleteAccount() async {
    final firstConfirm = await _showConfirmDialog(
      'Delete Account',
      'This will permanently delete your account and all associated data. This action cannot be undone.',
      confirmText: 'Continue',
      isDangerous: true,
    );

    if (firstConfirm != true) return;

    final finalConfirm = await _showPasswordConfirmDialog();

    if (finalConfirm == true && user != null) {
      try {
        // Delete user data from Firestore
        await _firestore.collection('users').doc(user!.uid).delete();
        await _firestore.collection('user_persona').doc(user!.uid).delete();

        // Delete practice logs
        final practiceLogs = await _firestore
            .collection('users')
            .doc(user!.uid)
            .collection('practice_logs')
            .get();
        for (var doc in practiceLogs.docs) {
          await doc.reference.delete();
        }

        // Delete chat sessions
        final chatDocs = await _firestore
            .collection('chat_sessions')
            .where('user_id', isEqualTo: user!.uid)
            .get();
        for (var doc in chatDocs.docs) {
          await doc.reference.delete();
        }

        // Delete Firebase Auth account
        await user!.delete();

        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const SignInScreen()),
            (route) => false,
          );
        }
      } catch (e) {
        _showSnackBar('Error deleting account: $e', isError: true);
      }
    }
  }

  Future<bool?> _showConfirmDialog(
    String title,
    String message, {
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    bool isDangerous = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.serenityBlue90,
          ),
        ),
        content: Text(
          message,
          style: GoogleFonts.urbanist(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.serenityBlue70,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              cancelText,
              style: GoogleFonts.urbanist(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.serenityBlue70,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              backgroundColor: isDangerous
                  ? AppColors.mindfulMaroon60.withOpacity(0.1)
                  : AppColors.serenityBlue60.withOpacity(0.1),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              confirmText,
              style: GoogleFonts.urbanist(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: isDangerous
                    ? AppColors.mindfulMaroon60
                    : AppColors.serenityBlue60,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showPasswordConfirmDialog() {
    final passwordController = TextEditingController();
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Confirm Deletion',
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.serenityBlue90,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Enter your password to confirm account deletion:',
              style: GoogleFonts.urbanist(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.serenityBlue70,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                hintText: 'Password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.urbanist(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.serenityBlue70,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              if (passwordController.text.isNotEmpty) {
                Navigator.pop(context, true);
              }
            },
            style: TextButton.styleFrom(
              backgroundColor: AppColors.mindfulMaroon60.withOpacity(0.1),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Delete Account',
              style: GoogleFonts.urbanist(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.mindfulMaroon60,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? AppColors.mindfulMaroon60
            : AppColors.gentleGreen60,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showPersonaSummary() {
    if (personaData == null) {
      _showSnackBar('Persona data not found', isError: true);
      return;
    }

    final profile =
        personaData!['personality_profile'] as Map<String, dynamic>?;
    if (profile == null) {
      _showSnackBar('Persona profile not available', isError: true);
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.optimisticGray40,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Icon(
                    Iconsax.profile_2user,
                    color: AppColors.serenityBlue60,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Your AI Persona',
                    style: GoogleFonts.urbanist(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.serenityBlue90,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPersonaItem(
                      'Primary Stressor',
                      profile['primary_stressor'] ?? 'N/A',
                    ),
                    _buildPersonaItem(
                      'Stress Level',
                      profile['stress_level'] ?? 'N/A',
                    ),
                    _buildPersonaItem(
                      'Communication Style',
                      profile['communication_style'] ?? 'N/A',
                    ),
                    _buildPersonaItem(
                      'Chatbot Tone',
                      profile['chatbot_tone'] ?? 'N/A',
                    ),
                    _buildPersonaItem(
                      'Social Profile',
                      profile['social_profile'] ?? 'N/A',
                    ),
                    _buildPersonaItem(
                      'Coping Mechanism',
                      profile['coping_mechanism'] ?? 'N/A',
                    ),

                    const SizedBox(height: 16),
                    Text(
                      'Top Strengths',
                      style: GoogleFonts.urbanist(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.serenityBlue90,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...((profile['strengths'] as List?) ?? [])
                        .take(3)
                        .map(
                          (s) => _buildListItem(
                            s.toString(),
                            AppColors.gentleGreen60,
                          ),
                        ),

                    const SizedBox(height: 16),
                    Text(
                      'Areas of Focus',
                      style: GoogleFonts.urbanist(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.serenityBlue90,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...((profile['vulnerabilities'] as List?) ?? [])
                        .take(3)
                        .map(
                          (v) => _buildListItem(
                            v.toString(),
                            AppColors.mindfulPeach60,
                          ),
                        ),

                    const SizedBox(height: 8),
                    if (personaData!['updated_at'] != null)
                      Text(
                        'Last updated: ${DateFormat('MMM d, yyyy').format((personaData!['updated_at'] as Timestamp).toDate())}',
                        style: GoogleFonts.urbanist(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.serenityBlue60,
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonaItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.urbanist(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.serenityBlue60,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value.toString().toUpperCase(),
            style: GoogleFonts.urbanist(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.serenityBlue90,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListItem(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 6, right: 12),
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.urbanist(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.serenityBlue70,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileImageSelector() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Choose Profile Image',
          style: GoogleFonts.urbanist(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.serenityBlue90,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: 4,
            itemBuilder: (context, index) {
              final imageIndex = index + 1;
              final isSelected = profileImageIndex == imageIndex;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    profileImageIndex = imageIndex;
                  });
                  Navigator.pop(context);
                  _updateProfile();
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.serenityBlue60.withOpacity(0.1)
                        : AppColors.serenityBlue10,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.serenityBlue60
                          : AppColors.optimisticGray30,
                      width: isSelected ? 3 : 1,
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: SvgPicture.asset(
                          'assets/PR$imageIndex.svg',
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (isSelected)
                        Icon(
                          Icons.check_circle,
                          color: AppColors.serenityBlue60,
                          size: 24,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.urbanist(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.serenityBlue70,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: AppColors.serenityBlue10,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.serenityBlue60),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.serenityBlue10,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Row(
                  children: [
                    Icon(
                      Iconsax.user,
                      color: AppColors.serenityBlue70,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Profile & Settings',
                      style: GoogleFonts.urbanist(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AppColors.serenityBlue90,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Content
            SliverPadding(
              padding: const EdgeInsets.all(24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Profile Picture
                  Center(
                    child: Stack(
                      children: [
                        GestureDetector(
                          onTap: _showProfileImageSelector,
                          child: Container(
                            width: 80,
                            height: 80,
                            // decoration: BoxDecoration(
                            //   color: AppColors.serenityBlue60.withOpacity(0.15),
                            //   shape: BoxShape.circle,
                            // ),
                            // padding: const EdgeInsets.all(16),
                            child: SvgPicture.asset(
                              'assets/PR$profileImageIndex.svg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _showProfileImageSelector,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppColors.serenityBlue60,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Icon(
                                Iconsax.edit,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Section 1: User Profile
                  _buildSectionHeader('User Profile', Iconsax.user_edit),
                  _buildCard([
                    _buildTextField('First Name', _firstNameController),
                    _buildTextField('Last Name', _lastNameController),
                    _buildTextField(
                      'Age',
                      _ageController,
                      keyboardType: TextInputType.number,
                    ),
                    _buildDropdown(
                      'Gender',
                      selectedGender,
                      ['Male', 'Female', 'Other', 'Prefer not to say'],
                      (value) => setState(() => selectedGender = value),
                    ),
                    _buildTextField('Profession', _professionController),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _updateProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.serenityBlue60,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Save Changes',
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ]),

                  const SizedBox(height: 24),

                  // Section 2: Account Settings
                  _buildSectionHeader('Account Settings', Iconsax.lock),
                  _buildCard([
                    _buildInfoRow(
                      'Email',
                      user?.email ?? 'Not available',
                      Iconsax.sms,
                    ),
                    const Divider(height: 32),
                    _buildActionTile(
                      'Change Password',
                      'Send password reset email',
                      Iconsax.key,
                      _changePassword,
                    ),
                    const Divider(height: 32),
                    _buildActionTile(
                      'Logout',
                      'Sign out from this device',
                      Iconsax.logout,
                      _logout,
                      color: AppColors.mindfulMaroon60,
                    ),
                  ]),

                  const SizedBox(height: 24),

                  // Section 3: AI Persona Controls
                  _buildSectionHeader('AI Persona', Iconsax.profile_2user),
                  _buildCard([
                    _buildActionTile(
                      'View My Persona Summary',
                      'See your personalized AI profile',
                      Iconsax.eye,
                      _showPersonaSummary,
                    ),
                    const Divider(height: 32),
                    _buildActionTile(
                      'Regenerate Persona',
                      'Retake the personality quiz',
                      Iconsax.refresh,
                      () {
                        Navigator.pushNamed(context, '/quiz');
                      },
                    ),
                  ]),

                  const SizedBox(height: 24),

                  // Section 4: Wellness & App Preferences
                  _buildSectionHeader('Preferences', Iconsax.setting_2),
                  _buildCard([
                    _buildPreferenceSection(
                      'AI Support Style',
                      'How Serebot communicates with you',
                    ),
                    ...['calm', 'balanced', 'direct'].map(
                      (style) => RadioListTile<String>(
                        title: Text(
                          style == 'calm'
                              ? 'Calm & Supportive'
                              : style == 'balanced'
                              ? 'Balanced'
                              : 'Direct & Structured',
                          style: GoogleFonts.urbanist(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.serenityBlue90,
                          ),
                        ),
                        value: style,
                        groupValue: aiSupportStyle,
                        activeColor: AppColors.serenityBlue60,
                        contentPadding: EdgeInsets.zero,
                        onChanged: (value) {
                          setState(() => aiSupportStyle = value!);
                          _savePreference('aiSupportStyle', value);
                        },
                      ),
                    ),
                    //   const Divider(height: 24),

                    //   _buildSwitchTile(
                    //     'Notifications',
                    //     notificationsEnabled,
                    //     Iconsax.notification,
                    //     (value) {
                    //       setState(() => notificationsEnabled = value);
                    //       _savePreference('notifications', value);
                    //     },
                    //   ),
                    //   _buildSwitchTile(
                    //     'Breathing Exercise Sound',
                    //     breathingSoundEnabled,
                    //     Iconsax.volume_high,
                    //     (value) {
                    //       setState(() => breathingSoundEnabled = value);
                    //       _savePreference('breathingSound', value);
                    //     },
                    //   ),
                  ]),

                  const SizedBox(height: 24),

                  // Section 5: Safety & Crisis Support
                  _buildSectionHeader(
                    'Safety & Crisis Support',
                    Iconsax.shield_tick,
                  ),
                  _buildCard([
                    _buildSwitchTile(
                      'Crisis Support Suggestions',
                      crisisSupportEnabled,
                      Iconsax.heart,
                      (value) {
                        setState(() => crisisSupportEnabled = value);
                        _savePreference('crisisSupport', value);
                      },
                    ),
                    const Divider(height: 32),
                    _buildDropdown(
                      'Country',
                      selectedCountry,
                      ['India', 'USA', 'UK', 'Canada', 'Australia'],
                      (value) {
                        setState(() => selectedCountry = value!);
                        _savePreference('country', value);
                      },
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(
                      'Emergency Hotline',
                      selectedCountry == 'India' ? '91-9152987821' : '911',
                      Iconsax.call,
                    ),
                  ]),

                  const SizedBox(height: 24),

                  // Section 6: Privacy & Data Management
                  _buildSectionHeader('Privacy & Data', Iconsax.security),
                  _buildCard([
                    _buildActionTile(
                      'Clear Chat History',
                      'Delete all chat messages',
                      Iconsax.message_remove,
                      _clearChatHistory,
                      color: AppColors.mindfulPeach60,
                    ),
                    const Divider(height: 32),
                    _buildActionTile(
                      'Clear Activity History',
                      'Delete practice logs and stats',
                      Iconsax.trash,
                      _clearActivityHistory,
                      color: AppColors.mindfulPeach60,
                    ),
                    const Divider(height: 32),
                    _buildActionTile(
                      'Delete Account',
                      'Permanently remove your account',
                      Iconsax.danger,
                      _deleteAccount,
                      color: AppColors.mindfulMaroon60,
                    ),
                  ]),

                  const SizedBox(height: 24),

                  // Section 7: About
                  _buildSectionHeader('About', Iconsax.info_circle),
                  _buildCard([
                    _buildInfoRow('App Version', '1.4.0', Iconsax.mobile),
                    const Divider(height: 32),
                    _buildInfoRow('Build Number', '3', Iconsax.code),
                  ]),

                  const SizedBox(height: 32),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.serenityBlue70),
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.urbanist(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.serenityBlue90,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.optimisticGray30, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.urbanist(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.serenityBlue70,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: GoogleFonts.urbanist(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.serenityBlue90,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.serenityBlue10,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.optimisticGray30),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.optimisticGray30),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppColors.serenityBlue60,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String? value,
    List<String> items,
    void Function(String?) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.urbanist(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.serenityBlue70,
            ),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: value,
            items: items
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(
                      item,
                      style: GoogleFonts.urbanist(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.serenityBlue90,
                      ),
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
            decoration: InputDecoration(
              filled: true,
              fillColor: AppColors.serenityBlue10,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.optimisticGray30),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.optimisticGray30),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppColors.serenityBlue60,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.serenityBlue60),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.urbanist(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.serenityBlue60,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.urbanist(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.serenityBlue90,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap, {
    Color? color,
  }) {
    final tileColor = color ?? AppColors.serenityBlue60;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 22, color: tileColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.urbanist(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.serenityBlue90,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.urbanist(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.serenityBlue60,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Iconsax.arrow_right_3, size: 18, color: tileColor),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    bool value,
    IconData icon,
    void Function(bool) onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.serenityBlue60),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.urbanist(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.serenityBlue90,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.serenityBlue60,
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenceSection(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.urbanist(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.serenityBlue90,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: GoogleFonts.urbanist(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.serenityBlue60,
            ),
          ),
        ],
      ),
    );
  }
}
