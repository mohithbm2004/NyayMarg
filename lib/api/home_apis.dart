import 'api_client.dart';

class AnalyticsApi {
  static Future<Map<String, dynamic>> getOverview() async {
    return await ApiClient.get('/api/v1/analytics/overview');
  }
}

class CourtsApi {
  static Future<Map<String, dynamic>> getStatsSummary() async {
    return await ApiClient.get('/api/v1/courts/stats/summary');
  }
}



class PredictApi {
  static Future<List<dynamic>> getHistory({int pageSize = 3}) async {
    try {
      final res = await ApiClient.get('/api/v1/predict/history', params: {'page_size': pageSize.toString()});
      return res is List ? res : (res['items'] ?? []);
    } catch (_) {
      return []; // Return empty list on 401 or network error
    }
  }
}

class ModelApi {
  static Future<Map<String, dynamic>> getActiveModel() async {
    try {
      return await ApiClient.get('/api/v1/model/active');
    } catch (_) {
      return {'name': 'NyayMarg Base Model', 'accuracy': 0.85};
    }
  }
}
