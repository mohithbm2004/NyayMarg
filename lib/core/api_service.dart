import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'constants.dart';
import 'exceptions.dart';

class ApiService {
  static final ApiService _instance = ApiService._();
  factory ApiService() => _instance;
  ApiService._();

  final _client  = http.Client();
  final _storage = const FlutterSecureStorage();

  // ── Headers ──────────────────────────────────────────────────────────────
  Future<Map<String, String>> _authHeader({bool json = true}) async {
    final token = await _storage.read(key: AppConstants.tokenKey);
    return {
      if (json) 'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── Response parser ───────────────────────────────────────────────────────
  dynamic _parse(http.Response response) {
    if (response.statusCode == 204) return {};
    if (response.body.isEmpty) return {};
    try {
      return jsonDecode(response.body);
    } catch (_) {
      return {};
    }
  }

  // ── Error handler ─────────────────────────────────────────────────────────
  // Parses FastAPI detail (string or validation list) into a human message.
  Never _throw(http.Response response) {
    String message;
    try {
      final body   = jsonDecode(response.body);
      final detail = body['detail'];
      if (detail is List && detail.isNotEmpty) {
        // FastAPI 422 validation: [{"loc":[...], "msg":"...", "type":"..."}]
        message = detail
            .map((e) => e['msg']?.toString() ?? '')
            .where((s) => s.isNotEmpty)
            .join('; ');
      } else {
        message = detail?.toString() ?? body['message']?.toString() ?? '';
      }
    } catch (_) {
      message = 'Request failed (${response.statusCode})';
    }

    switch (response.statusCode) {
      case 401:
        throw ApiException(
            401,
            message.isNotEmpty
                ? message
                : 'Invalid credentials. Please check your email and password.');
      case 403:
        throw const ApiException(403, 'Access denied.');
      case 404:
        throw const ApiException(404, 'Resource not found.');
      case 409:
        throw ApiException(
            409,
            message.isNotEmpty
                ? message
                : 'This email address is already registered.');
      case 422:
        throw ApiException(422, message.isNotEmpty ? message : 'Validation error.');
      default:
        if (response.statusCode >= 500) {
          throw ApiException(response.statusCode,
              message.isNotEmpty ? message : 'Server error. Please try again later.');
        }
        throw ApiException(response.statusCode, message);
    }
  }

  // ── HTTP primitives ───────────────────────────────────────────────────────
  Future<dynamic> _get(String path,
      {Map<String, String?> params = const {}}) async {
    final uri = Uri.parse('${AppConstants.baseUrl}$path').replace(
      queryParameters: {
        for (var e in params.entries)
          if (e.value != null && e.value!.isNotEmpty) e.key: e.value!,
      },
    );
    try {
      final headers  = await _authHeader().timeout(const Duration(seconds: 5));
      final response = await _client
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 60));
      if (response.statusCode < 400) return _parse(response);
      _throw(response);
    } on SocketException {
      throw const ApiException(0, 'No internet connection.');
    } on TimeoutException {
      throw const ApiException(
          0, 'Server is waking up — please wait a moment and retry.');
    }
  }

  Future<dynamic> _post(String path,
      {Map<String, dynamic> body = const {},
      bool formEncoded = false}) async {
    try {
      final authHeaders = await _authHeader(json: !formEncoded).timeout(const Duration(seconds: 5));
      final headers     = Map<String, String>.from(authHeaders);
      if (formEncoded) {
        headers['Content-Type'] = 'application/x-www-form-urlencoded';
      }
      final response = await _client
          .post(
            Uri.parse('${AppConstants.baseUrl}$path'),
            headers: headers,
            body: formEncoded
                ? body.entries
                    .map((e) =>
                        '${e.key}=${Uri.encodeComponent(e.value.toString())}')
                    .join('&')
                : jsonEncode(body),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode < 400) return _parse(response);
      _throw(response);
    } on SocketException {
      throw const ApiException(0, 'No internet connection.');
    } on TimeoutException {
      throw const ApiException(
          0, 'Server is waking up — please wait a moment and retry.');
    }
  }

