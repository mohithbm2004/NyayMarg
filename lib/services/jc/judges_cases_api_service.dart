// ─────────────────────────────────────────────
//  NyayMarg – Judges & Cases API Service
// ─────────────────────────────────────────────

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/jc/judges_cases_models.dart';
import '../../core/constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class JudgesCasesApiService {
  static const String _base = AppConstants.apiV1;
  static const Duration _timeout = Duration(seconds: 20);

  // ══ JUDGES ═══════════════════════════════════════════════════════════════════

  /// 1. List Judges (with optional state & specialization filters)
  Future<JudgeListResponse> listJudges({
    String? state,
    String? specialization,
    int page = 1,
    int pageSize = 20,
  }) async {
    final params = <String, String>{
      'page': page.toString(),
      'page_size': pageSize.toString(),
    };
    if (state != null && state.isNotEmpty) {
      params['state'] = state;
    }
    if (specialization != null && specialization.isNotEmpty) {
      params['specialization'] = specialization;
    }

    final uri =
        Uri.parse('$_base/judges/').replace(queryParameters: params);
    final res = await http.get(uri).timeout(_timeout);
    return _handle(res, (j) => JudgeListResponse.fromJson(j));
  }

  /// 2. Judge Leaderboard
  Future<List<Judge>> getLeaderboard({int topN = 10}) async {
    final uri = Uri.parse('$_base/judges/leaderboard')
        .replace(queryParameters: {'top_n': topN.toString()});
    final res = await http.get(uri).timeout(_timeout);
    final body = _decode(res);
    if (res.statusCode == 200 && body is List) {
      return body.map((e) => Judge.fromJson(e)).toList();
    }
    _throwError(res, body);
    return [];
  }

  /// 3. Bias Analysis
  Future<BiasAnalysis> getBiasAnalysis() async {
    final uri = Uri.parse('$_base/judges/stats/bias-analysis');
    final res = await http.get(uri).timeout(_timeout);
    return _handle(res, (j) => BiasAnalysis.fromJson(j));
  }

  /// 4. Performance Stats
  Future<PerformanceStats> getPerformanceStats() async {
    final uri = Uri.parse('$_base/judges/stats/performance');
    final res = await http.get(uri).timeout(_timeout);
    return _handle(res, (j) => PerformanceStats.fromJson(j));
  }

  /// 5. Judge Profile by ID
  Future<Judge> getJudgeById(String judgeId) async {
    final uri = Uri.parse('$_base/judges/$judgeId');
    final res = await http.get(uri).timeout(_timeout);
    return _handle(res, (j) => Judge.fromJson(j));
  }

  /// 6. Cases handled by a judge
  Future<CaseListResponse> getJudgeCases(String judgeId,
      {int page = 1, int pageSize = 20}) async {
    final uri =
        Uri.parse('$_base/judges/$judgeId/cases').replace(queryParameters: {
      'page': page.toString(),
      'page_size': pageSize.toString(),
    });
    final res = await http.get(uri).timeout(_timeout);
    return _handle(res, (j) => CaseListResponse.fromJson(j));
  }

  // ══ CASES ═════════════════════════════════════════════════════════════════════

  /// 7. Case Summary stats
  Future<CaseSummary> getCaseSummary() async {
    final uri = Uri.parse('$_base/cases/stats/summary');
    final res = await http.get(uri).timeout(_timeout);
    return _handle(res, (j) => CaseSummary.fromJson(j));
  }

  /// 8. Pendency distribution
  Future<CasePendency> getCasePendency() async {
    final uri = Uri.parse('$_base/cases/stats/pendency');
    final res = await http.get(uri).timeout(_timeout);
    return _handle(res, (j) => CasePendency.fromJson(j));
  }

  /// 9. Full-text search cases
  Future<CaseListResponse> searchCases(String query,
      {int page = 1, int pageSize = 20}) async {
    final uri =
        Uri.parse('$_base/cases/search').replace(queryParameters: {
      'q': query,
      'page': page.toString(),
      'page_size': pageSize.toString(),
    });
    final res = await http.get(uri).timeout(_timeout);
    return _handle(res, (j) => CaseListResponse.fromJson(j));
  }

  /// 10. Create new case
  Future<CourtCase> createCase(CreateCaseRequest req) async {
    final uri = Uri.parse('$_base/cases/');
    final res = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(req.toJson()),
        )
        .timeout(_timeout);
    return _handle(res, (j) => CourtCase.fromJson(j),
        expectedStatus: 201);
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  T _handle<T>(
    http.Response res,
    T Function(Map<String, dynamic>) fromJson, {
    int expectedStatus = 200,
  }) {
    final body = _decode(res);
    if (res.statusCode == expectedStatus && body is Map<String, dynamic>) {
      return fromJson(body);
    }
    _throwError(res, body);
    throw ApiException('Unexpected error');
  }

  dynamic _decode(http.Response res) {
    try {
      return jsonDecode(res.body);
    } catch (_) {
      throw ApiException('Could not parse server response (${res.statusCode})');
    }
  }

  void _throwError(http.Response res, dynamic body) {
    if (res.statusCode == 500) {
      throw ApiException('Server error (500). This endpoint may be unavailable.',
          statusCode: 500);
    }
    final detail = body is Map ? (body['detail'] ?? 'Unknown error') : 'Unknown error';
    throw ApiException(detail.toString(), statusCode: res.statusCode);
  }
}
