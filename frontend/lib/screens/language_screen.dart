import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageScreen extends StatefulWidget {
  final Function(String)? onLanguageSelected;
  final String? currentLanguage;

  const LanguageScreen({
    super.key,
    this.onLanguageSelected,
    this.currentLanguage,
  });

  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  String _selectedLanguage = 'en_US';
  bool _isLoading = true;

  // Language mapping for display names
  final Map<String, String> _languageMap = {
    'en_US': 'English (US)',
    'ur_PK': 'Urdu (Pakistan)',
    'ar_AE': 'Arabic (UAE)',
  };

  @override
  void initState() {
    super.initState();
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    String savedLanguage = prefs.getString('user_language_code') ?? 'en_US';
    
    // If widget has currentLanguage, use that instead
    if (widget.currentLanguage != null) {
      savedLanguage = _getLanguageCode(widget.currentLanguage!);
    }
    
    setState(() {
      _selectedLanguage = savedLanguage;
      _isLoading = false;
    });
  }

  String _getLanguageCode(String displayName) {
    for (var entry in _languageMap.entries) {
      if (entry.value == displayName) {
        return entry.key;
      }
    }
    return 'en_US';
  }

  String _getDisplayName(String languageCode) {
    return _languageMap[languageCode] ?? 'English (US)';
  }

  Future<void> _saveLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_language_code', _selectedLanguage);
    await prefs.setString('user_language', _getDisplayName(_selectedLanguage));
    
    // Call the callback if provided (for Settings screen)
    if (widget.onLanguageSelected != null) {
      widget.onLanguageSelected!(_getDisplayName(_selectedLanguage));
    }
    
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Language updated to ${_getDisplayName(_selectedLanguage)}",
          style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF212121),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
    
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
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
        body: const Center(
          child: CircularProgressIndicator(color: Color(0xFF212121)),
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
            
            // Selected language preview
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE6EFEF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18, color: Color(0xFF212121)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Selected: ${_getDisplayName(_selectedLanguage)}",
                      style: GoogleFonts.urbanist(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF212121),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
            
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _saveLanguage,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF212121),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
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
      title: Text(
        title,
        style: GoogleFonts.urbanist(
          fontWeight: FontWeight.w600,
          fontSize: 15,
          color: const Color(0xFF212121),
        ),
      ),
      value: value,
      groupValue: _selectedLanguage,
      activeColor: const Color(0xFF212121),
      onChanged: (val) {
        if (val != null) {
          setState(() => _selectedLanguage = val);
        }
      },
    );
  }
}