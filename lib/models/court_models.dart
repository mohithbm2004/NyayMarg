// ─────────────────────────────────────────────
//  NyayMarg – Court Model Classes
// ─────────────────────────────────────────────

int _toInt(dynamic val, [int defaultValue = 0]) {
  if (val == null) return defaultValue;
  if (val is num) return val.toInt();
  if (val is String) return int.tryParse(val) ?? defaultValue;
  return defaultValue;
}

double _toDouble(dynamic val, [double defaultValue = 0.0]) {
  if (val == null) return defaultValue;
  if (val is num) return val.toDouble();
  if (val is String) return double.tryParse(val) ?? defaultValue;
  return defaultValue;
}

String _toString(dynamic val, [String defaultValue = '']) {
  if (val == null) return defaultValue;
  return val.toString();
}

class CourtListResponse {
  final List<Court> items;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;

  CourtListResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
  });

  factory CourtListResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['courts'] ?? [];
    final itemsList = (rawItems is List)
        ? rawItems
            .map((e) => e is Map<String, dynamic>
                ? Court.fromJson(e)
                : Court.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <Court>[];

    final t = _toInt(json['total'], itemsList.length);
    final p = _toInt(json['page'], 1);
    final ps = _toInt(json['page_size'], 20);
    final calculatedPages = (t / (ps > 0 ? ps : 1)).ceil();
    final tp = _toInt(json['total_pages'], calculatedPages > 0 ? calculatedPages : 1);

    return CourtListResponse(
      items: itemsList,
      total: t,
      page: p,
      pageSize: ps,
      totalPages: tp > 0 ? tp : 1,
    );
  }
}

class Court {
  final String courtId;
  final String courtName;
  final String city;
  final String state;
  final String courtType;
  final int judgeStrength;
  final int pendingCases;
  final int monthlyFilingRate;
  final int monthlyDisposalRate;
  final int avgDisposalTimeDays;
  final double infrastructureScore;
  final double digitizationLevel;
  final double backlogRate;
  final double utilizationRate;
  final double efficiencyScore;
  final double backlogRiskScore;
  final String riskCategory;

  Court({
    required this.courtId,
    required this.courtName,
    required this.city,
    required this.state,
    required this.courtType,
    required this.judgeStrength,
    required this.pendingCases,
    required this.monthlyFilingRate,
    required this.monthlyDisposalRate,
    required this.avgDisposalTimeDays,
    required this.infrastructureScore,
    required this.digitizationLevel,
    required this.backlogRate,
    required this.utilizationRate,
    required this.efficiencyScore,
    required this.backlogRiskScore,
    required this.riskCategory,
  });

  factory Court.fromJson(Map<String, dynamic> json) => Court(
        courtId: _toString(json['court_id']),
        courtName: _toString(json['court_name']),
        city: _toString(json['city']),
        state: _toString(json['state']),
        courtType: _toString(json['court_type']),
        judgeStrength: _toInt(json['judge_strength']),
        pendingCases: _toInt(json['pending_cases']),
        monthlyFilingRate: _toInt(json['monthly_filing_rate']),
        monthlyDisposalRate: _toInt(json['monthly_disposal_rate']),
        avgDisposalTimeDays: _toInt(json['avg_disposal_time_days']),
        infrastructureScore: _toDouble(json['infrastructure_score']),
        digitizationLevel: _toDouble(json['digitization_level']),
        backlogRate: _toDouble(json['backlog_rate']),
        utilizationRate: _toDouble(json['utilization_rate']),
        efficiencyScore: _toDouble(json['efficiency_score']),
        backlogRiskScore: _toDouble(json['backlog_risk_score']),
        riskCategory: _toString(json['risk_category'], 'Low Risk'),
      );
}

class CourtSummary {
  final int totalCourts;
  final Map<String, dynamic> byRiskCategory;
  final Map<String, dynamic> byState;
  final Map<String, dynamic> byCourtType;

  CourtSummary({
    required this.totalCourts,
    required this.byRiskCategory,
    required this.byState,
    required this.byCourtType,
  });

  factory CourtSummary.fromJson(Map<String, dynamic> json) => CourtSummary(
        totalCourts: _toInt(json['total_courts']),
        byRiskCategory: json['by_risk_category'] is Map
            ? Map<String, dynamic>.from(json['by_risk_category'])
            : {},
        byState: json['by_state'] is Map
            ? Map<String, dynamic>.from(json['by_state'])
            : {},
        byCourtType: json['by_court_type'] is Map
            ? Map<String, dynamic>.from(json['by_court_type'])
            : {},
      );
}

class RiskMapEntry {
  final String courtId;
  final String courtName;
  final String city;
  final String state;
  final String courtType;
  final double backlogRiskScore;
  final String riskCategory;
  final int pendingCases;

  RiskMapEntry({
    required this.courtId,
    required this.courtName,
    required this.city,
    required this.state,
    required this.courtType,
    required this.backlogRiskScore,
    required this.riskCategory,
    required this.pendingCases,
  });

