import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../core/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/shimmer_box.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/error_widget.dart';

class CourtDetailScreen extends StatefulWidget {
  final String courtId;
  const CourtDetailScreen({super.key, required this.courtId});

  @override
  State<CourtDetailScreen> createState() => _CourtDetailScreenState();
}

class _CourtDetailScreenState extends State<CourtDetailScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  bool _loading = true;
  Map<String, dynamic>? _court;
  List<dynamic> _judges = [];
  List<dynamic> _cases  = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = await Future.wait([
        ApiService().getCourt(widget.courtId),
        ApiService().getCourtJudges(widget.courtId),
        ApiService().getCourtCases(widget.courtId),
      ]);
      setState(() {
        _court  = results[0] as Map<String, dynamic>;
        _judges = results[1] as List;
        _cases  = ((results[2] as Map<String, dynamic>)['items'] as List? ?? []);
        
        // Sort judges to find the best judge
        _sortJudges();
        
        _loading = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  void _sortJudges() {
    if (_judges.isEmpty) return;
    
    _judges.sort((a, b) {
      final ratingA = (a['rating_score'] as num?)?.toDouble() ?? 0.0;
      final ratingB = (b['rating_score'] as num?)?.toDouble() ?? 0.0;
      if (ratingA != ratingB) return ratingB.compareTo(ratingA); // Descending rating
      
      final reversalA = (a['reversal_rate'] as num?)?.toDouble() ?? 100.0;
      final reversalB = (b['reversal_rate'] as num?)?.toDouble() ?? 100.0;
      if (reversalA != reversalB) return reversalA.compareTo(reversalB); // Ascending reversal
      
      final timeA = (a['avg_judgment_time_days'] as num?)?.toDouble() ?? 9999.0;
      final timeB = (b['avg_judgment_time_days'] as num?)?.toDouble() ?? 9999.0;
      return timeA.compareTo(timeB); // Ascending time
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        backgroundColor: AppColors.pageBg,
        surfaceTintColor: Colors.transparent,
        title: Text(_court?['court_name'] ?? 'Court Insights',
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.textPrimary,
          unselectedLabelColor: AppColors.textMuted,
          labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13),
          unselectedLabelStyle: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 13),
          tabs: const [Tab(text: 'OVERVIEW'), Tab(text: 'RECENT CASES')],
        ),
      ),
      body: _loading
          ? const ShimmerList(count: 5)
          : _error != null
              ? AppErrorWidget(message: _error!, onRetry: _load)
              : TabBarView(
                  controller: _tabCtrl,
                  children: [_buildOverview(), _buildCasesList()],
                ),
    );
  }

  Widget _buildOverview() {
    final c = _court!;
    final risk = c['risk_category']?.toString() ?? '';
    final infraScore = (c['infrastructure_score'] as num?)?.toDouble() ?? 0;
    final digitLevel = (c['digitisation_level'] ?? c['digitization_level'] as num?)?.toDouble() ?? 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(c['court_name'] ?? '',
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              if (risk.isNotEmpty) StatusBadge(status: risk),
            ]),
            const SizedBox(height: 8),
            Text('${c['city'] ?? ''}, ${c['state'] ?? ''}',
                style: Theme.of(context).textTheme.bodyMedium),
            if (c['court_type'] != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    color: AppColors.infoLight, borderRadius: BorderRadius.circular(8)),
                child: Text(c['court_type'].toString(),
                    style: GoogleFonts.inter(
                        fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.info)),
              ),
            ],
          ]),
        ),
        const SizedBox(height: 24),
        _sectionTitle('Performance Metrics'),
        GridView.count(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2, childAspectRatio: 1.8,
          crossAxisSpacing: 12, mainAxisSpacing: 12,
          children: [
            _metricCell('Monthly Filing', '${c['monthly_filing_rate'] ?? '--'}', Icons.input),
            _metricCell('Monthly Disposal', '${c['monthly_disposal_rate'] ?? '--'}', Icons.check_circle_outline),
            _metricCell('Avg Disposal Time', '${c['avg_disposal_time_days'] ?? c['avg_disposal_days']?.toStringAsFixed(0) ?? '--'} d', Icons.timer),
            _metricCell('Utilization Rate', '${c['utilization_rate'] ?? '--'}%', Icons.trending_up),
            _metricCell('Backlog Rate', '${c['backlog_rate'] ?? '--'}', Icons.inventory),
            _metricCell('Pending Cases', '${c['pending_cases'] ?? '--'}', Icons.folder_open),
          ],
        ),
        const SizedBox(height: 24),
        _sectionTitle('Infrastructure & Digitization'),
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Infrastructure Score', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            LinearPercentIndicator(
              lineHeight: 12,
              percent: (infraScore / 10).clamp(0.0, 1.0),
              backgroundColor: AppColors.border,
              progressColor: AppColors.accent,
              barRadius: const Radius.circular(6),
              padding: EdgeInsets.zero,
              trailing: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text('${infraScore.toStringAsFixed(1)} / 10',
                    style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(height: 16),
            Text('Digitization Level', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            LinearPercentIndicator(
              lineHeight: 12,
              percent: digitLevel.clamp(0.0, 1.0),
              backgroundColor: AppColors.border,
              progressColor: digitLevel > 0.7 ? AppColors.success : AppColors.warning,
              barRadius: const Radius.circular(6),
              padding: EdgeInsets.zero,
              trailing: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text('${(digitLevel * 100).toStringAsFixed(0)}%',
                    style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 24),
        _sectionTitle('Judges Insight (${_judges.length})'),
        ..._judges.asMap().entries.map((entry) {
          int index = entry.key;
          dynamic j = entry.value;
          bool isTopJudge = index == 0 && _judges.length > 1; // Assuming sorted by best
          
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: AppColors.accent,
                            foregroundColor: Colors.white,
                            radius: 16,
                            child: Icon(Icons.gavel, size: 16),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(j['judge_name'] ?? j['name'] ?? 'Judge',
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                              if (j['specialization'] != null)
                                Text(j['specialization'].toString(),
                                    style: GoogleFonts.inter(fontSize: 11, color: AppColors.secondaryText)),
                            ],
                          ),
                        ],
                      ),
                      if (isTopJudge)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.amber),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 12),
                              const SizedBox(width: 4),
                              Text("Top Judge", style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.amber.shade800)),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildJudgeStat('Rating', '${j['rating_score'] ?? '--'} ⭐', isTopJudge ? Colors.amber.shade700 : AppColors.primaryText),
                      _buildJudgeStat('Experience', '${j['experience_years'] ?? '--'} yrs', AppColors.primaryText),
                      _buildJudgeStat('Bias Index', '${j['bias_index'] ?? '--'}', AppColors.primaryText),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Avg Judgment Time:', style: GoogleFonts.inter(fontSize: 12, color: AppColors.secondaryText)),
                      Text('${j['avg_judgment_time_days'] ?? '--'} days', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Reversal Rate:', style: GoogleFonts.inter(fontSize: 12, color: AppColors.secondaryText)),
                      Text('${j['reversal_rate'] ?? '--'}%', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCasesList() {
    if (_cases.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_off, size: 48, color: AppColors.border.withValues(alpha: 0.8)),
            const SizedBox(height: 16),
            const Text('No recent cases found', style: TextStyle(color: AppColors.secondaryText)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _cases.length,
      itemBuilder: (_, i) {
        final c = _cases[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(c['case_number'] ?? c['id'] ?? 'Case',
                      style: GoogleFonts.robotoMono(
                          fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.accent)),
                  StatusBadge(status: c['status'] ?? 'Unknown'),
                ],
              ),
              if (c['case_title'] != null) ...[
                const SizedBox(height: 8),
                Text(c['case_title'].toString(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.gavel, size: 14, color: AppColors.secondaryText),
                  const SizedBox(width: 6),
                  Text(c['case_type'] ?? 'Unknown Type',
                      style: GoogleFonts.inter(fontSize: 12, color: AppColors.secondaryText)),
                ],
              ),
            ]),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, top: 8),
      child: Text(title,
          style: GoogleFonts.inter(
              fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.primaryText)),
    );
  }

  Widget _metricCell(String label, String value, IconData icon) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: AppColors.accent),
              const SizedBox(width: 6),
              Expanded(child: Text(label, style: GoogleFonts.inter(fontSize: 11, color: AppColors.secondaryText), maxLines: 1, overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 8),
          Text(value,
              style: GoogleFonts.inter(
                  fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primaryText)),
        ],
      ),
    );
  }

  Widget _buildJudgeStat(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(value, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.bold, color: valueColor)),
        const SizedBox(height: 2),
        Text(label, style: GoogleFonts.inter(fontSize: 10, color: AppColors.secondaryText)),
      ],
    );
  }
}
