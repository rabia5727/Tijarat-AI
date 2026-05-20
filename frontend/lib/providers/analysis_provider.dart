import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/analysis_result.dart';
import '../services/api_service.dart';

class AnalysisProvider extends ChangeNotifier {
  AnalysisResult? result;
  bool isLoading = false;
  String currentAgentStep = '';
  List<Map<String, dynamic>> traceLog = [];

  Future<void> runAnalysis({bool animateSteps = true}) async {
    isLoading = true;
    traceLog = [];
    result = null;
    currentAgentStep = 'Starting...';
    notifyListeners();

    // Step 1 — show agent steps animating BEFORE API responds
    final agentSteps = [
      {
        'agent': 'Agent 1',
        'title': 'Content Reader',
        'detail': 'Reading all 5 sources simultaneously...',
        'status': 'running'
      },
      {
        'agent': 'Agent 2',
        'title': 'Contradiction Resolver',
        'detail': 'Comparing warehouse CSV vs live dashboard...',
        'status': 'running'
      },
      {
        'agent': 'Agent 3',
        'title': 'Impact Analyzer',
        'detail': 'Mapping threats to your SKUs...',
        'status': 'running'
      },
      {
        'agent': 'Agent 4',
        'title': 'Decision Maker',
        'detail': 'Checking budget constraints...',
        'status': 'running'
      },
      {
        'agent': 'Agent 5',
        'title': 'Action Executor',
        'detail': 'Executing action chain...',
        'status': 'running'
      },
    ];

    if (animateSteps) {
      // Animate each step appearing
      for (var step in agentSteps) {
        currentAgentStep = '${step['agent']}: ${step['title']}';
        traceLog.add({...step, 'status': 'running'});
        notifyListeners();
        await Future.delayed(const Duration(milliseconds: 900));
      }
    } else {
      // Bypass artificial delay and immediately populate the running steps for the UI
      for (var step in agentSteps) {
        traceLog.add({...step, 'status': 'running'});
      }
      notifyListeners();
    }

    // Step 2 — now call the real backend
    try {
      final prefs = await SharedPreferences.getInstance();
      final userPhone = prefs.getString('user_phone');
      final responseMap = await ApiService.analyzeMarket(phone: userPhone, executeReal: false);
      result = AnalysisResult.fromJson(responseMap);

      // Update trace steps to done
      traceLog = traceLog.map((step) {
        return {...step, 'status': 'done'};
      }).toList();

      // Mark conflict step specially
      if (result!.conflictDetected) {
        traceLog[1] = {
          ...traceLog[1],
          'status': 'conflict',
          'detail':
              'Contradiction found — warehouse CSV stale. True stock = ${result!.conflictResolved.isNotEmpty ? result!.conflictResolved[0]['trusted_stock'] ?? '70' : '70'} units.'
        };
      }

      currentAgentStep = 'Analysis complete';
    } catch (e) {
      currentAgentStep = 'Error: $e';
      traceLog.add({
        'agent': 'Error',
        'title': 'Failed',
        'detail': e.toString(),
        'status': 'error'
      });
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> executePlan() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userPhone = prefs.getString('user_phone');
      final responseMap = await ApiService.analyzeMarket(phone: userPhone, executeReal: true);
      result = AnalysisResult.fromJson(responseMap);
      notifyListeners();
    } catch (e) {
      print('Error executing plan: $e');
    }
  }

  // Clean getters for every screen
  bool get conflictDetected => result?.conflictDetected ?? false;
  List get conflictResolved => result?.conflictResolved ?? [];
  List get riskTable => result?.riskTable ?? [];
  List get actionChain => result?.actionChain ?? [];
  List get executionLog => result?.executionLog ?? [];
  Map get beforeState => result?.beforeState ?? {};
  Map get afterState => result?.afterState ?? {};
  double get latency => result?.totalLatencySeconds ?? 0.0;
  List get sourcesRead => result?.sourcesRead ?? [];
}