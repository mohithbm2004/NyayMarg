import 'api_client.dart';

class PredictApi {
  static Future<List<dynamic>> getHistory({int pageSize = 3}) async {
    try {
      final res = await ApiClient.get('/api/v1/predict/history', params: {'page_size': pageSize.toString()});
      return res is List ? res : (res['items'] ?? []);
    } catch (_) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> predict({
    required String courtId,
    required String caseType,
    required int hearingCount,
    required double complexityScore,
  }) async {
    return await ApiClient.post('/api/v1/predict/', body: {
      'court_id': courtId,
      'case_type': caseType,
      'hearing_count': hearingCount,
      'complexity_score': complexityScore,
    }, requireAuth: true); // usually prediction needs auth to save history, but the API may not strictly require it. Assuming it does or passes through.
  }
}
