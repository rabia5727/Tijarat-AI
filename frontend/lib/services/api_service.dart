import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://localhost:8000';
  static const Duration _timeout = Duration(seconds: 15);

  // ============================================
  // Market Analysis Endpoint
  // ============================================
  
  static Future<Map<String, dynamic>> analyzeMarket({String? phone, bool executeReal = false}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/analyze'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          if (phone != null) 'user_phone': phone,
          'execute_real': executeReal,
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } else {
        print('API returned ${response.statusCode}: ${response.body}');
        return _fallback();
      }
    } catch (e) {
      print('API ERROR: $e');
      return _fallback();
    }
  }

  static Map<String, dynamic> _fallback() {
    return {
      'sources_read': [],
      'conflict_detected': false,
      'conflict_resolved': [],
      'risk_table': [],
      'action_chain': [],
      'execution_log': [],
      'before_state': {},
      'after_state': {},
      'total_latency_seconds': 0.0
    };
  }

  // ============================================
  // User Profile Endpoints (WITH TIMEOUTS)
  // ============================================

  static Future<Map<String, dynamic>> saveUserProfile(Map<String, dynamic> profile) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/user/profile'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(profile),
      ).timeout(_timeout);  // ✅ Added timeout
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print('Backend returned ${response.statusCode}: ${response.body}');
        return {'success': false, 'message': 'Server error: ${response.statusCode}'};
      }
    } catch (e) {
      print('Network error saving profile: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> getUserProfile(String phone) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/user/profile/$phone'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);  // ✅ Added timeout
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'success': false, 'message': 'Profile not found'};
      }
    } catch (e) {
      print('Network error loading profile: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> updateUserProfile(String phone, Map<String, dynamic> profile) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/api/user/profile/$phone'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(profile),
      ).timeout(_timeout);  // ✅ Added timeout
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print('Backend returned ${response.statusCode}: ${response.body}');
        return {'success': false, 'message': 'Server error: ${response.statusCode}'};
      }
    } catch (e) {
      print('Network error updating profile: $e');
      return {'success': false, 'message': e.toString()};
    }
  }

  // ============================================
  // Data Sources Endpoint
  // ============================================

  static Future<Map<String, dynamic>> getDataSources() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/data-sources'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(_timeout);  // ✅ Added timeout
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {'success': false, 'sources': [], 'total_sources': 0, 'ready_sources': 0};
      }
    } catch (e) {
      print('Network error loading data sources: $e');
      return {'success': false, 'sources': [], 'total_sources': 0, 'ready_sources': 0};
    }
  }
}