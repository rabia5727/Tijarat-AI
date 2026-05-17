import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/bottom_nav_bar.dart';
import 'home_dashboard_screen.dart';
import 'profile_screen.dart';
import 'security_screen.dart';
import 'language_screen.dart';
import 'phone_input_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
            onPressed: () {
              Navigator.pop(context); // Close dialog
              // Navigate to login screen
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

  @override
  Widget build(BuildContext context) {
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
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Color(0xFF212121),
                    child: Text("ZA", style: TextStyle(fontSize: 14, color: Colors.white)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Zain Ul Abidin",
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
                          "zain.advisor@tijarat.ai",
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
                    onPressed: () {},
                  ),
                ],
              ),
            ),

            // ACCOUNT SECTION
            _buildSectionLabel("ACCOUNT"),
            _buildListTile(
              icon: Icons.person_outline,
              title: "Profile Details",
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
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

            // PREFERENCES SECTION
            _buildSectionLabel("PREFERENCES"),
            _buildListTile(
              icon: Icons.notifications_outlined,
              title: "Push Notifications",
              subtitle: "Daily market summaries",
              trailing: Switch(
                value: true,
                onChanged: (v) {},
                activeColor: const Color(0xFF212121),
              ),
            ),
            _buildListTile(
              icon: Icons.translate,
              title: "Language",
              trailing: Text(
                "English (US)",
                style: GoogleFonts.urbanist(
                  fontSize: 13,
                  color: const Color(0xFF212121).withOpacity(0.6),
                ),
              ),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LanguageScreen()),
                );
              },
            ),

            // CONNECTIONS SECTION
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
                      "04",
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
              onTap: () {
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(builder: (_) => const ConnectedDataSourcesScreen()),
                // );
              },
            ),

            const SizedBox(height: 24),
            
            // LOG OUT BUTTON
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
            
            // VERSION TEXT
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