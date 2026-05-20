class AnalysisResult {
  final List<String> sourcesRead;
  final bool conflictDetected;
  final List<dynamic> conflictResolved;
  final List<dynamic> riskTable;
  final List<String> actionChain;
  final List<dynamic> executionLog;
  final Map<String, dynamic> beforeState;
  final Map<String, dynamic> afterState;
  final double totalLatencySeconds;

  AnalysisResult({
    required this.sourcesRead,
    required this.conflictDetected,
    required this.conflictResolved,
    required this.riskTable,
    required this.actionChain,
    required this.executionLog,
    required this.beforeState,
    required this.afterState,
    required this.totalLatencySeconds,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    return AnalysisResult(
      sourcesRead: List<String>.from(json['sources_read'] ?? []),
      conflictDetected: json['conflict_detected'] ?? false,
      conflictResolved: List<dynamic>.from(json['conflict_resolved'] ?? []),
      riskTable: List<dynamic>.from(json['risk_table'] ?? []),
      actionChain: List<String>.from(json['action_chain'] ?? []),
      executionLog: List<dynamic>.from(json['execution_log'] ?? []),
      beforeState: Map<String, dynamic>.from(json['before_state'] ?? {}),
      afterState: Map<String, dynamic>.from(json['after_state'] ?? {}),
      totalLatencySeconds: (json['total_latency_seconds'] ?? 0.0).toDouble(),
    );
  }

  factory AnalysisResult.empty() {
    return AnalysisResult(
      sourcesRead: [],
      conflictDetected: false,
      conflictResolved: [],
      riskTable: [],
      actionChain: [],
      executionLog: [],
      beforeState: {},
      afterState: {},
      totalLatencySeconds: 0.0,
    );
  }
}
