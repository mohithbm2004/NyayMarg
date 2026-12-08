import 'package:dio/dio.dart';
import '../core/constants.dart';

class PredictionService {
  final Dio _dio;

  PredictionService() : _dio = Dio(BaseOptions(baseUrl: AppConstants.baseUrl));

  Future<Map<String, dynamic>> predictRisk(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('/api/v1/courts/predict-risk', data: data);
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception(_handleError(e));
    } catch (e) {
      throw Exception('Failed to predict risk: $e');
    }
  }

  String _handleError(DioException error) {
    if (error.response != null && error.response?.data != null) {
      final data = error.response?.data;
      if (data is Map && data.containsKey('detail')) {
        return data['detail'].toString();
      }
      return 'Server Error: ${error.response?.statusCode}';
    }
    return error.message ?? 'Unknown network error';
  }
}
