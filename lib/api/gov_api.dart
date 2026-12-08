import 'api_client.dart';

class GovApi {
  static Future<Map<String, dynamic>?> getPendency({String? state}) async {
    try {
      final params = state != null ? {'state': state} : <String, String>{};
      return await ApiClient.get('/api/v1/gov/pendency', params: params);
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>?> getInfrastructure({String? state}) async {
    try {
      final params = state != null ? {'state': state} : <String, String>{};
      return await ApiClient.get('/api/v1/gov/infrastructure', params: params);
    } catch (_) {
      return null;
    }
  }
}
