// ─────────────────────────────────────────────
//  NyayMarg – Judge & Case Model Classes
// ─────────────────────────────────────────────

// ── Judge Models ──────────────────────────────────────────────────────────────

class JudgeListResponse {
  final List<Judge> items;
  final int total;
  final int page;
  final int pageSize;
  final int totalPages;

  JudgeListResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    required this.totalPages,
  });

  factory JudgeListResponse.fromJson(Map<String, dynamic> json) =>
      JudgeListResponse(
        items: (json['items'] as List).map((e) => Judge.fromJson(e)).toList(),
        total: json['total'],
        page: json['page'],
        pageSize: json['page_size'],
        totalPages: json['total_pages'],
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
  final int? rank;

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
    this.rank,
  });

  factory Judge.fromJson(Map<String, dynamic> json) => Judge(
        judgeId: json['judge_id'] ?? '',
        judgeName: json['judge_name'] ?? '',
        courtId: json['court_id'] ?? '',
        courtName: json['court_name'] ?? '',
        state: json['state'] ?? '',
        specialization: json['specialization'] ?? '',
        experienceYears: (json['experience_years'] ?? 0).toInt(),
        casesHandled: (json['cases_handled'] ?? 0).toInt(),
        avgJudgmentTimeDays: (json['avg_judgment_time_days'] ?? 0).toInt(),
        reversalRate: (json['reversal_rate'] ?? 0).toDouble(),
        biasIndex: (json['bias_index'] ?? 0).toDouble(),
        ratingScore: (json['rating_score'] ?? 0).toDouble(),
        rank: json['rank'],
      );
}

class BiasAnalysis {
  final double mean;
  final double median;
  final double min;
  final double max;
  final int highBiasCount;

  BiasAnalysis({
    required this.mean,
    required this.median,
    required this.min,
    required this.max,
    required this.highBiasCount,
  });

  factory BiasAnalysis.fromJson(Map<String, dynamic> json) => BiasAnalysis(
        mean: (json['mean'] ?? 0).toDouble(),
        median: (json['median'] ?? 0).toDouble(),
        min: (json['min'] ?? 0).toDouble(),
        max: (json['max'] ?? 0).toDouble(),
        highBiasCount: (json['high_bias_count'] ?? 0).toInt(),
      );
}

class PerformanceStats {
  final double avgReversalRate;
  final double avgJudgmentTimeDays;
  final double topReversalRate;
  final int lowestAvgJudgmentDays;

  PerformanceStats({
    required this.avgReversalRate,
    required this.avgJudgmentTimeDays,
    required this.topReversalRate,
    required this.lowestAvgJudgmentDays,
  });

  factory PerformanceStats.fromJson(Map<String, dynamic> json) =>
      PerformanceStats(
        avgReversalRate: (json['avg_reversal_rate'] ?? 0).toDouble(),
        avgJudgmentTimeDays: (json['avg_judgment_time_days'] ?? 0).toDouble(),
        topReversalRate: (json['top_reversal_rate'] ?? 0).toDouble(),
        lowestAvgJudgmentDays: (json['lowest_avg_judgment_days'] ?? 0).toInt(),
      );
}

// ── Case Models ───────────────────────────────────────────────────────────────

class CaseListResponse {
  final List<CourtCase> items;
  final int total;
  final int page;
  final int pageSize;
  final int? totalPages;
  final String? query;

  CaseListResponse({
    required this.items,
    required this.total,
    required this.page,
    required this.pageSize,
    this.totalPages,
    this.query,
  });

  factory CaseListResponse.fromJson(Map<String, dynamic> json) =>
      CaseListResponse(
        items: (json['items'] as List).map((e) => CourtCase.fromJson(e)).toList(),
        total: json['total'],
        page: json['page'],
        pageSize: json['page_size'],
        totalPages: json['total_pages'],
        query: json['query'],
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
        caseId: json['case_id'] ?? '',
        caseTitle: json['case_title'] ?? '',
        caseNumber: json['case_number'] ?? '',
        courtId: json['court_id'] ?? '',
        courtName: json['court_name'] ?? '',
        state: json['state'] ?? '',
        judgeId: json['judge_id'] ?? '',
        caseType: json['case_type'] ?? '',
        status: json['status'] ?? '',
        filingDate: json['filing_date'] ?? '',
        hearingCount: (json['hearing_count'] ?? 0).toInt(),
        complexityScore: (json['complexity_score'] ?? 0).toDouble(),
        caseValueLakhs: (json['case_value_lakhs'] ?? 0).toDouble(),
        daysPending: (json['days_pending'] ?? 0).toInt(),
        publicInterestTag:
            json['public_interest_tag'] ?? json['public_interest'] ?? false,
        lawId: json['law_id'] ?? '',
        outcome: json['outcome'],
      );
}

class CaseSummary {
  final int total;
  final Map<String, dynamic> byStatus;
  final Map<String, dynamic> byType;
  final Map<String, dynamic> byState;

  CaseSummary({
    required this.total,
    required this.byStatus,
    required this.byType,
    required this.byState,
  });

  factory CaseSummary.fromJson(Map<String, dynamic> json) => CaseSummary(
        total: json['total'] ?? 0,
        byStatus: Map<String, dynamic>.from(json['by_status'] ?? {}),
        byType: Map<String, dynamic>.from(json['by_type'] ?? {}),
        byState: Map<String, dynamic>.from(json['by_state'] ?? {}),
      );
}

class CasePendency {
  final Map<String, dynamic> distribution;
  final int avgDaysPending;

  CasePendency({
    required this.distribution,
    required this.avgDaysPending,
  });

  factory CasePendency.fromJson(Map<String, dynamic> json) => CasePendency(
        distribution: Map<String, dynamic>.from(json['distribution'] ?? {}),
        avgDaysPending: (json['avg_days_pending'] ?? 0).toInt(),
      );
}

class CreateCaseRequest {
  final String caseTitle;
  final String caseNumber;
  final String courtId;
  final String judgeId;
  final String caseType;
  final String status;
  final String filingDate;
  final int hearingCount;
  final double complexityScore;
  final double caseValueLakhs;
  final int daysPending;
  final bool publicInterest;
  final String lawId;
  final String judgmentText;

  CreateCaseRequest({
    required this.caseTitle,
    required this.caseNumber,
    required this.courtId,
    required this.judgeId,
    required this.caseType,
    required this.status,
    required this.filingDate,
    required this.hearingCount,
    required this.complexityScore,
    required this.caseValueLakhs,
    required this.daysPending,
    required this.publicInterest,
    required this.lawId,
    required this.judgmentText,
  });

  Map<String, dynamic> toJson() => {
        'case_title': caseTitle,
        'case_number': caseNumber,
        'court_id': courtId,
        'judge_id': judgeId,
        'case_type': caseType,
        'status': status,
        'filing_date': filingDate,
        'hearing_count': hearingCount,
        'complexity_score': complexityScore,
        'case_value_lakhs': caseValueLakhs,
        'days_pending': daysPending,
        'public_interest': publicInterest,
        'law_id': lawId,
        'judgment_text': judgmentText,
      };
}
