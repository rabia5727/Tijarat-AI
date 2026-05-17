import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../widgets/bottom_nav_bar.dart';
import 'outcome_dashboard_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 12.0),
      child: Text(
        title,
        style: GoogleFonts.urbanist(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF212121).withOpacity(0.6),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildExecutionCard({
    required BuildContext context,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String status,
    required Color statusBg,
    required Color statusText,
    required String subtitle,
    required String time,
    required String duration,
    Widget? dividerAndAction,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const OutcomeDashboardScreen()),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6EFEF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 20, color: iconColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: GoogleFonts.urbanist(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF212121),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: statusBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                status,
                                style: GoogleFonts.urbanist(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: statusText,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: GoogleFonts.urbanist(
                            fontSize: 12,
                            color: const Color(0xFF212121).withOpacity(0.6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.access_time, size: 12, color: const Color(0xFF212121).withOpacity(0.6)),
                            const SizedBox(width: 4),
                            Text(
                              time,
                              style: GoogleFonts.urbanist(
                                fontSize: 11,
                                color: const Color(0xFF212121).withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Icon(Icons.timer, size: 12, color: const Color(0xFF212121).withOpacity(0.6)),
                            const SizedBox(width: 4),
                            Text(
                              duration,
                              style: GoogleFonts.urbanist(
                                fontSize: 11,
                                color: const Color(0xFF212121).withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: const Color(0xFF212121).withOpacity(0.4),
                  ),
                ],
              ),
            ),
            if (dividerAndAction != null) ...[
              const Divider(color: Color(0xFFE6EFEF), height: 1, indent: 0, endIndent: 0),
              Padding(
                padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 12.0, top: 8.0),
                child: dividerAndAction,
              ),
            ]
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F9),
      appBar: AppBar(
        title: Text(
          "History",
          style: GoogleFonts.urbanist(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        backgroundColor: const Color(0xFFF6F5F9),
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list, color: Color(0xFF212121)),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "Filter coming soon",
                    style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  backgroundColor: const Color(0xFF212121),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SECTION 1: TODAY
            _buildSectionTitle("TODAY"),
            _buildExecutionCard(
              context: context,
              icon: Icons.check_circle_outline,
              iconColor: const Color(0xFF2a8a2a),
              title: "Operation Stockout",
              status: "RESOLVED",
              statusBg: const Color(0xFFD7DECA),
              statusText: const Color(0xFF2a4a1a),
              subtitle: "Samsung A15 inventory crisis · 15 buyers affected",
              time: "Today, 10:41 AM",
              duration: "14.2s execution",
              dividerAndAction: Row(
                children: [
                  Expanded(
                    child: Text(
                      "Resolution: Dubai fallback · Rs. 3.8M",
                      style: GoogleFonts.urbanist(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF2a8a2a),
                      ),
                    ),
                  ),
                  Text(
                    "View details",
                    style: GoogleFonts.urbanist(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward, size: 12, color: Color(0xFF212121)),
                ],
              ),
            ),

            // SECTION 2: PREVIOUS EXECUTIONS
            _buildSectionTitle("PREVIOUS EXECUTIONS"),
            
            // PREVIOUS CARD 1
            _buildExecutionCard(
              context: context,
              icon: Icons.warning_amber,
              iconColor: const Color(0xFFE67E22),
              title: "Raw Cotton Price Spike",
              status: "MONITORED",
              statusBg: const Color(0xFFE6EFEF),
              statusText: const Color(0xFF212121).withOpacity(0.6),
              subtitle: "Cotton prices increased 12% · Alternative sourcing",
              time: "Yesterday, 3:15 PM",
              duration: "8.3s execution",
            ),
            
            // PREVIOUS CARD 2
            _buildExecutionCard(
              context: context,
              icon: Icons.currency_exchange,
              iconColor: const Color(0xFF2a8a2a),
              title: "USD/PKR Rate Alert",
              status: "RESOLVED",
              statusBg: const Color(0xFFD7DECA),
              statusText: const Color(0xFF2a4a1a),
              subtitle: "Exchange rate fluctuation · Hedging strategy applied",
              time: "May 12, 2025, 9:30 AM",
              duration: "6.1s execution",
            ),
            
            const SizedBox(height: 30),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
    );
  }
}
