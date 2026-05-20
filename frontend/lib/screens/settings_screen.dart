import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/bottom_nav_bar.dart';
import '../services/api_service.dart';
import 'home_dashboard_screen.dart';
import 'profile_screen.dart';
import 'security_screen.dart';
import 'language_screen.dart';
import 'phone_input_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Map<String, dynamic> _userProfile = {};
  bool _isLoading = true;
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'English (US)';

  @override
  void initState() {
    super.initState();
    _loadAllSettings();
  }

  // 🔥 FIXED: Set _isLoading = false after loading completes
  Future<void> _loadAllSettings() async {
    await Future.wait([
      _loadUserProfile(),
      _loadNotificationSetting(),
      _loadLanguage(),
    ]);
    
    // ✅ CRITICAL: Set loading to false
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('user_phone');
    
    if (phone != null) {
      try {
        final response = await ApiService.getUserProfile(phone);
        if (response['success'] == true && response['data'] != null) {
          final profile = response['data'];
          _userProfile = {
            'name': profile['name'] ?? 'Ahmed Khan',
            'phone': profile['phone'] ?? phone,
            'email': profile['email'] ?? 'ahmed.khan@tijarat.ai',
            'city': profile['city'] ?? 'Lahore',
            'budget': profile['budget'] ?? '8,000,000',
            'categories': profile['categories'] ?? ['Electronics', 'Raw Materials'],
            'origins': profile['origins'] ?? ['China', 'UAE'],
          };
          return;
        }
      } catch (e) {
        print('Backend fetch failed: $e');
      }
    }
    
    // Fallback to SharedPreferences
    _userProfile = {
      'name': prefs.getString('user_name') ?? 'Ahmed Khan',
      'phone': prefs.getString('user_phone') ?? '+923001234567',
      'email': prefs.getString('user_email') ?? 'ahmed.khan@tijarat.ai',
      'city': prefs.getString('user_city') ?? 'Lahore',
      'budget': prefs.getString('user_budget') ?? '8,000,000',
      'categories': prefs.getStringList('user_categories') ?? ['Electronics', 'Raw Materials'],
      'origins': prefs.getStringList('user_origins') ?? ['China', 'UAE'],
    };
  }

  Future<void> _loadNotificationSetting() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
      });
    }
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _selectedLanguage = prefs.getString('user_language') ?? 'English (US)';
      });
    }
  }

  String _getInitials(String name) {
    List<String> nameParts = name.trim().split(' ');
    if (nameParts.length >= 2) {
      return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
    } else if (nameParts.isNotEmpty) {
      return nameParts[0][0].toUpperCase();
    }
    return 'U';
  }

  void _saveNotificationSetting(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications_enabled', value);
    if (mounted) {
      setState(() {
        _notificationsEnabled = value;
      });
    }
  }

  void _saveLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_language', language);
    if (mounted) {
      setState(() {
        _selectedLanguage = language;
      });
    }
  }

  void _onLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Log Out", style: GoogleFonts.urbanist(fontWeight: FontWeight.bold)),
        content: Text("Are you sure you want to log out?", style: GoogleFonts.urbanist()),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: GoogleFonts.urbanist(color: const Color(0xFF212121))),
          ),
          TextButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if (!context.mounted) return;
              Navigator.pop(context);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const PhoneInputScreen()),
                (route) => false,
              );
            },
            child: Text("Log Out", style: GoogleFonts.urbanist(color: const Color(0xFFFF4444), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, top: 24, bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.urbanist(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF212121).withOpacity(0.6),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(icon, color: const Color(0xFF212121)),
        title: Text(
          title,
          style: GoogleFonts.urbanist(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: GoogleFonts.urbanist(
                  fontSize: 12,
                  color: const Color(0xFF212121).withOpacity(0.6),
                ),
              )
            : null,
        trailing: trailing ?? const Icon(Icons.chevron_right, color: Color(0xFF212121)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Show loading indicator while data is being fetched
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFFF6F5F9),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF212121),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F5F9),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF212121)),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HomeDashboardScreen()),
              (route) => false,
            );
          },
        ),
        title: Text(
          "Settings",
          style: GoogleFonts.urbanist(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // PROFILE CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE6EFEF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: const Color(0xFF212121),
                    child: Text(
                      _getInitials(_userProfile['name']),
                      style: const TextStyle(fontSize: 14, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _userProfile['name'].toUpperCase(),
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF212121),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.circle, size: 8, color: Color(0xFFD7DECA)),
                            const SizedBox(width: 4),
                            Text(
                              "Premium Advisor",
                              style: GoogleFonts.urbanist(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF2a4a1a),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _userProfile['email'],
                          style: GoogleFonts.urbanist(
                            fontSize: 12,
                            color: const Color(0xFF212121).withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: const Color(0xFF212121).withOpacity(0.6)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ProfileScreen()),
                      ).then((_) => _loadAllSettings());
                    },
                  ),
                ],
              ),
            ),

            _buildSectionLabel("ACCOUNT"),
            _buildListTile(
              icon: Icons.person_outline,
              title: "Profile Details",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                ).then((_) => _loadAllSettings());
              },
            ),
            _buildListTile(
              icon: Icons.lock_outline,
              title: "Security & Password",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SecurityScreen()),
                );
              },
            ),

            _buildSectionLabel("PREFERENCES"),
            _buildListTile(
              icon: Icons.notifications_outlined,
              title: "Push Notifications",
              subtitle: "Daily market summaries",
              trailing: Switch(
                value: _notificationsEnabled,
                onChanged: (value) => _saveNotificationSetting(value),
                activeColor: const Color(0xFF212121),
              ),
            ),
            _buildListTile(
              icon: Icons.translate,
              title: "Language",
              trailing: Text(
                _selectedLanguage,
                style: GoogleFonts.urbanist(
                  fontSize: 13,
                  color: const Color(0xFF212121).withOpacity(0.6),
                ),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LanguageScreen(
                      onLanguageSelected: _saveLanguage,
                      currentLanguage: _selectedLanguage,
                    ),
                  ),
                );
              },
            ),

            _buildSectionLabel("CONNECTIONS"),
            _buildListTile(
              icon: Icons.storage_outlined,
              title: "Data Sources",
              subtitle: "Managing custom API feeds",
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFFDA3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "${(_userProfile['categories'] as List).length + (_userProfile['origins'] as List).length}",
                      style: GoogleFonts.urbanist(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF212121),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: Color(0xFF212121)),
                ],
              ),
              onTap: () {},
            ),

            const SizedBox(height: 24),
            
            OutlinedButton(
              onPressed: () => _onLogout(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFF4444),
                side: const BorderSide(color: Color(0xFFFF4444)),
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                "Log Out",
                style: GoogleFonts.urbanist(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const SizedBox(height: 12),
            
            Center(
              child: Text(
                "TIJARATAI VERSION 2.4.0 (BUILD 102)",
                style: GoogleFonts.urbanist(
                  fontSize: 10,
                  color: const Color(0xFF212121).withOpacity(0.6),
                  letterSpacing: 0.8,
                ),
              ),
            ),
            
            const SizedBox(height: 20),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 2),
    );
  }
}