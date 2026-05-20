import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/analysis_provider.dart';
import 'outcome_dashboard_screen.dart';

class ExecutionMonitorScreen extends StatefulWidget {
  const ExecutionMonitorScreen({super.key});

  @override
  State<ExecutionMonitorScreen> createState() => _ExecutionMonitorScreenState();
}

class _ExecutionMonitorScreenState extends State<ExecutionMonitorScreen>
    with TickerProviderStateMixin {
  double _progressValue = 0.8;
  String action5Status = "queued";
  bool isComplete = false;

  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  Timer? _timer;

  @override
  void initState() {
    super.initState();

    // Setup progress animation
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    // Initial value is 0.8. We'll animate to 1.0 later.
    _progressAnimation = Tween<double>(begin: _progressValue, end: 1.0)
        .animate(CurvedAnimation(parent: _progressController, curve: Curves.easeInOut))
      ..addListener(() {
        setState(() {
          _progressValue = _progressAnimation.value;
        });
      });

    // Setup pulse animation for live badge
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(_pulseController);

    // 2-second timer for completing the final action
    _timer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          action5Status = "done";
        });
        
        // Start progress animation
        _progressController.forward();
        _checkAllComplete();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<AnalysisProvider>();
      final logs = provider.executionLog;
      if (logs.isNotEmpty) {
        final actions = logs[0]['actions'] as List? ?? [];
        final hasRetry = actions.any((a) =>
          (a['logs'] as List? ?? []).any((l) => l.toString().contains('TIMEOUT')));
        if (hasRetry && mounted) {
          setState(() {});
        }
      }
    });
  }

  void _checkAllComplete() {
    if (action5Status == "done") {
      setState(() {
        isComplete = true;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "All actions complete! ✓",
            style: GoogleFonts.urbanist(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: const Color(0xFF2a8a2a),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      // Navigate to outcome screen after 1.5s
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const OutcomeDashboardScreen()),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Widget _buildLiveBadge() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(right: 20.0),
        child: FadeTransition(
          opacity: _pulseAnimation,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFD7DECA),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2a8a2a),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  "LIVE",
                  style: GoogleFonts.urbanist(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF2a4a1a),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Widget badge;
    switch (status) {
      case "done":
        badge = Container(
          key: const ValueKey("done"),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFD7DECA),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            "Done",
            style: GoogleFonts.urbanist(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2a4a1a),
            ),
          ),
        );
        break;
      case "queued":
        badge = Container(
          key: const ValueKey("queued"),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE6EFEF),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            "Queued",
            style: GoogleFonts.urbanist(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF212121).withOpacity(0.6),
            ),
          ),
        );
        break;
      case "running":
      default:
        badge = Row(
          key: const ValueKey("running"),
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF212121)),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              "Running",
              style: GoogleFonts.urbanist(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF212121).withOpacity(0.6),
              ),
            ),
          ],
        );
        break;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: badge,
    );
  }

  Widget _buildActionRow(String name, String status, {String? subNote}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.urbanist(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF212121),
                  ),
                ),
                if (subNote != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subNote,
                    style: GoogleFonts.urbanist(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFFE67E22),
                    ),
                  ),
                ],
              ],
            ),
          ),
          _buildStatusBadge(status),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
    int percentage = (_progressValue * 100).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "Overall progress",
                style: GoogleFonts.urbanist(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF212121).withOpacity(0.6),
                ),
              ),
              const Spacer(),
              Text(
                "$percentage%",
                style: GoogleFonts.urbanist(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF212121),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _progressValue,
              minHeight: 8,
              backgroundColor: const Color(0xFFE6EFEF),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF212121)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecoveryLogCard() {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        decoration: const BoxDecoration(
          border: Border(
            left: BorderSide(color: Color(0xFFE67E22), width: 3),
          ),
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.refresh, size: 18, color: Color(0xFFE67E22)),
            const SizedBox(width: 10),
            Expanded(
              child: Builder(builder: (context) {
                final provider = context.read<AnalysisProvider>();
                final logs = provider.executionLog;
                String recoveryText = 'Dubai API timed out twice. Auto-retried — succeeded on attempt 3. No manual intervention needed.';
                if (logs.isNotEmpty) {
                  final actions = logs[0]['actions'] as List? ?? [];
                  final orderAction = actions.firstWhere(
                    (a) => a['action'] == 'place_order',
                    orElse: () => null,
                  );
                  if (orderAction != null) {
                    final actionLogs = orderAction['logs'] as List? ?? [];
                    final timeouts = actionLogs.where((l) => l.toString().contains('TIMEOUT')).length;
                    if (timeouts > 0) {
                      recoveryText = 'Supplier API timed out $timeouts time${timeouts > 1 ? 's' : ''}. Auto-retried — succeeded on attempt ${timeouts + 1}. No manual intervention needed.';
                    }
                  }
                }
                return Text(recoveryText, style: GoogleFonts.urbanist(fontSize: 12, height: 1.5, fontWeight: FontWeight.w500, color: const Color(0xFF212121)));
              }),
            ),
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
          "Executing",
          style: GoogleFonts.urbanist(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF212121),
          ),
        ),
        backgroundColor: const Color(0xFFF6F5F9),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF212121)),
        actions: [
          _buildLiveBadge(),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildProgressCard(),
              const SizedBox(height: 24),
              
              // Action Rows
              _buildActionRow("Warehouse alert", "done"),
              const SizedBox(height: 8),
              
              _buildActionRow("Procurement SMS", "done"),
              const SizedBox(height: 8),
              
              _buildActionRow(
                "Dubai order API",
                "done",
                subNote: "Attempt 3/3 · timeout recovered",
              ),
              const SizedBox(height: 8),
              
              _buildActionRow("Buyer notifications", "done"),
              const SizedBox(height: 8),
              
              _buildActionRow("Schedule monitoring", action5Status),
              const SizedBox(height: 24),
              
              // Recovery Log
              _buildRecoveryLogCard(),
            ],
          ),
        ),
      ),
    );
  }
}
