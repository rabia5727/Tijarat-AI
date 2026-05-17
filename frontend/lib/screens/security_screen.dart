import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  bool _biometricEnabled = true;
  bool _twoFactorEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F5F9),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF212121)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Security & Password",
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionLabel("CHANGE PASSWORD"),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE6EFEF)),
              ),
              child: Column(
                children: [
                  _buildPasswordField("Current Password"),
                  const SizedBox(height: 12),
                  _buildPasswordField("New Password"),
                  const SizedBox(height: 12),
                  _buildPasswordField("Confirm New Password"),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("Password updated successfully", style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, color: Colors.white)),
                            backgroundColor: const Color(0xFF2a8a2a),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF212121),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: Text(
                        "Update Password",
                        style: GoogleFonts.urbanist(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFEFFDA3),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _buildSectionLabel("SECURITY SETTINGS"),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE6EFEF)),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text("Biometric Login", style: GoogleFonts.urbanist(fontWeight: FontWeight.w600, fontSize: 15)),
                    subtitle: Text("Face ID / Fingerprint", style: GoogleFonts.urbanist(fontSize: 12, color: const Color(0xFF212121).withOpacity(0.6))),
                    value: _biometricEnabled,
                    activeColor: const Color(0xFF212121),
                    onChanged: (val) => setState(() => _biometricEnabled = val),
                  ),
                  const Divider(height: 1, color: Color(0xFFE6EFEF)),
                  SwitchListTile(
                    title: Text("Two-Factor Authentication", style: GoogleFonts.urbanist(fontWeight: FontWeight.w600, fontSize: 15)),
                    subtitle: Text("Adds an extra layer of security", style: GoogleFonts.urbanist(fontSize: 12, color: const Color(0xFF212121).withOpacity(0.6))),
                    value: _twoFactorEnabled,
                    activeColor: const Color(0xFF212121),
                    onChanged: (val) => setState(() => _twoFactorEnabled = val),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: GoogleFonts.urbanist(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF212121).withOpacity(0.6),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildPasswordField(String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.urbanist(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          obscureText: true,
          style: GoogleFonts.urbanist(fontSize: 14, color: const Color(0xFF212121)),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF6F5F9),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
