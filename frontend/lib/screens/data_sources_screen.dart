import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_dashboard_screen.dart';

class DataSourcesScreen extends StatefulWidget {
  const DataSourcesScreen({super.key});

  @override
  State<DataSourcesScreen> createState() => _DataSourcesScreenState();
}

class _DataSourcesScreenState extends State<DataSourcesScreen> {
  final List<DataSource> _dataSources = [
    DataSource(
      icon: Icons.inventory_2_outlined,
      title: "Warehouse inventory",
      subtitle: "Live stock tracking",
      isReady: true,
    ),
    DataSource(
      icon: Icons.dashboard_outlined,
      title: "Sales dashboard",
      subtitle: "POS & E-commerce",
      isReady: true,
    ),
    DataSource(
      icon: Icons.newspaper_outlined,
      title: "Market news",
      subtitle: "Global trade updates",
      isReady: true,
    ),
    DataSource(
      icon: Icons.email_outlined,
      title: "Supplier emails",
      subtitle: "Communication logs",
      isReady: true,
    ),
    DataSource(
      icon: Icons.currency_exchange,
      title: "PKR/USD rate",
      subtitle: "Real-time forex feed",
      isReady: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF212121)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Data Sources",
          style: GoogleFonts.urbanist(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF212121),
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Your data sources",
              style: GoogleFonts.urbanist(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF212121),
              ),
            ),
            const SizedBox(height: 8),
            // Progress Indicator - Same as Profile Setup
            Row(
              children: [
                Text(
                  "STEP 2 / 2",
                  style: GoogleFonts.urbanist(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF212121).withOpacity(0.5),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: LinearProgressIndicator(
                    value: 1.0,  // Complete (Step 2 of 2)
                    minHeight: 4,
                    backgroundColor: const Color(0xFFE6EFEF),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF212121)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Description text
            Text(
              "We've automatically pre-created your essential trade feeds. "
              "Your AI advisor is now syncing these sources to build your intelligence profile.",
              style: GoogleFonts.urbanist(
                fontSize: 14,
                height: 1.4,
                color: const Color(0xFF212121).withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 32),
            // Data sources list
            ..._dataSources.map((source) => _buildDataSourceCard(source)),
            const SizedBox(height: 32),
            // Continue button
            SizedBox(
              height: 56,
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HomeDashboardScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF212121),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  "All set - go to dashboard →",
                  style: GoogleFonts.urbanist(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFEFFDA3),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildDataSourceCard(DataSource source) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE6EFEF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              source.icon,
              color: const Color(0xFF212121),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          // Title and subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  source.title,
                  style: GoogleFonts.urbanist(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF212121),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  source.subtitle,
                  style: GoogleFonts.urbanist(
                    fontSize: 13,
                    color: const Color(0xFF212121).withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: source.isReady
                  ? const Color(0xFFEFFDA3)
                  : Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              source.isReady ? "Ready" : "Syncing",
              style: GoogleFonts.urbanist(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: source.isReady
                    ? const Color(0xFF212121)
                    : const Color(0xFF212121).withOpacity(0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DataSource {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isReady;

  DataSource({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isReady,
  });
}