  Future<dynamic> _put(String path,
      {Map<String, dynamic> body = const {}}) async {
    try {
      final response = await _client
          .put(
            Uri.parse('${AppConstants.baseUrl}$path'),
            headers: await _authHeader(),
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 60));
      if (response.statusCode < 400) return _parse(response);
      _throw(response);
    } on SocketException {
      throw const ApiException(0, 'No internet connection.');
    } on TimeoutException {
      throw const ApiException(
          0, 'Server is waking up — please wait 30 s and retry.');
    }
  }

  Future<void> _delete(String path) async {
    try {
      final response = await _client
          .delete(Uri.parse('${AppConstants.baseUrl}$path'),
              headers: await _authHeader())
          .timeout(const Duration(seconds: 60));
      if (response.statusCode < 400) return;
      _throw(response);
    } on SocketException {
      throw const ApiException(0, 'No internet connection.');
    } on TimeoutException {
      throw const ApiException(
          0, 'Server is waking up — please wait 30 s and retry.');
    }
  }

  // ── HEALTH ────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getHealth() async =>
      (await _get('/health')) as Map<String, dynamic>;

  // ── AUTH ──────────────────────────────────────────────────────────────────
  /// POST /api/v1/auth/login — { email, password }
  Future<Map<String, dynamic>> login(String email, String password) async =>
      (await _post('/api/v1/auth/login',
          body: {'email': email, 'password': password})) as Map<String, dynamic>;

  /// POST /api/v1/auth/register — { email, password, full_name, role }
  Future<Map<String, dynamic>> register(
          String email, String password, String fullName, String role) async =>
      (await _post('/api/v1/auth/register', body: {
        'email':     email,
        'password':  password,
        'full_name': fullName,
        'role':      role,
      })) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getMe() async =>
      (await _get('/api/v1/auth/me')) as Map<String, dynamic>;

  Future<Map<String, dynamic>> updateProfile(String fullName,
          {String? avatarUrl}) async =>
      (await _put('/api/v1/auth/me', body: {
        'full_name': fullName,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
      })) as Map<String, dynamic>;

  // ── COURTS ────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getCourts({
    int page = 1,
    int pageSize = 20,
    String? state,
    String? courtType,
    String? risk,
  }) async =>
      (await _get('/api/v1/courts/', params: {
        'page': page.toString(),
        'page_size': pageSize.toString(),
        if (state != null) 'state': state,
        if (courtType != null) 'court_type': courtType,
        if (risk != null) 'risk': risk,
      })) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getCourt(String courtId) async =>
      (await _get('/api/v1/courts/$courtId')) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getCourtsSummary() async =>
      (await _get('/api/v1/courts/stats/summary')) as Map<String, dynamic>;

  Future<dynamic> getCourtsRiskMap() async =>
      await _get('/api/v1/courts/stats/risk-map');

  Future<List<dynamic>> getCourtJudges(String courtId) async {
    final d = await _get('/api/v1/courts/$courtId/judges');
    return d is List ? d : (d['items'] ?? []);
  }

  Future<Map<String, dynamic>> getCourtCases(String courtId,
          {int page = 1}) async =>
      (await _get('/api/v1/courts/$courtId/cases',
          params: {'page': page.toString()})) as Map<String, dynamic>;

  Future<Map<String, dynamic>> predictCourtRisk(
          Map<String, dynamic> req) async =>
      (await _post('/api/v1/courts/predict-risk', body: req))
          as Map<String, dynamic>;

  // ── JUDGES ────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getJudges({
    int page = 1,
    int pageSize = 20,
    String? state,
    String? specialization,
  }) async =>
      (await _get('/api/v1/judges/', params: {
        'page': page.toString(),
        'page_size': pageSize.toString(),
        if (state != null) 'state': state,
        if (specialization != null) 'specialization': specialization,
      })) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getJudge(String judgeId) async =>
      (await _get('/api/v1/judges/$judgeId')) as Map<String, dynamic>;

  Future<List<dynamic>> getJudgesLeaderboard({int topN = 10}) async {
    final d = await _get('/api/v1/judges/leaderboard',
        params: {'top_n': topN.toString()});
    return d is List ? d : (d['items'] ?? []);
  }

  Future<Map<String, dynamic>> getJudgesBiasAnalysis() async =>
      (await _get('/api/v1/judges/stats/bias-analysis')) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getJudgesPerformance() async =>
      (await _get('/api/v1/judges/stats/performance')) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getJudgeCases(String judgeId,
          {int page = 1}) async =>
      (await _get('/api/v1/judges/$judgeId/cases',
          params: {'page': page.toString()})) as Map<String, dynamic>;

  // ── CASES ─────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getCases({
    int page = 1,
    int pageSize = 20,
    String? caseType,
    String? status,
    String? state,
    String? courtId,
  }) async =>
      (await _get('/api/v1/cases/', params: {
        'page': page.toString(),
        'page_size': pageSize.toString(),
        if (caseType != null) 'case_type': caseType,
        if (status != null) 'status': status,
        if (state != null) 'state': state,
        if (courtId != null) 'court_id': courtId,
      })) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getCase(String caseId) async =>
      (await _get('/api/v1/cases/$caseId')) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getCasesSummary() async =>
      (await _get('/api/v1/cases/stats/summary')) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getCasesPendency() async =>
      (await _get('/api/v1/cases/stats/pendency')) as Map<String, dynamic>;

  Future<List<dynamic>> searchCases(String query, {int page = 1}) async {
    final d = await _get('/api/v1/cases/search',
        params: {'q': query, 'page': page.toString()});
    return d is List ? d : (d['items'] ?? []);
  }

  // ── LAWS ──────────────────────────────────────────────────────────────────
  Future<List<dynamic>> getLaws() async {
    final d = await _get('/api/v1/laws/');
    return d is List ? d : (d['items'] ?? []);
  }

  Future<Map<String, dynamic>> getLaw(String lawId) async =>
      (await _get('/api/v1/laws/$lawId')) as Map<String, dynamic>;

  Future<List<dynamic>> getLawsByCategory(String category) async {
    final d = await _get('/api/v1/laws/category/$category');
    return d is List ? d : (d['items'] ?? []);
  }

  // ── PREDICTIONS ───────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> predictOutcome(
          Map<String, dynamic> req) async =>
      (await _post('/api/v1/predict/', body: req)) as Map<String, dynamic>;

  Future<Map<String, dynamic>> predictRisk(Map<String, dynamic> req) async =>
      (await _post('/api/v1/predict/court-risk', body: req))
          as Map<String, dynamic>;

  Future<Map<String, dynamic>> getPredictionHistory(
          {int page = 1, int pageSize = 20}) async =>
      (await _get('/api/v1/predict/history',
          params: {
            'page': page.toString(),
            'page_size': pageSize.toString(),
          })) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getPrediction(String id) async =>
      (await _get('/api/v1/predict/$id')) as Map<String, dynamic>;

  Future<void> deletePrediction(String id) => _delete('/api/v1/predict/$id');

  // ── ANALYTICS ─────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> getAnalyticsOverview() async =>
      (await _get('/api/v1/analytics/overview')) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getOutcomeDistribution({String? fmt}) async =>
      (await _get('/api/v1/analytics/outcomes',
          params: {if (fmt != null) 'fmt': fmt})) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getCourtAnalytics({String? fmt}) async =>
      (await _get('/api/v1/analytics/courts',
          params: {if (fmt != null) 'fmt': fmt})) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getDurationTrend({String? fmt}) async =>
      (await _get('/api/v1/analytics/duration',
          params: {if (fmt != null) 'fmt': fmt})) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getCaseTypeDistribution({String? fmt}) async =>
      (await _get('/api/v1/analytics/case-types',
          params: {if (fmt != null) 'fmt': fmt})) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getJudgePerformanceAnalytics(
          {String? fmt}) async =>
      (await _get('/api/v1/analytics/judge-performance',
          params: {if (fmt != null) 'fmt': fmt})) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getStateHeatmap({String? fmt}) async =>
      (await _get('/api/v1/analytics/state-heatmap',
          params: {if (fmt != null) 'fmt': fmt})) as Map<String, dynamic>;

  Future<Map<String, dynamic>> getModelPerformance() async =>
      (await _get('/api/v1/analytics/model-performance')) as Map<String, dynamic>;

  // ── SIMILAR ───────────────────────────────────────────────────────────────
  Future<List<dynamic>> searchSimilar(String queryText,
      {int topN = 5,
      String? courtFilter,
      String? outcomeFilter}) async {
    final d = await _post('/api/v1/similar/search', body: {
      'query_text': queryText,
      'top_n': topN,
      if (courtFilter != null) 'court_filter': courtFilter,
      if (outcomeFilter != null) 'outcome_filter': outcomeFilter,
    });
    return d is List ? d : (d['results'] ?? d['items'] ?? []);
  }

  Future<Map<String, dynamic>> getSimilarCases(
          {int page = 1, int pageSize = 20}) async =>
      (await _get('/api/v1/similar/cases',
          params: {
            'page': page.toString(),
            'page_size': pageSize.toString(),
          })) as Map<String, dynamic>;

  // ── NOTIFICATIONS ─────────────────────────────────────────────────────────
  Future<List<dynamic>> getNotifications({bool unreadOnly = false}) async {
    final d = await _get('/api/v1/notifications/',
        params: {if (unreadOnly) 'unread_only': 'true'});
    return d is List ? d : (d['items'] ?? []);
  }

  Future<int> getUnreadCount() async {
    try {
      final d = await _get('/api/v1/notifications/unread-count');
      return (d['count'] ?? d['unread_count'] ?? 0) as int;
    } catch (_) {
      return 0;
    }
  }

  Future<void> markNotificationRead(String id) =>
      _put('/api/v1/notifications/$id/read');

  Future<void> markAllNotificationsRead() =>
      _put('/api/v1/notifications/read-all');

  Future<void> deleteNotification(String id) =>
      _delete('/api/v1/notifications/$id');

  // ── BOOKMARKS ─────────────────────────────────────────────────────────────
  Future<void> addBookmark(Map<String, dynamic> data) =>
      _post('/api/v1/bookmarks/', body: data);

  Future<List<dynamic>> getBookmarks({String? entityType}) async {
    final d = await _get('/api/v1/bookmarks/',
        params: {if (entityType != null) 'entity_type': entityType});
    return d is List ? d : (d['items'] ?? []);
  }

  Future<void> deleteBookmark(String id) => _delete('/api/v1/bookmarks/$id');

  // ── INDIAN KANOON ─────────────────────────────────────────────────────────
  Future<List<dynamic>> ikSearch(String q,
      {int page = 0, String doctype = 'judgments'}) async {
    final d = await _get('/api/v1/ik/search',
        params: {
          'q': q,
          'page': page.toString(),
          'doctype': doctype,
        });
    return d is List ? d : (d['docs'] ?? d['items'] ?? []);
  }

  Future<Map<String, dynamic>> ikGetDoc(String docId) async =>
      (await _get('/api/v1/ik/doc/$docId')) as Map<String, dynamic>;

  Future<Map<String, dynamic>> ikGetMetadata(String docId) async =>
      (await _get('/api/v1/ik/metadata/$docId')) as Map<String, dynamic>;

  // ── GOV DATA ──────────────────────────────────────────────────────────────
  Future<dynamic> getGovPendency({String? state}) async =>
      await _get('/api/v1/gov/pendency',
          params: {if (state != null) 'state': state});

  Future<dynamic> getGovInfrastructure({String? state}) async =>
      await _get('/api/v1/gov/infrastructure',
          params: {if (state != null) 'state': state});

  Future<dynamic> getGovDisposal({String? year}) async =>
      await _get('/api/v1/gov/disposal',
          params: {if (year != null) 'year': year});
}
