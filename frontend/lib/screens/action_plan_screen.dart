import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/analysis_provider.dart';
import 'execution_monitor_screen.dart';

class ActionPlanScreen extends StatefulWidget {
  const ActionPlanScreen({super.key});

  @override
  State<ActionPlanScreen> createState() => _ActionPlanScreenState();
}

class _ActionPlanScreenState extends State<ActionPlanScreen>
    with TickerProviderStateMixin {
  bool isPlanConfirmed = false;
  late AnimationController _staggerController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final List<Animation<double>> _fadeAnimations = [];
  final List<Animation<Offset>> _slideAnimations = [];

  @override
  void initState() {
    super.initState();
    
    // Staggered entrance animation
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // 7 elements total to animate
    for (int i = 0; i < 7; i++) {
      final double start = (i * 0.1).clamp(0.0, 1.0);
      final double end = (start + 0.4).clamp(0.0, 1.0);

      _fadeAnimations.add(
        Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _staggerController,
            curve: Interval(start, end, curve: Curves.easeOut),
          ),
        ),
      );

      _slideAnimations.add(
        Tween<Offset>(begin: const Offset(0.0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _staggerController,
            curve: Interval(start, end, curve: Curves.easeOut),
          ),
        ),
      );
    }

    // Pulse animation for fallback item highlight
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _staggerController.forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _onConfirmPlan() async {
    setState(() {
      isPlanConfirmed = true;
    });
    
    // Trigger the real execution on the backend!
    await context.read<AnalysisProvider>().executePlan();
    
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ExecutionMonitorScreen()),
    ).then((_) {
      if (mounted) {
        setState(() {
          isPlanConfirmed = false;
        });
      }
    });
  }

  Widget _buildVerticalLine() {
    return Padding(
      padding: const EdgeInsets.only(left: 13.0),
      child: Container(
        width: 2,
        height: 24,
        color: const Color(0xFF212121).withOpacity(0.1),
      ),
    );
  }

  Widget _buildStepItem({
    required int index,
    required String number,
    required Color numberBg,
    required Color numberColor,
    required String title,
    required TextStyle titleStyle,
    required Widget subtitle,
    required String price,
    required Color priceColor,
  }) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: numberBg,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  number,
                  style: GoogleFonts.urbanist(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: numberColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: titleStyle,
                  ),
                  const SizedBox(height: 2),
                  subtitle,
                ],
              ),
            ),
            Text(
              price,
              style: GoogleFonts.urbanist(
                fontSize: price == "Free" ? 12 : 14,
                fontWeight: price == "Free" ? FontWeight.w500 : FontWeight.bold,
                color: priceColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnalysisProvider>();
    final beforeBudget = provider.beforeState['budget_pkr'] ?? 8000000;
    final afterBudget = provider.afterState['budget_pkr'] ?? 4200000;
    final budgetUsed = beforeBudget - afterBudget;
    final riskTable = provider.riskTable;
    final topSku = riskTable.isNotEmpty ? riskTable[0] : null;
    final topSkuName = topSku?['sku_name'] ?? 'Samsung A15 (import)';
    final oldCost = topSku?['old_cost_pkr'] ?? 38000;
    final newCost = topSku?['new_cost_pkr'] ?? 42560;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F5F9),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Custom Navigation Header Frame
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFFDA3),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Color(0xFF212121)),
                  ),
                ],
              ),
            ),

            // Screen Identity Title
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 8),
              child: Text(
                "Execution Strategy",
                style: GoogleFonts.urbanist(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF212121),
                ),
              ),
            ),

            // Financial Budget Guardrail Pill
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFD7DECA),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "BUDGET CAP",
                      style: GoogleFonts.urbanist(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2a4a1a),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: Color(0xFF2a4a1a),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Rs. ${(beforeBudget / 1000000).toStringAsFixed(1)}M',
                      style: GoogleFonts.urbanist(
                        fontSize: 12,
                        fontWeight: FontWeight.w600, // SemiBold
                        color: const Color(0xFF212121),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Strategy Playbook Timeline
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(left: 20, right: 20, bottom: 100),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6EFEF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Step 1
                      _buildStepItem(
                        index: 0,
                        number: "1",
                        numberBg: const Color(0xFFEFFDA3),
                        numberColor: const Color(0xFF212121),
                        title: "Alert warehouse team",
                        titleStyle: GoogleFonts.urbanist(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF212121),
                        ),
                        subtitle: Text(
                          "Instant · internal",
                          style: GoogleFonts.urbanist(
                            fontSize: 12,
                            fontWeight: FontWeight.w400, // Regular
                            color: const Color(0xFF212121).withOpacity(0.6),
                          ),
                        ),
                        price: "Free",
                        priceColor: const Color(0xFF212121).withOpacity(0.6),
                      ),
                      
                      _buildVerticalLine(),

                      // Step 2
                      _buildStepItem(
                        index: 1,
                        number: "2",
                        numberBg: const Color(0xFFEFFDA3),
                        numberColor: const Color(0xFF212121),
                        title: "SMS procurement",
                        titleStyle: GoogleFonts.urbanist(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF212121),
                        ),
                        subtitle: Text(
                          "30 sec · automated",
                          style: GoogleFonts.urbanist(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF212121).withOpacity(0.6),
                          ),
                        ),
                        price: "Free",
                        priceColor: const Color(0xFF212121).withOpacity(0.6),
                      ),

                      _buildVerticalLine(),

                      // Step 3 (China Order)
                      _buildStepItem(
                        index: 2,
                        number: "3",
                        numberBg: const Color(0xFFFF4444),
                        numberColor: Colors.white,
                        title: "China order",
                        titleStyle: GoogleFonts.urbanist(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF212121).withOpacity(0.4),
                          decoration: TextDecoration.lineThrough,
                        ),
                        subtitle: Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF4444),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            "OVER BUDGET — REJECTED",
                            style: GoogleFonts.urbanist(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        price: 'Rs. ${((beforeBudget * 1.825) / 1000000).toStringAsFixed(1)}M',
                        priceColor: const Color(0xFFFF4444),
                      ),

                      // Divider for Step 4
                      FadeTransition(
                        opacity: _fadeAnimations[3],
                        child: SlideTransition(
                          position: _slideAnimations[3],
                          child: Row(
                            children: [
                              _buildVerticalLine(),
                              const SizedBox(width: 8),
                              Container(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(50),
                                  border: Border.all(
                                    color: const Color(0xFF212121).withOpacity(0.1),
                                  ),
                                ),
                                child: Text(
                                  "FALLBACK TRIGGERED",
                                  style: GoogleFonts.urbanist(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF212121).withOpacity(0.6),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Step 4 (Dubai Fallback)
                      FadeTransition(
                        opacity: _fadeAnimations[4],
                        child: SlideTransition(
                          position: _slideAnimations[4],
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.subdirectory_arrow_right_rounded,
                                  color: Color(0xFF2a8a2a),
                                  size: 24,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Dubai fallback order",
                                        style: GoogleFonts.urbanist(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: const Color(0xFF212121),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      FadeTransition(
                                        opacity: _pulseAnimation,
                                        child: Text(
                                          "Within budget · approved ✓",
                                          style: GoogleFonts.urbanist(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500, // Medium
                                            color: const Color(0xFF2a8a2a),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  'Rs. ${(budgetUsed / 1000000).toStringAsFixed(1)}M',
                                  style: GoogleFonts.urbanist(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF2a8a2a),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      _buildVerticalLine(),

                      // Step 5
                      _buildStepItem(
                        index: 5,
                        number: "4",
                        numberBg: const Color(0xFFEFFDA3),
                        numberColor: const Color(0xFF212121),
                        title: "Notify 15 buyers",
                        titleStyle: GoogleFonts.urbanist(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF212121),
                        ),
                        subtitle: Text(
                          "5-7 day delay · 3% discount",
                          style: GoogleFonts.urbanist(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF212121).withOpacity(0.6),
                          ),
                        ),
                        price: "Free",
                        priceColor: const Color(0xFF212121).withOpacity(0.6),
                      ),
                      
                      _buildVerticalLine(),

                      // Step 6
                      _buildStepItem(
                        index: 6,
                        number: "5",
                        numberBg: const Color(0xFFEFFDA3),
                        numberColor: const Color(0xFF212121),
                        title: "Monitor every 6h",
                        titleStyle: GoogleFonts.urbanist(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF212121),
                        ),
                        subtitle: Text(
                          "24hr tracking cycle",
                          style: GoogleFonts.urbanist(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF212121).withOpacity(0.6),
                          ),
                        ),
                        price: "Free",
                        priceColor: const Color(0xFF212121).withOpacity(0.6),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      
      // Sticky Action Bottom Bar
      bottomNavigationBar: Container(
        color: const Color(0xFF212121),
        padding: EdgeInsets.only(
          left: 20, 
          right: 20, 
          top: 16, 
          bottom: MediaQuery.of(context).padding.bottom > 0 
                  ? MediaQuery.of(context).padding.bottom 
                  : 20,
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "POWERED BY",
                  style: GoogleFonts.urbanist(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white.withOpacity(0.6),
                  ),
                ),
                Text(
                  "TijaratAI",
                  style: GoogleFonts.urbanist(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const Spacer(),
            GestureDetector(
              onTap: isPlanConfirmed ? null : _onConfirmPlan,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: isPlanConfirmed ? const Color(0xFFEFFDA3).withOpacity(0.7) : const Color(0xFFEFFDA3),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Center(
                  child: isPlanConfirmed
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF212121)),
                          ),
                        )
                      : Text(
                          "Confirm Plan",
                          style: GoogleFonts.urbanist(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF212121),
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
