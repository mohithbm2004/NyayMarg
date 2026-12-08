// ─────────────────────────────────────────────
//  NyayMarg – Court API Service
// ─────────────────────────────────────────────

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/court_models.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class CourtsApiService {
  static const String _baseUrl = 'https://justicegraph-api.mangodune-849f67c0.centralindia.azurecontainerapps.io/api/v1';
  static const Duration _timeout = Duration(seconds: 20);

  // ── 1. List Courts ──────────────────────────────────────────────────────────
  Future<CourtListResponse> listCourts({
    String? state,
    String? courtType,
    String? risk,
    int page = 1,
    int pageSize = 20,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'page_size': pageSize.toString(),
    };
    if (state != null && state.isNotEmpty) params['state'] = state;
    if (courtType != null && courtType.isNotEmpty) params['court_type'] = courtType;
    if (risk != null && risk.isNotEmpty) params['risk'] = risk;

    final uri = Uri.parse('$_baseUrl/courts/').replace(queryParameters: params);
    final response = await http.get(uri).timeout(_timeout);
    return _handle(response, (json) => CourtListResponse.fromJson(json));
  }

  // ── 2. Court Summary ────────────────────────────────────────────────────────
  Future<CourtSummary> getCourtSummary() async {
    final uri = Uri.parse('$_baseUrl/courts/stats/summary');
    final response = await http.get(uri).timeout(_timeout);
    return _handle(response, (json) => CourtSummary.fromJson(json));
  }

  // ── 3. Risk Map ─────────────────────────────────────────────────────────────
  Future<List<RiskMapEntry>> getRiskMap() async {
    final uri = Uri.parse('$_baseUrl/courts/stats/risk-map');
    final response = await http.get(uri).timeout(_timeout);
    final body = _decodeBody(response);
    if (body is List) {
      return body.map((e) => RiskMapEntry.fromJson(e)).toList();
    }
    throw ApiException('Unexpected response format');
  }

  // ── 4. Get Court by ID ──────────────────────────────────────────────────────
  Future<Court> getCourtById(String courtId) async {
    final uri = Uri.parse('$_baseUrl/courts/$courtId');
    final response = await http.get(uri).timeout(_timeout);
    return _handle(response, (json) => Court.fromJson(json));
  }

  // ── 5. Court Judges ─────────────────────────────────────────────────────────
  Future<List<Judge>> getCourtJudges(String courtId) async {
    final uri = Uri.parse('$_baseUrl/courts/$courtId/judges');
    final response = await http.get(uri).timeout(_timeout);
    final body = _decodeBody(response);
    if (body is List) {
      return body.map((e) => Judge.fromJson(e)).toList();
    }
    throw ApiException('Unexpected response format');
  }

  // ── 6. Court Cases ──────────────────────────────────────────────────────────
  Future<CourtCasesResponse> getCourtCases(
    String courtId, {
    int page = 1,
    int pageSize = 20,
  }) async {
    final uri = Uri.parse('$_baseUrl/courts/$courtId/cases').replace(
      queryParameters: {
        'page': page.toString(),
        'page_size': pageSize.toString(),
      },
    );
    final response = await http.get(uri).timeout(_timeout);
    return _handle(response, (json) => CourtCasesResponse.fromJson(json));
  }

  // ── 7. Predict Risk ─────────────────────────────────────────────────────────
  Future<RiskPrediction> predictRisk({
    required int judgeStrength,
    required int pendingCases,
    required int monthlyFilingRate,
    required int monthlyDisposalRate,
    required int avgDisposalTimeDays,
    required double infrastructureScore,
    required double digitizationLevel,
  }) async {
    final uri = Uri.parse('$_baseUrl/courts/predict-risk');
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'judge_strength': judgeStrength,
            'pending_cases': pendingCases,
            'monthly_filing_rate': monthlyFilingRate,
            'monthly_disposal_rate': monthlyDisposalRate,
            'avg_disposal_time_days': avgDisposalTimeDays,
            'infrastructure_score': infrastructureScore,
            'digitization_level': digitizationLevel,
          }),
        )
        .timeout(_timeout);
    return _handle(response, (json) => RiskPrediction.fromJson(json));
  }

  // ── Helpers ─────────────────────────────────────────────────────────────────
  T _handle<T>(http.Response response, T Function(Map<String, dynamic>) fromJson) {
    final body = _decodeBody(response);
    if (response.statusCode == 200) {
      if (body is Map<String, dynamic>) return fromJson(body);
      throw ApiException('Unexpected response format');
    }
    final detail = body is Map ? (body['detail'] ?? 'Unknown error') : 'Unknown error';
    throw ApiException(detail.toString(), statusCode: response.statusCode);
  }

  dynamic _decodeBody(http.Response response) {
    try {
      return jsonDecode(response.body);
    } catch (_) {
      throw ApiException('Failed to parse server response');
    }
  }
}
