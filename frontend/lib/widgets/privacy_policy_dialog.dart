import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PrivacyPolicyDialog extends StatelessWidget {
  const PrivacyPolicyDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        "Privacy Policy",
        style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 300,
        child: SingleChildScrollView(
          child: Text(
            "TijaratAI Data Processing Agreement\n\n"
            "Last updated: May 2026\n\n"
            "1. Data Collection\n"
            "We collect real-time API integrations from your connected ERP and Customs portals. "
            "This data is solely used to generate actionable advisory insights.\n\n"
            "2. Security & Encryption\n"
            "All connected data sources use bank-level AES-256 encryption. We do not store "
            "your raw transaction ledgers on our servers longer than the active session.\n\n"
            "3. Third-Party Sharing\n"
            "We do not sell or share your supply chain data with third parties. Your "
            "competitive advantage is secure.\n\n"
            "By continuing to use TijaratAI, you agree to this data handling policy.",
            style: GoogleFonts.urbanist(fontSize: 14, height: 1.5, color: const Color(0xFF212121)),
          ),
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Close", style: GoogleFonts.urbanist(color: const Color(0xFF212121))),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Privacy Policy Accepted", style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, color: Colors.white)),
                backgroundColor: const Color(0xFF2a8a2a),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF212121),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 0,
          ),
          child: Text(
            "Accept",
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, color: const Color(0xFFEFFDA3)),
          ),
        ),
      ],
    );
  }
}