  factory RiskMapEntry.fromJson(Map<String, dynamic> json) => RiskMapEntry(
        courtId: _toString(json['court_id']),
        courtName: _toString(json['court_name']),
        city: _toString(json['city']),
        state: _toString(json['state']),
        courtType: _toString(json['court_type']),
        backlogRiskScore: _toDouble(json['backlog_risk_score']),
        riskCategory: _toString(json['risk_category'], 'Low Risk'),
        pendingCases: _toInt(json['pending_cases']),
      );
}

class Judge {
  final String judgeId;
  final String judgeName;
  final String courtId;
  final String courtName;
  final String state;
  final String specialization;
  final int experienceYears;
  final int casesHandled;
  final int avgJudgmentTimeDays;
  final double reversalRate;
  final double biasIndex;
  final double ratingScore;

  Judge({
    required this.judgeId,
    required this.judgeName,
    required this.courtId,
    required this.courtName,
    required this.state,
    required this.specialization,
    required this.experienceYears,
    required this.casesHandled,
    required this.avgJudgmentTimeDays,
    required this.reversalRate,
    required this.biasIndex,
    required this.ratingScore,
  });

  factory Judge.fromJson(Map<String, dynamic> json) => Judge(
        judgeId: _toString(json['judge_id']),
        judgeName: _toString(json['judge_name']),
        courtId: _toString(json['court_id']),
        courtName: _toString(json['court_name']),
        state: _toString(json['state']),
        specialization: _toString(json['specialization']),
        experienceYears: _toInt(json['experience_years']),
        casesHandled: _toInt(json['cases_handled']),
        avgJudgmentTimeDays: _toInt(json['avg_judgment_time_days']),
        reversalRate: _toDouble(json['reversal_rate']),
        biasIndex: _toDouble(json['bias_index']),
        ratingScore: _toDouble(json['rating_score']),
      );
}

class CourtCase {
  final String caseId;
  final String caseTitle;
  final String caseNumber;
  final String courtId;
  final String courtName;
  final String state;
  final String judgeId;
  final String caseType;
  final String status;
  final String filingDate;
  final int hearingCount;
  final double complexityScore;
  final double caseValueLakhs;
  final int daysPending;
  final bool publicInterestTag;
  final String lawId;
  final int? outcome;

  CourtCase({
    required this.caseId,
    required this.caseTitle,
    required this.caseNumber,
    required this.courtId,
    required this.courtName,
    required this.state,
    required this.judgeId,
    required this.caseType,
    required this.status,
    required this.filingDate,
    required this.hearingCount,
    required this.complexityScore,
    required this.caseValueLakhs,
    required this.daysPending,
    required this.publicInterestTag,
    required this.lawId,
    this.outcome,
  });

  factory CourtCase.fromJson(Map<String, dynamic> json) => CourtCase(
        caseId: _toString(json['case_id']),
        caseTitle: _toString(json['case_title']),
        caseNumber: _toString(json['case_number']),
        courtId: _toString(json['court_id']),
        courtName: _toString(json['court_name']),
        state: _toString(json['state']),
        judgeId: _toString(json['judge_id']),
        caseType: _toString(json['case_type']),
        status: _toString(json['status']),
        filingDate: _toString(json['filing_date']),
        hearingCount: _toInt(json['hearing_count']),
        complexityScore: _toDouble(json['complexity_score']),
        caseValueLakhs: _toDouble(json['case_value_lakhs']),
        daysPending: _toInt(json['days_pending']),
        publicInterestTag: json['public_interest_tag'] == true || json['public_interest'] == true,
        lawId: _toString(json['law_id']),
        outcome: json['outcome'] != null ? _toInt(json['outcome']) : null,
      );
}

class CourtCasesResponse {
  final List<CourtCase> items;
  final int total;
  final int page;
  final int pageSize;

  CourtCasesResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
  });

  factory CourtCasesResponse.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] ?? json['cases'] ?? [];
    final itemsList = (rawItems is List)
        ? rawItems
            .map((e) => e is Map<String, dynamic>
                ? CourtCase.fromJson(e)
                : CourtCase.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList()
        : <CourtCase>[];

    final t = _toInt(json['total'], itemsList.length);
    final p = _toInt(json['page'], 1);
    final ps = _toInt(json['page_size'], 20);

    return CourtCasesResponse(
      items: itemsList,
      total: t,
      page: p,
      pageSize: ps,
    );
  }
}

class RiskPrediction {
  final String riskLabel;
  final double riskProbability;
  final double riskScore;
  final List<Map<String, dynamic>> contributingFactors;

  RiskPrediction({
    required this.riskLabel,
    required this.riskProbability,
    required this.riskScore,
    required this.contributingFactors,
  });

  factory RiskPrediction.fromJson(Map<String, dynamic> json) {
    final rawFactors = json['contributing_factors'];
    List<Map<String, dynamic>> factors = [];
    if (rawFactors is List) {
      factors = rawFactors
          .map((e) => e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{})
          .toList();
    } else if (rawFactors is Map) {
      factors = [Map<String, dynamic>.from(rawFactors)];
    }

    return RiskPrediction(
      riskLabel: _toString(json['risk_label'], 'Moderate Risk'),
      riskProbability: _toDouble(json['risk_probability']),
      riskScore: _toDouble(json['risk_score']),
      contributingFactors: factors,
    );
  }
}
