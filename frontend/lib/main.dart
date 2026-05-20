import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'providers/analysis_provider.dart';
import 'screens/phone_input_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => AnalysisProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TijaratAI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF212121),
        scaffoldBackgroundColor: const Color(0xFFF6F5F9),
        fontFamily: GoogleFonts.urbanist().fontFamily,
        useMaterial3: true,
      ),
      home: const PhoneInputScreen(),
    );
  }
}