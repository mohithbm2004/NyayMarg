import 'api_client.dart';

class IkApi {
  static Future<List<dynamic>> search(String query, {String doctype = 'judgments'}) async {
    try {
      final res = await ApiClient.get('/api/v1/ik/search', params: {'q': query, 'doctype': doctype});
      return res is List ? res : (res['items'] ?? []);
    } catch (_) {
      return [];
    }
  }

  static Future<Map<String, dynamic>?> getDoc(String docId) async {
    try {
      return await ApiClient.get('/api/v1/ik/doc/$docId');
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getMetadata(String docId) async {
    try {
      return await ApiClient.get('/api/v1/ik/metadata/$docId');
    } catch (_) {
      return null;
    }
  }

  static Future<bool> importIK(String query, {int count = 10}) async {
    try {
      await ApiClient.post('/api/v1/ik/import?query=$query&count=$count', requireAuth: true);
      return true;
    } catch (_) {
      return false;
    }
  }
}

class CasesApi {
  static Future<Map<String, dynamic>> getStatsSummary() async {
    return await ApiClient.get('/api/v1/cases/stats/summary');
  }

  static Future<List<dynamic>> search(String query) async {
    try {
      final res = await ApiClient.get('/api/v1/cases/search', params: {'q': query});
      return res is List ? res : (res['items'] ?? []);
    } catch (_) {
      return [];
    }
  }

  static Future<List<dynamic>> getCases({String? caseType}) async {
    final params = <String, String>{};
    if (caseType != null) params['case_type'] = caseType;
    try {
      final res = await ApiClient.get('/api/v1/cases/', params: params);
      return res is List ? res : (res['items'] ?? []);
    } catch (_) {
      return [];
    }
  }

  static Future<Map<String, dynamic>?> getCase(String caseId) async {
    try {
      return await ApiClient.get('/api/v1/cases/$caseId');
    } catch (_) {
      return null;
    }
  }
}

class SimilarApi {
  static Future<List<dynamic>> searchSimilar(String docId) async {
    try {
      final res = await ApiClient.post('/api/v1/similar/search', body: {'doc_id': docId});
      return res is List ? res : (res['items'] ?? []);
    } catch (_) {
      return [];
    }
  }
}
