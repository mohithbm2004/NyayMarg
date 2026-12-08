import 'api_client.dart';

class BookmarksApi {
  static Future<bool> addBookmark(Map<String, dynamic> data) async {
    try {
      await ApiClient.post('/api/v1/bookmarks/', body: data, requireAuth: true);
      return true;
    } catch (_) {
      return false;
    }
  }
}
