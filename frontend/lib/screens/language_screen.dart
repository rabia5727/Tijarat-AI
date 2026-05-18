import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _selectedLanguage = 'en_US';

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
          "Language",
          style: GoogleFonts.urbanist(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE6EFEF)),
              ),
              child: Column(
                children: [
                  _buildRadioTile("English (US)", "en_US"),
                  const Divider(height: 1, color: Color(0xFFE6EFEF)),
                  _buildRadioTile("Urdu (Pakistan)", "ur_PK"),
                  const Divider(height: 1, color: Color(0xFFE6EFEF)),
                  _buildRadioTile("Arabic (UAE)", "ar_AE"),
                ],
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("Language updated successfully", style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, color: Colors.white)),
                      backgroundColor: const Color(0xFF212121),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF212121),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Text(
                  "Save Preference",
                  style: GoogleFonts.urbanist(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFEFFDA3),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRadioTile(String title, String value) {
    return RadioListTile<String>(
      title: Text(title, style: GoogleFonts.urbanist(fontWeight: FontWeight.w600, fontSize: 15)),
      value: value,
      groupValue: _selectedLanguage,
      activeColor: const Color(0xFF212121),
      onChanged: (val) {
        if (val != null) setState(() => _selectedLanguage = val);
      },
    );
  }
}
