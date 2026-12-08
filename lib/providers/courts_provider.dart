// ─────────────────────────────────────────────
//  NyayMarg – Courts State Management (Provider)
// ─────────────────────────────────────────────

import 'package:flutter/foundation.dart';
import '../core/state_models.dart';
import '../models/court_models.dart';
import '../services/courts_api_service.dart';

// SectionData and SectionState moved to core/state_models.dart

class CourtsProvider extends ChangeNotifier {
  final CourtsApiService _api = CourtsApiService();

  // ── Section States ──────────────────────────────────────────────────────────
  SectionData<CourtListResponse> courtList = const SectionData();
  SectionData<CourtSummary> courtSummary = const SectionData();
  SectionData<List<RiskMapEntry>> riskMap = const SectionData();
  SectionData<Court> courtDetail = const SectionData();
  SectionData<List<Judge>> courtJudges = const SectionData();
  SectionData<CourtCasesResponse> courtCases = const SectionData();
  SectionData<RiskPrediction> riskPrediction = const SectionData();

  // ── 1. Fetch Courts List ────────────────────────────────────────────────────
  Future<void> fetchCourtList({
    String? state,
    String? courtType,
    String? risk,
  }) async {
    courtList = const SectionData(state: SectionState.loading);
    notifyListeners();
    try {
      final result = await _api.listCourts(
        state: state,
        courtType: courtType,
        risk: risk,
      );
      courtList = SectionData(state: SectionState.success, data: result);
    } on ApiException catch (e) {
      courtList = SectionData(
          state: SectionState.error, errorMessage: e.message);
    } catch (e) {
      courtList = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
    }
    notifyListeners();
  }

  // ── 2. Fetch Court Summary ──────────────────────────────────────────────────
  Future<void> fetchCourtSummary() async {
    courtSummary = const SectionData(state: SectionState.loading);
    notifyListeners();
    try {
      final result = await _api.getCourtSummary();
      courtSummary = SectionData(state: SectionState.success, data: result);
    } on ApiException catch (e) {
      courtSummary = SectionData(
          state: SectionState.error, errorMessage: e.message);
    } catch (e) {
      courtSummary = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
    }
    notifyListeners();
  }

  // ── 3. Fetch Risk Map ───────────────────────────────────────────────────────
  Future<void> fetchRiskMap() async {
    riskMap = const SectionData(state: SectionState.loading);
    notifyListeners();
    try {
      final result = await _api.getRiskMap();
      riskMap = SectionData(state: SectionState.success, data: result);
    } on ApiException catch (e) {
      riskMap =
          SectionData(state: SectionState.error, errorMessage: e.message);
    } catch (e) {
      riskMap = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
    }
    notifyListeners();
  }

  // ── 4. Fetch Court Detail ───────────────────────────────────────────────────
  Future<void> fetchCourtDetail(String courtId) async {
    courtDetail = const SectionData(state: SectionState.loading);
    notifyListeners();
    try {
      final result = await _api.getCourtById(courtId);
      courtDetail = SectionData(state: SectionState.success, data: result);
    } on ApiException catch (e) {
      courtDetail = SectionData(
          state: SectionState.error, errorMessage: e.message);
    } catch (e) {
      courtDetail = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
    }
    notifyListeners();
  }

  // ── 5. Fetch Court Judges ───────────────────────────────────────────────────
  Future<void> fetchCourtJudges(String courtId) async {
    courtJudges = const SectionData(state: SectionState.loading);
    notifyListeners();
    try {
      final result = await _api.getCourtJudges(courtId);
      courtJudges = SectionData(state: SectionState.success, data: result);
    } on ApiException catch (e) {
      courtJudges = SectionData(
          state: SectionState.error, errorMessage: e.message);
    } catch (e) {
      courtJudges = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
    }
    notifyListeners();
  }

  // ── 6. Fetch Court Cases ────────────────────────────────────────────────────
  Future<void> fetchCourtCases(String courtId) async {
    courtCases = const SectionData(state: SectionState.loading);
    notifyListeners();
    try {
      final result = await _api.getCourtCases(courtId);
      courtCases = SectionData(state: SectionState.success, data: result);
    } on ApiException catch (e) {
      courtCases = SectionData(
          state: SectionState.error, errorMessage: e.message);
    } catch (e) {
      courtCases = const SectionData(
          state: SectionState.error,
          errorMessage: 'Network error. Check your connection.');
    }
    notifyListeners();
  }

  // ── 7. Predict Risk (Simulated Locally) ────────────────────────────────────
  Future<void> predictRisk({
    required int judgeStrength,
    required int pendingCases,
    required int monthlyFilingRate,
    required int monthlyDisposalRate,
    required int avgDisposalTimeDays,
    required double infrastructureScore,
    required double digitizationLevel,
  }) async {
    riskPrediction = const SectionData(state: SectionState.loading);
    notifyListeners();

    // Simulate network delay for UX
    await Future.delayed(const Duration(milliseconds: 1200));

    try {
      // ── LOCAL MATHEMATICAL FORMULA ──
      // Higher pending per judge = Higher risk
      double backlogFactor = pendingCases / (judgeStrength.clamp(1, 1000) * 1000);
      
      // Filing faster than disposal = Crisis
      double flowRatio = (monthlyFilingRate / (monthlyDisposalRate.clamp(1, 1000))) - 1.0;
      
      // Infrastructure & Digitization mitigate risk (Inverted)
      double techMitigation = ( infrastructureScore + digitizationLevel ) / 20.0; // max 1.0

      // Final Risk Score calculation (Scale 0-100)
      double baseScore = (backlogFactor * 40) + (flowRatio * 50) + (avgDisposalTimeDays / 10.0);
      double finalScore = (baseScore - (techMitigation * 15)).clamp(5.0, 98.5);

      String label;
      if (finalScore >= 75) {
        label = 'CRITICAL';
      } else if (finalScore >= 50) {
        label = 'HIGH';
      } else if (finalScore >= 25) {
        label = 'MEDIUM';
      } else {
        label = 'LOW';
      }

      final result = RiskPrediction(
        riskLabel: label,
        riskProbability: (finalScore / 100.0).clamp(0.01, 0.99),
        riskScore: finalScore,
        contributingFactors: [
          {'factor': 'Case Backlog Intensity', 'impact': (backlogFactor * 100).clamp(5, 40).toInt()},
          {'factor': 'Filing/Disposal Delta', 'impact': (flowRatio * 100).clamp(-20, 50).toInt()},
          {'factor': 'Infrastructure Tech Debt', 'impact': (10 - infrastructureScore).toInt() * 5},
          {'factor': 'Disposal Latency', 'impact': (avgDisposalTimeDays / 2).toInt().clamp(0, 30)},
        ],
      );

      riskPrediction = SectionData(state: SectionState.success, data: result);
    } catch (e) {
      riskPrediction = const SectionData(
          state: SectionState.error,
          errorMessage: 'Calculation error occurred.');
    }
    notifyListeners();
  }
}
