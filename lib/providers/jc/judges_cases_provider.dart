// ─────────────────────────────────────────────
//  NyayMarg – Judges & Cases Provider
// ─────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../../core/state_models.dart';
import '../../models/jc/judges_cases_models.dart';
import '../../services/jc/judges_cases_api_service.dart';

// ─────────────────────────────────────────────
//  Judges Provider
// ─────────────────────────────────────────────
class JudgesProvider extends ChangeNotifier {
  final JudgesCasesApiService _api = JudgesCasesApiService();

  SectionData<JudgeListResponse> judgeList = const SectionData();
  SectionData<List<Judge>> leaderboard = const SectionData();
  SectionData<Map<String, dynamic>> statsPanel = const SectionData();
  SectionData<Judge> judgeProfile = const SectionData();
  SectionData<CaseListResponse> judgeCases = const SectionData();

  /// 1. List Judges
  Future<void> fetchJudgeList({String? state, String? specialization}) async {
    judgeList = const SectionData(state: SectionState.loading);
    notifyListeners();
    try {
      final result = await _api.listJudges(
          state: state, specialization: specialization);
      judgeList = SectionData(state: SectionState.success, data: result);
    } on ApiException catch (e) {
      judgeList =
          SectionData(state: SectionState.error, errorMessage: e.message);
    } catch (_) {
      judgeList = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
    }
    notifyListeners();
  }

  /// 2 + 3 + 4. Load leaderboard + bias + performance in one tap
  Future<void> fetchStatsPanel({int topN = 10}) async {
    leaderboard = const SectionData(state: SectionState.loading);
    statsPanel = const SectionData(state: SectionState.loading);
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.getLeaderboard(topN: topN),
        _api.getBiasAnalysis(),
        _api.getPerformanceStats(),
      ]);
      leaderboard = SectionData(
          state: SectionState.success,
          data: results[0] as List<Judge>);
      statsPanel = SectionData(
          state: SectionState.success,
          data: {
            'bias': results[1] as BiasAnalysis,
            'performance': results[2] as PerformanceStats,
          });
    } on ApiException catch (e) {
      leaderboard =
          SectionData(state: SectionState.error, errorMessage: e.message);
      statsPanel =
          SectionData(state: SectionState.error, errorMessage: e.message);
    } catch (_) {
      leaderboard = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
      statsPanel = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
    }
    notifyListeners();
  }

  /// 5. Judge Profile
  Future<void> fetchJudgeProfile(String judgeId) async {
    judgeProfile = const SectionData(state: SectionState.loading);
    notifyListeners();
    try {
      final result = await _api.getJudgeById(judgeId);
      judgeProfile = SectionData(state: SectionState.success, data: result);
    } on ApiException catch (e) {
      judgeProfile =
          SectionData(state: SectionState.error, errorMessage: e.message);
    } catch (_) {
      judgeProfile = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
    }
    notifyListeners();
  }

  /// 6. Cases by Judge
  Future<void> fetchJudgeCases(String judgeId) async {
    judgeCases = const SectionData(state: SectionState.loading);
    notifyListeners();
    try {
      final result = await _api.getJudgeCases(judgeId);
      judgeCases = SectionData(state: SectionState.success, data: result);
    } on ApiException catch (e) {
      judgeCases =
          SectionData(state: SectionState.error, errorMessage: e.message);
    } catch (_) {
      judgeCases = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
    }
    notifyListeners();
  }
}

// ─────────────────────────────────────────────
//  Cases Provider
// ─────────────────────────────────────────────
class CasesProvider extends ChangeNotifier {
  final JudgesCasesApiService _api = JudgesCasesApiService();

  SectionData<Map<String, dynamic>> caseDashboard = const SectionData();
  SectionData<CaseListResponse> searchResults = const SectionData();
  SectionData<CourtCase> createdCase = const SectionData();

  /// 7 + 8. Summary + Pendency together
  Future<void> fetchCaseDashboard() async {
    caseDashboard = const SectionData(state: SectionState.loading);
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.getCaseSummary(),
        _api.getCasePendency(),
      ]);
      caseDashboard = SectionData(
          state: SectionState.success,
          data: {
            'summary': results[0] as CaseSummary,
            'pendency': results[1] as CasePendency,
          });
    } on ApiException catch (e) {
      caseDashboard =
          SectionData(state: SectionState.error, errorMessage: e.message);
    } catch (_) {
      caseDashboard = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
    }
    notifyListeners();
  }

  /// 9. Search cases
  Future<void> searchCases(String query) async {
    searchResults = const SectionData(state: SectionState.loading);
    notifyListeners();
    try {
      final result = await _api.searchCases(query);
      searchResults = SectionData(state: SectionState.success, data: result);
    } on ApiException catch (e) {
      searchResults =
          SectionData(state: SectionState.error, errorMessage: e.message);
    } catch (_) {
      searchResults = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
    }
    notifyListeners();
  }

  /// 10. Create case
  Future<void> createCase(CreateCaseRequest req) async {
    createdCase = const SectionData(state: SectionState.loading);
    notifyListeners();
    try {
      final result = await _api.createCase(req);
      createdCase = SectionData(state: SectionState.success, data: result);
    } on ApiException catch (e) {
      createdCase =
          SectionData(state: SectionState.error, errorMessage: e.message);
    } catch (_) {
      createdCase = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
    }
    notifyListeners();
  }

  void resetCreatedCase() {
    createdCase = const SectionData();
    notifyListeners();
  }
}
