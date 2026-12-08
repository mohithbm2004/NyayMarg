import 'api_client.dart';

class CourtsApi {
  static Future<Map<String, dynamic>> getStatsSummary() async {
    return await ApiClient.get('/api/v1/courts/stats/summary');
  }

  static Future<List<dynamic>> getCourts({String? state, int pageSize = 200, String? risk, String? courtType}) async {
    final params = <String, String>{'page_size': pageSize.toString()};
    if (state != null && state.isNotEmpty) params['state'] = state;
    if (risk != null && risk.isNotEmpty) params['risk'] = risk;
    if (courtType != null && courtType.isNotEmpty) params['court_type'] = courtType;
    
    try {
      final res = await ApiClient.get('/api/v1/courts/', params: params);
      return res is List ? res : (res['items'] ?? []);
    } catch (_) {
      return [];
    }
  }

  static Future<Map<String, dynamic>?> getCourt(String courtId) async {
    try {
      return await ApiClient.get('/api/v1/courts/$courtId');
    } catch (_) {
      return null;
    }
  }

  static Future<List<dynamic>> getJudges(String courtId) async {
    try {
      return await ApiClient.get('/api/v1/courts/$courtId/judges');
    } catch (_) {
      return [];
    }
  }

  static Future<List<dynamic>> getCases(String courtId) async {
    try {
      return await ApiClient.get('/api/v1/courts/$courtId/cases');
    } catch (_) {
      return [];
    }
  }

  static Future<Map<String, dynamic>?> predictRisk(String courtId) async {
    try {
      return await ApiClient.post('/api/v1/courts/predict-risk', body: {'court_id': courtId});
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getRiskMap() async {
    try {
      return await ApiClient.get('/api/v1/courts/stats/risk-map');
    } catch (_) {
      return null;
    }
  }
}
