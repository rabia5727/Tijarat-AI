import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/analysis_provider.dart';

import 'home_dashboard_screen.dart'; // Assumed to exist

class OutcomeDashboardScreen extends StatefulWidget {
  const OutcomeDashboardScreen({super.key});

  @override
  State<OutcomeDashboardScreen> createState() => _OutcomeDashboardScreenState();
}

class _OutcomeDashboardScreenState extends State<OutcomeDashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ringController;
  late Animation<double> _curvedAnimation;
  double _animValue = 0.0;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _curvedAnimation = CurvedAnimation(
      parent: _ringController,
      curve: Curves.easeOut,
    );

    _curvedAnimation.addListener(() {
      setState(() {
        _animValue = _curvedAnimation.value;
      });
    });

    _ringController.forward();
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  Widget _buildMetricCell({
    required IconData icon,
    required String label,
    required String value,
    required String pillText,
    required Color pillBg,
    required Color pillColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF212121).withOpacity(0.6)),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.urbanist(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF212121).withOpacity(0.6),
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.urbanist(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF212121),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              pillText,
              style: GoogleFonts.urbanist(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: pillColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnalysisProvider>();
    final latency = provider.latency;
    final beforeBudget = (provider.beforeState['budget_pkr'] ?? 8000000) as num;
    final afterBudget = (provider.afterState['budget_pkr'] ?? 4200000) as num;
    final budgetUsed = beforeBudget - afterBudget;
    final riskTable = provider.riskTable;
    final buyersNotified = provider.executionLog.isNotEmpty
        ? (provider.executionLog[0]['actions'] as List? ?? [])
            .where((a) => a['action'] == 'notify_buyers')
            .length * 15
        : 15;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F9),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HomeDashboardScreen()),
              (route) => false,
            );
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Done",
              style: GoogleFonts.urbanist(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF212121),
              ),
            ),
            Text(
              'All actions complete · ${latency.toStringAsFixed(1)}s',
              style: GoogleFonts.urbanist(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF212121).withOpacity(0.6),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF212121)),
            onPressed: () {},
          ),
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF212121)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. SUCCESS HERO CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFD7DECA),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: Colors.white38,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle_outline,
                      size: 22,
                      color: Color(0xFF2a4a1a),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Import Cycle Secured",
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF212121),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Your order confirmation #TJ-9921 is processed. Logistics partners have been dispatched for the Karachi port transit.",
                          style: GoogleFonts.urbanist(
                            fontSize: 12,
                            height: 1.5,
                            color: const Color(0xFF212121),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 2. CONFIDENCE CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "ADVISOR CONFIDENCE",
                        style: GoogleFonts.urbanist(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF212121).withOpacity(0.6),
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${(provider.riskTable.isNotEmpty ? 88 : 72)}%',
                        style: GoogleFonts.urbanist(
                          fontSize: 36,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF212121),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: CustomPaint(
                      painter: ConfidencePainter(progress: _animValue),
                      child: const Center(
                        child: Icon(Icons.auto_awesome, size: 18, color: Color(0xFF212121)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 4. METRICS GRID
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.3,
              children: [
                _buildMetricCell(
                  icon: Icons.trending_down,
                  label: "REVENUE AT RISK",
                  value: "Reduced",
                  pillText: "SAFE",
                  pillBg: const Color(0xFFD7DECA),
                  pillColor: const Color(0xFF2a4a1a),
                ),
                _buildMetricCell(
                  icon: Icons.schedule,
                  label: "RESUPPLY ETA",
                  value: "-4.2 Days",
                  pillText: "Improved",
                  pillBg: const Color(0xFFE6EFEF),
                  pillColor: const Color(0xFF212121).withOpacity(0.6),
                ),
                _buildMetricCell(
                  icon: Icons.people_outline,
                  label: "NOTIFIED",
                  value: '$buyersNotified Buyers',
                  pillText: "SMS & Email",
                  pillBg: const Color(0xFFE6EFEF),
                  pillColor: const Color(0xFF212121).withOpacity(0.6),
                ),
                _buildMetricCell(
                  icon: Icons.account_balance_wallet_outlined,
                  label: "BUDGET USED",
                  value: 'Rs. ${(budgetUsed / 1000000).toStringAsFixed(1)}M',
                  pillText: "Tax inclusive",
                  pillBg: const Color(0xFFE6EFEF),
                  pillColor: const Color(0xFF212121).withOpacity(0.6),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 5. ACTIVE MONITORING CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE6EFEF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const PulsingDot(),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Active Monitoring",
                          style: GoogleFonts.urbanist(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF212121),
                          ),
                        ),
                      ),
                      Icon(
                        Icons.visibility_outlined,
                        size: 18,
                        color: const Color(0xFF212121).withOpacity(0.6),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "TijaratAI is now tracking the shipment 'ORION-B-24' in real-time. You will be alerted for any custom clearance delays at Port Qasim.",
                    style: GoogleFonts.urbanist(
                      fontSize: 13,
                      height: 1.5,
                      color: const Color(0xFF212121),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 16,
                          backgroundColor: Color(0xFF212121),
                          child: Icon(Icons.smart_toy_outlined, size: 14, color: Color(0xFFEFFDA3)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "AI Advisor: \"I'll wake you if anything changes.\"",
                            style: GoogleFonts.urbanist(
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                              fontStyle: FontStyle.italic,
                              color: const Color(0xFF212121).withOpacity(0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 3. CONFIDENCE PAINTER
class ConfidencePainter extends CustomPainter {
  final double progress;

  ConfidencePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);

    final bgPaint = Paint()
      ..color = const Color(0xFFE6EFEF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    final fgPaint = Paint()
      ..color = const Color(0xFF212121)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    // Background arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      0,
      2 * pi,
      false,
      bgPaint,
    );

    // Foreground arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress * 0.88,
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ConfidencePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

// PULSING DOT WIDGET
class PulsingDot extends StatefulWidget {
  const PulsingDot({super.key});

  @override
  State<PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(_pulseController);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        width: 10,
        height: 10,
        decoration: const BoxDecoration(
          color: Color(0xFF2a8a2a),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
