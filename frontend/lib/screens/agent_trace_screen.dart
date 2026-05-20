import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/analysis_provider.dart';

import 'conflict_resolution_screen.dart';


enum AgentState { waiting, active, complete }

class AgentStep {
  final String title;
  String subtitle;
  AgentState state;
  Color? subtitleColor;
  
  AgentStep({
    required this.title,
    this.subtitle = '',
    this.state = AgentState.waiting,
    this.subtitleColor,
  });
}

class AgentTraceScreen extends StatefulWidget {
  const AgentTraceScreen({super.key});

  @override
  State<AgentTraceScreen> createState() => _AgentTraceScreenState();
}

class _AgentTraceScreenState extends State<AgentTraceScreen> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  int _confidence = 0;
  bool _isComplete = false;
  
  final List<AgentStep> _steps = [
    AgentStep(title: 'Content Reader', subtitle: 'Waiting...'),
    AgentStep(title: 'Contradiction Resolver', subtitle: 'Waiting...'),
    AgentStep(title: 'Impact Analyzer', subtitle: 'Waiting...'),
    AgentStep(title: 'Decision Maker', subtitle: 'Waiting...'),
    AgentStep(title: 'Outcome Reporter', subtitle: 'Waiting...'),
  ];
  
  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this, 
      duration: const Duration(milliseconds: 1000)
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 0.2, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut)
    );
    
    _startTrace();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }
  
  void _startTrace() async {
    if (!mounted) return;
    
    // Trigger real backend analysis immediately in parallel with trace animations
    final provider = context.read<AnalysisProvider>();
    final analysisFuture = provider.runAnalysis(animateSteps: false);

    setState(() { 
      _steps[0].state = AgentState.active; 
      _steps[0].subtitle = 'Processing...';
    });
    
    // 0.8s
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() {
      _steps[0].state = AgentState.complete;
      _steps[0].subtitle = ''; // Removed or kept? Prompt: "At 0.8s, mark Complete." Let's clear the processing text.
      _steps[1].state = AgentState.active;
      _steps[1].subtitle = 'Processing...';
      _confidence = 35;
    });
    
    // 2.2s (delta 1400ms)
    await Future.delayed(const Duration(milliseconds: 1400));
    
    // Await the API call results if it hasn't completed yet (guarantees data integrity)
    await analysisFuture;
    
    if (!mounted) return;
    setState(() {
      _steps[1].state = AgentState.complete;
      final resolved = provider.conflictResolved;
      final trustedStock = resolved.isNotEmpty ? resolved[0]['trusted_stock']?.toString() ?? '70' : '70';
      _steps[1].subtitle = 'True stock confirmed — $trustedStock units';
      _steps[2].state = AgentState.active;
      _steps[2].subtitle = 'Processing...';
      _confidence = 50;
    });
    
    // 4.3s (delta 2100ms)
    await Future.delayed(const Duration(milliseconds: 2100));
    if (!mounted) return;
    setState(() {
      _steps[2].state = AgentState.complete;
      final riskCount = provider.riskTable.length;
      _steps[2].subtitle = '$riskCount SKUs mapped to risk tiers';
      _steps[3].state = AgentState.active;
      _steps[3].subtitle = 'Checking budget constraints...';
      _confidence = 65;
    });
    
    // 5.5s (delta 1200ms)
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      _steps[3].subtitle = 'China Order Rejected. Retrying Dubai Fallback (Attempt 1/3)...';
      _steps[3].subtitleColor = const Color(0xFFE67E22);
    });
    
    // 6.8s (delta 1300ms)
    await Future.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    setState(() {
      _steps[3].subtitle = 'Retrying Dubai Fallback (Attempt 2/3)...';
      _steps[3].subtitleColor = const Color(0xFFE67E22);
    });
    
    // 8.0s (delta 1200ms)
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      _steps[3].subtitle = 'Dubai Fallback Approved (Rs. 3.8M)';
      _steps[3].subtitleColor = const Color(0xFF2a4a1a);
      _steps[3].state = AgentState.complete;
      _confidence = 92;
    });
    
    // 8.5s (delta 500ms)
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() {
      _steps[4].state = AgentState.active;
      _steps[4].subtitle = 'Processing...';
    });
    
    // 10.0s (delta 1500ms)
    await Future.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    setState(() {
      _steps[4].state = AgentState.complete;
      _steps[4].subtitle = 'Advisory Ready: Secure Dubai Fallback Inventory';
      _confidence = 100;
      _isComplete = true;
    });
  }

  Widget _buildStepIcon(AgentStep step, int index) {
    if (step.state == AgentState.complete) {
      return Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: Color(0xFFD7DECA),
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.check, color: Color(0xFF2a4a1a), size: 18),
      );
    } else if (step.state == AgentState.active) {
      return FadeTransition(
        opacity: _pulseAnimation,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF212121), width: 2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Center(
            child: SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF212121)),
              ),
            ),
          ),
        ),
      );
    } else {
      return Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: Color(0xFFE6EFEF),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            "${index + 1}",
            style: GoogleFonts.urbanist(
              color: const Color(0xFF212121).withOpacity(0.5),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F9),
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6EFEF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.arrow_back, color: Color(0xFF212121)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      "Agent Reasoning Trace Refined",
                      style: GoogleFonts.urbanist(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF212121),
                      ),
                    ),
                  ),
                  const Icon(Icons.more_vert, color: Color(0xFF212121)),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    // Status Info Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isComplete ? "Execution complete" : "Agents running",
                              style: GoogleFonts.urbanist(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF212121),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "5 agents · Antigravity",
                              style: GoogleFonts.urbanist(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF212121).withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        if (_isComplete)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFD7DECA),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "TRACE DONE",
                              style: GoogleFonts.urbanist(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2a4a1a),
                              ),
                            ),
                          )
                        else
                          FadeTransition(
                            opacity: _pulseAnimation,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF4444),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                "LIVE",
                                style: GoogleFonts.urbanist(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Confidence Meter
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6EFEF),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Confidence",
                                style: GoogleFonts.urbanist(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF212121),
                                ),
                              ),
                              Text(
                                "$_confidence%",
                                style: GoogleFonts.urbanist(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF212121),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            height: 8,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: const Color(0xFF212121).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                return Align(
                                  alignment: Alignment.centerLeft,
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 500),
                                    curve: Curves.easeInOut,
                                    width: constraints.maxWidth * (_confidence / 100),
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF212121),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // List / Cards
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _steps.length,
                      separatorBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(left: 15.0),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            width: 2,
                            height: 24,
                            color: const Color(0xFFE6EFEF),
                          ),
                        ),
                      ),
                      itemBuilder: (context, index) {
                        final step = _steps[index];
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildStepIcon(step, index),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    step.title,
                                    style: GoogleFonts.urbanist(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: step.state == AgentState.waiting
                                          ? const Color(0xFF212121).withOpacity(0.4)
                                          : const Color(0xFF212121),
                                    ),
                                  ),
                                  if (step.subtitle.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    AnimatedSwitcher(
                                      duration: const Duration(milliseconds: 300),
                                      child: Text(
                                        step.subtitle,
                                        key: ValueKey<String>(step.subtitle),
                                        style: GoogleFonts.urbanist(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: step.subtitleColor ?? 
                                                 const Color(0xFF212121).withOpacity(0.6),
                                        ),
                                      ),
                                    ),
                                  ]
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    
                    const SizedBox(height: 100), // spacing for bottom nav if any, or button
                  ],
                ),
              ),
            ),
            
            // Navigation & Exit CTA
            if (_isComplete)
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ConflictResolutionScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF212121),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      "View Resolution Strategy Matrix",
                      style: GoogleFonts.urbanist(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFEFFDA3),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
