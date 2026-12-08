import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/state_models.dart';
import '../../models/court_models.dart';
import '../../providers/courts_provider.dart';
import '../../widgets/shared_widgets.dart';
import '../../theme/app_theme.dart';

class CourtsScreen extends StatelessWidget {
  const CourtsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CourtsProvider(),
      child: const _CourtsScreenBody(),
    );
  }
}

class _CourtsScreenBody extends StatelessWidget {
  const _CourtsScreenBody();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: _buildAppBar(context),
      body: ListView(
        padding: const EdgeInsets.only(top: 16, bottom: 40),
        children: AnimateList(
          interval: 100.ms,
          effects: [FadeEffect(duration: 500.ms), SlideEffect(begin: const Offset(0, 0.05), end: Offset.zero, duration: 500.ms)],
          children: const [
            _CourtListSection(),
            _CourtSummarySection(),
            _RiskMapSection(),
            _CourtDetailSection(),
            _CourtJudgesSection(),
            _CourtCasesSection(),
            _RiskPredictorSection(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.pageBg,
      elevation: 0,
      centerTitle: false,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Court Intelligence',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              )),
          Text('Unified Legal Backlog Repository',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.textSecondary,
                letterSpacing: 0.3,
              )),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.hub_rounded, size: 14, color: AppColors.primary),
              const SizedBox(width: 8),
              Text('Live Data',
                  style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
    );
  }
}


// ══════════════════════════════════════════════════════════════════════════════
//  Section 1 – List Courts
// ══════════════════════════════════════════════════════════════════════════════
class _CourtListSection extends StatefulWidget {
  const _CourtListSection();

  @override
  State<_CourtListSection> createState() => _CourtListSectionState();
}

class _CourtListSectionState extends State<_CourtListSection> {
  String? _selectedState;
  String? _selectedCourtType;
  String? _selectedRisk;

  static const List<String> _states = [
    'Karnataka',
    'Delhi',
    'Maharashtra',
    'Tamil Nadu',
    'Uttar Pradesh',
    'Gujarat',
    'Rajasthan',
    'Punjab',
    'Kerala',
    'West Bengal',
    'Telangana',
    'Madhya Pradesh',
    'Bihar',
    'Odisha',
    'Haryana',
    'Assam',
    'Chhattisgarh',
    'Jharkhand',
  ];

  static const List<String> _courtTypes = [
    'District Court',
    'High Court',
    'Sessions Court',
    'Supreme Court',
  ];

  static const List<String> _riskOptions = [
    'Low risk',
    'Moderate risk',
    'High risk',
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourtsProvider>();
    final section = provider.courtList;
    final isLoading = section.state == SectionState.loading;

    return SectionCard(
      title: 'Browse Courts',
      subtitle: 'Filter by state, type, and risk level',
      icon: Icons.account_balance_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filters
          Row(
            children: [
              Expanded(
                child: NyayDropdown(
                  value: _selectedState ?? '',
                  label: 'State',
                  items: _states,
                  onChanged: (v) => setState(() => _selectedState = v),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NyayDropdown(
                  value: _selectedCourtType ?? '',
                  label: 'Court Type',
                  items: _courtTypes,
                  onChanged: (v) => setState(() => _selectedCourtType = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          NyayDropdown(
            value: _selectedRisk ?? '',
            label: 'Risk Level',
            items: _riskOptions,
            onChanged: (v) => setState(() => _selectedRisk = v),
          ),
          const SizedBox(height: 14),
          FetchButton(
            label: 'Fetch Courts',
            icon: Icons.search_rounded,
            loading: isLoading,
            onPressed: () => context.read<CourtsProvider>().fetchCourtList(
                  state: _selectedState,
                  courtType: _selectedCourtType,
                  risk: _selectedRisk,
                ),
          ),
          const SizedBox(height: 16),
          ResultStateWrapper(
            state: section.state,
            errorMessage: section.errorMessage,
            onSuccess: () => _CourtListResult(data: section.data!),
          ),
        ],
      ),
    );
  }
}

class _CourtListResult extends StatelessWidget {
  final CourtListResponse data;
  const _CourtListResult({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text('No courts found for the selected filters.',
              style: NyayTypography.caption),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.info_outline,
                size: 14, color: Color(0xFF888888)),
            const SizedBox(width: 6),
            Text(
                '${data.total} court(s) found  ·  Page ${data.page} of ${data.totalPages}',
                style: NyayTypography.caption),
          ],
        ),
        const SizedBox(height: 10),
        ...data.items.asMap().entries.map((entry) {
          final idx = entry.key;
          final court = entry.value;
          return _CourtListTile(
              court: court, isLast: idx == data.items.length - 1);
        }),
      ],
    );
  }
}

class _CourtListTile extends StatelessWidget {
  final Court court;
  final bool isLast;
  const _CourtListTile({required this.court, required this.isLast});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8D44D).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.account_balance,
                    size: 18, color: Color(0xFFE8D44D)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(court.courtName,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                    const SizedBox(height: 3),
                    Text('${court.city}, ${court.state}  ·  ${court.courtType}',
                        style: NyayTypography.caption),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        RiskBadge(riskCategory: court.riskCategory),
                        _MiniChip(
                            label: '${court.pendingCases} pending',
                            icon: Icons.pending_actions),
                        _MiniChip(
                            label: '${court.judgeStrength} judges',
                            icon: Icons.person),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          const Divider(height: 1, thickness: 1, color: AppColors.border),
      ],
    );
  }
}

class _MiniChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _MiniChip({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: NyayColors.slateLight),
          const SizedBox(width: 4),
          Text(label,
              style:
                  const TextStyle(fontSize: 11, color: Color(0xFF888888))),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  Section 2 – Court Summary
// ══════════════════════════════════════════════════════════════════════════════
class _CourtSummarySection extends StatelessWidget {
  const _CourtSummarySection();

  @override
  Widget build(BuildContext context) {
    final section = context.watch<CourtsProvider>().courtSummary;
    final isLoading = section.state == SectionState.loading;

    return SectionCard(
      title: 'National Summary',
      subtitle: 'Aggregate statistics across all courts',
      icon: Icons.bar_chart_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FetchButton(
            label: 'Load Summary',
            icon: Icons.analytics_rounded,
            loading: isLoading,
            onPressed: () => context.read<CourtsProvider>().fetchCourtSummary(),
          ),
          const SizedBox(height: 16),
          ResultStateWrapper(
            state: section.state,
            errorMessage: section.errorMessage,
            onSuccess: () => _CourtSummaryResult(data: section.data!),
          ),
        ],
      ),
    );
  }
}

class _CourtSummaryResult extends StatelessWidget {
  final CourtSummary data;
  const _CourtSummaryResult({required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [NyayColors.navy, NyayColors.navyLight],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              children: [
                Text(
                  '${data.totalCourts}',
                  style: GoogleFonts.outfit(
                      fontSize: 40,
                      fontWeight: FontWeight.w700,
                      color: Colors.white),
                ),
                const Text('Total Courts',
                    style: TextStyle(
                        fontSize: 12, color: Colors.white60, letterSpacing: 1)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _SubSection(
            title: 'BY RISK CATEGORY',
            mapData: data.byRiskCategory,
            isRisk: true),
        const SizedBox(height: 12),
        _SubSection(title: 'BY COURT TYPE', mapData: data.byCourtType),
        const SizedBox(height: 12),
        _SubSection(title: 'BY STATE', mapData: data.byState, compact: true),
      ],
    );
  }
}

class _SubSection extends StatelessWidget {
  final String title;
  final Map<String, dynamic> mapData;
  final bool isRisk;
  final bool compact;

  const _SubSection({
    required this.title,
    required this.mapData,
    this.isRisk = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: NyayTypography.label),
        const SizedBox(height: 8),
        if (compact)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: mapData.entries.map((e) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: NyayColors.surface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: NyayColors.border),
                ),
                child: Text(
                  '${e.key}  ${e.value}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFFBBBBBB)),
                ),
              );
            }).toList(),
          )
        else
          ...mapData.entries.map((e) => _BarRow(
                label: e.key,
                value: (e.value as num).toInt(),
                maxValue: mapData.values
                    .map((v) => (v as num).toInt())
                    .reduce((a, b) => a > b ? a : b),
                isRisk: isRisk,
              )),
      ],
    );
  }
}

class _BarRow extends StatelessWidget {
  final String label;
  final int value;
  final int maxValue;
  final bool isRisk;

  const _BarRow({
    required this.label,
    required this.value,
    required this.maxValue,
    this.isRisk = false,
  });

  Color _barColor() {
    if (!isRisk) return NyayColors.navy;
    final l = label.toLowerCase();
    if (l.contains('high')) return NyayColors.highRisk;
    if (l.contains('moderate')) return NyayColors.modRisk;
    return NyayColors.lowRisk;
  }

  @override
  Widget build(BuildContext context) {
    final fraction = maxValue > 0 ? value / maxValue : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: NyayTypography.bodySmall),
              Text('$value',
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: NyayColors.navy)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 6,
              backgroundColor: NyayColors.surface,
              valueColor: AlwaysStoppedAnimation<Color>(_barColor()),
            ),
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  Section 3 – Risk Map
// ══════════════════════════════════════════════════════════════════════════════
class _RiskMapSection extends StatefulWidget {
  const _RiskMapSection();

  @override
  State<_RiskMapSection> createState() => _RiskMapSectionState();
}

class _RiskMapSectionState extends State<_RiskMapSection> {
  String _filterRisk = '';

  static const List<String> _riskFilters = [
    '',
    'Low Risk',
    'Moderate Risk',
    'High Risk'
  ];

  @override
  Widget build(BuildContext context) {
    final section = context.watch<CourtsProvider>().riskMap;
    final isLoading = section.state == SectionState.loading;

    return SectionCard(
      title: 'National Risk Map',
      subtitle: 'Backlog risk scores across all 120 courts',
      icon: Icons.map_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FetchButton(
            label: 'Load Risk Map',
            icon: Icons.warning_amber_rounded,
            loading: isLoading,
            onPressed: () => context.read<CourtsProvider>().fetchRiskMap(),
          ),
          const SizedBox(height: 16),
          ResultStateWrapper(
            state: section.state,
            errorMessage: section.errorMessage,
            onSuccess: () => _RiskMapResult(
              data: section.data!,
              filterRisk: _filterRisk,
              onFilterChanged: (v) => setState(() => _filterRisk = v),
              riskFilters: _riskFilters,
            ),
          ),
        ],
      ),
    );
  }
}

class _RiskMapResult extends StatelessWidget {
  final List<RiskMapEntry> data;
  final String filterRisk;
  final ValueChanged<String> onFilterChanged;
  final List<String> riskFilters;

  const _RiskMapResult({
    required this.data,
    required this.filterRisk,
    required this.onFilterChanged,
    required this.riskFilters,
  });

  @override
  Widget build(BuildContext context) {
    final filtered = filterRisk.isEmpty
        ? data
        : data.where((e) => e.riskCategory == filterRisk).toList();

    // Sort by risk score descending
    filtered.sort((a, b) => b.backlogRiskScore.compareTo(a.backlogRiskScore));

    final highCount = data.where((e) => e.riskCategory == 'High Risk').length;
    final modCount =
        data.where((e) => e.riskCategory == 'Moderate Risk').length;
    final lowCount = data.where((e) => e.riskCategory == 'Low Risk').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary pills
        Row(
          children: [
            _RiskCountPill(
                label: 'High',
                count: highCount,
                color: NyayColors.highRisk,
                bg: NyayColors.highRiskBg),
            const SizedBox(width: 8),
            _RiskCountPill(
                label: 'Moderate',
                count: modCount,
                color: NyayColors.modRisk,
                bg: NyayColors.modRiskBg),
            const SizedBox(width: 8),
            _RiskCountPill(
                label: 'Low',
                count: lowCount,
                color: NyayColors.lowRisk,
                bg: NyayColors.lowRiskBg),
          ],
        ),
        const SizedBox(height: 12),
        // Filter row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: riskFilters.map((f) {
              final isActive = filterRisk == f;
              return GestureDetector(
                onTap: () => onFilterChanged(f),
                child: Container(
                  margin: const EdgeInsets.only(right: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isActive ? NyayColors.navy : NyayColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: isActive ? const Color(0xFFE8D44D) : const Color(0xFF2E2E2E)),
                  ),
                  child: Text(
                    f.isEmpty ? 'All' : f,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isActive ? const Color(0xFF0F0F0F) : const Color(0xFF888888),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),
        Text('Showing ${filtered.length} courts, sorted by risk score',
            style: NyayTypography.caption),
        const SizedBox(height: 8),
        ...filtered.take(20).map((entry) => _RiskMapTile(entry: entry)),
        if (filtered.length > 20)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '+ ${filtered.length - 20} more courts not shown.',
              style: NyayTypography.caption,
            ),
          ),
      ],
    );
  }
}

class _RiskCountPill extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Color bg;
  const _RiskCountPill(
      {required this.label,
      required this.count,
      required this.color,
      required this.bg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Column(
        children: [
          Text('$count',
              style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: color)),
          Text(label,
              style: TextStyle(fontSize: 10, color: color, letterSpacing: 0.5)),
        ],
      ),
    );
  }
}

class _RiskMapTile extends StatelessWidget {
  final RiskMapEntry entry;
  const _RiskMapTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.courtName,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: NyayColors.navy)),
                Text('${entry.city}, ${entry.state}  ·  ${entry.courtType}',
                    style: NyayTypography.caption),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              RiskBadge(riskCategory: entry.riskCategory),
              const SizedBox(height: 3),
              Text(
                'Score: ${entry.backlogRiskScore.toStringAsFixed(3)}',
                style:
                    const TextStyle(fontSize: 11, color: NyayColors.slateLight),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  Section 4 – Court Detail
// ══════════════════════════════════════════════════════════════════════════════
class _CourtDetailSection extends StatefulWidget {
  const _CourtDetailSection();

  @override
  State<_CourtDetailSection> createState() => _CourtDetailSectionState();
}

class _CourtDetailSectionState extends State<_CourtDetailSection> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final section = context.watch<CourtsProvider>().courtDetail;
    final isLoading = section.state == SectionState.loading;

    return SectionCard(
      title: 'Court Profile',
      subtitle: 'Detailed metrics for a specific court ID',
      icon: Icons.domain_rounded,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NyayTextField(
              controller: _controller,
              label: 'Court ID',
              hint: 'e.g. COURT_015',
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Court ID is required'
                  : null,
            ),
            const SizedBox(height: 14),
            FetchButton(
              label: 'Fetch Court Profile',
              icon: Icons.manage_search_rounded,
              loading: isLoading,
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  context
                      .read<CourtsProvider>()
                      .fetchCourtDetail(_controller.text.trim());
                }
              },
            ),
            const SizedBox(height: 16),
            ResultStateWrapper(
              state: section.state,
              errorMessage: section.errorMessage,
              onSuccess: () => _CourtDetailResult(court: section.data!),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourtDetailResult extends StatelessWidget {
  final Court court;
  const _CourtDetailResult({required this.court});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(court.courtName,
                      style: const TextStyle(
                          fontFamily: 'Outfit',
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: NyayColors.navy)),
                  const SizedBox(height: 4),
                  Text('${court.city}, ${court.state}',
                      style: NyayTypography.bodySmall),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _MiniChip(label: court.courtType, icon: Icons.business),
                      const SizedBox(width: 6),
                      RiskBadge(riskCategory: court.riskCategory),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF222222),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2E2E2E)),
              ),
              child: Text(
                court.courtId,
                style: const TextStyle(
                    fontSize: 12,
                    fontFamily: 'Courier',
                    color: Color(0xFF888888)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Stat grid
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.1,
          children: [
            StatCard(
                label: 'Judge Strength',
                value: '${court.judgeStrength}',
                color: NyayColors.navy),
            StatCard(
                label: 'Pending Cases',
                value: _formatNum(court.pendingCases),
                color: court.pendingCases > 30000
                    ? NyayColors.highRisk
                    : NyayColors.navy),
            StatCard(
                label: 'Monthly Filing',
                value: '${court.monthlyFilingRate}',
                color: NyayColors.navy),
            StatCard(
                label: 'Monthly Disposal',
                value: '${court.monthlyDisposalRate}',
                color: NyayColors.lowRisk),
          ],
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: NyayColors.divider),
        const SizedBox(height: 12),
        KVRow(
            label: 'Avg Disposal Time',
            value: '${court.avgDisposalTimeDays} days'),
        KVRow(
            label: 'Infrastructure',
            value: '${court.infrastructureScore.toStringAsFixed(2)} / 10'),
        KVRow(
            label: 'Digitization Level',
            value: '${(court.digitizationLevel * 100).toStringAsFixed(0)}%'),
        KVRow(
            label: 'Backlog Rate',
            value: '${court.backlogRate.toStringAsFixed(2)}%'),
        KVRow(
            label: 'Efficiency Score',
            value: court.efficiencyScore.toStringAsFixed(4)),
        KVRow(
            label: 'Risk Score',
            value: court.backlogRiskScore.toStringAsFixed(4),
            last: true),
      ],
    );
  }

  String _formatNum(int n) {
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(1)}K';
    }
    return '$n';
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  Section 5 – Court Judges
// ══════════════════════════════════════════════════════════════════════════════
class _CourtJudgesSection extends StatefulWidget {
  const _CourtJudgesSection();

  @override
  State<_CourtJudgesSection> createState() => _CourtJudgesSectionState();
}

class _CourtJudgesSectionState extends State<_CourtJudgesSection> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final section = context.watch<CourtsProvider>().courtJudges;
    final isLoading = section.state == SectionState.loading;

    return SectionCard(
      title: 'Judicial Panel',
      subtitle: 'Judges assigned to a court with performance metrics',
      icon: Icons.person_search_rounded,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NyayTextField(
              controller: _controller,
              label: 'Court ID',
              hint: 'e.g. COURT_025',
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Court ID is required'
                  : null,
            ),
            const SizedBox(height: 14),
            FetchButton(
              label: 'Fetch Judges',
              icon: Icons.gavel_rounded,
              loading: isLoading,
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  context
                      .read<CourtsProvider>()
                      .fetchCourtJudges(_controller.text.trim());
                }
              },
            ),
            const SizedBox(height: 16),
            ResultStateWrapper(
              state: section.state,
              errorMessage: section.errorMessage,
              onSuccess: () {
                final judges = section.data!;
                if (judges.isEmpty) {
                  return Text('No judges found for this court.',
                      style: NyayTypography.caption);
                }
                return Column(
                  children: judges
                      .asMap()
                      .entries
                      .map((e) => _JudgeTile(
                          judge: e.value, isLast: e.key == judges.length - 1))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _JudgeTile extends StatelessWidget {
  final Judge judge;
  final bool isLast;
  const _JudgeTile({required this.judge, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final ratingColor = judge.ratingScore >= 7
        ? NyayColors.lowRisk
        : judge.ratingScore >= 5
            ? NyayColors.modRisk
            : NyayColors.highRisk;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: NyayColors.navy.withValues(alpha: 0.1),
                    child: Text(
                      judge.judgeName.split(' ').last[0],
                      style: const TextStyle(
                          color: NyayColors.navy,
                          fontWeight: FontWeight.w700,
                          fontSize: 16),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(judge.judgeName,
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                        Text(
                            '${judge.specialization}  ·  ${judge.experienceYears} yrs exp.',
                            style: NyayTypography.caption),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: ratingColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_rounded, size: 14, color: ratingColor),
                        const SizedBox(width: 3),
                        Text(
                          judge.ratingScore.toStringAsFixed(2),
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: ratingColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                      child: _JudgeStat(
                          label: 'Cases Handled',
                          value: '${judge.casesHandled}')),
                  Expanded(
                      child: _JudgeStat(
                          label: 'Avg Judgment',
                          value: '${judge.avgJudgmentTimeDays}d')),
                  Expanded(
                      child: _JudgeStat(
                          label: 'Reversal Rate',
                          value:
                              '${(judge.reversalRate * 100).toStringAsFixed(1)}%')),
                  Expanded(
                      child: _JudgeStat(
                          label: 'Bias Index',
                          value: judge.biasIndex.toStringAsFixed(3),
                          alert: judge.biasIndex > 0.7)),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: NyayColors.surface,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: NyayColors.border),
                ),
                child: Text(judge.judgeId,
                    style: const TextStyle(
                        fontSize: 11,
                        fontFamily: 'Courier',
                        color: NyayColors.slateLight)),
              ),
            ],
          ),
        ),
        if (!isLast)
          const Divider(height: 1, thickness: 1, color: AppColors.border),
      ],
    );
  }
}

class _JudgeStat extends StatelessWidget {
  final String label;
  final String value;
  final bool alert;
  const _JudgeStat(
      {required this.label, required this.value, this.alert = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: NyayTypography.label),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: alert ? NyayColors.highRisk : NyayColors.navy,
          ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  Section 6 – Court Cases
// ══════════════════════════════════════════════════════════════════════════════
class _CourtCasesSection extends StatefulWidget {
  const _CourtCasesSection();

  @override
  State<_CourtCasesSection> createState() => _CourtCasesSectionState();
}

class _CourtCasesSectionState extends State<_CourtCasesSection> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final section = context.watch<CourtsProvider>().courtCases;
    final isLoading = section.state == SectionState.loading;

    return SectionCard(
      title: 'Case Register',
      subtitle: 'Active and historical cases for a court',
      icon: Icons.folder_open_rounded,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NyayTextField(
              controller: _controller,
              label: 'Court ID',
              hint: 'e.g. COURT_023',
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Court ID is required'
                  : null,
            ),
            const SizedBox(height: 14),
            FetchButton(
              label: 'Fetch Cases',
              icon: Icons.folder_open_rounded,
              loading: isLoading,
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  context
                      .read<CourtsProvider>()
                      .fetchCourtCases(_controller.text.trim());
                }
              },
            ),
            const SizedBox(height: 16),
            ResultStateWrapper(
              state: section.state,
              errorMessage: section.errorMessage,
              onSuccess: () => _CourtCasesResult(data: section.data!),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourtCasesResult extends StatelessWidget {
  final CourtCasesResponse data;
  const _CourtCasesResult({required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.items.isEmpty) {
      return Text('No cases found.', style: NyayTypography.caption);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('${data.total} total cases  ·  Page ${data.page}',
                style: NyayTypography.caption),
          ],
        ),
        const SizedBox(height: 10),
        ...data.items.asMap().entries.map((e) => _CaseTile(
            courtCase: e.value, isLast: e.key == data.items.length - 1)),
      ],
    );
  }
}

class _CaseTile extends StatelessWidget {
  final CourtCase courtCase;
  final bool isLast;
  const _CaseTile({required this.courtCase, required this.isLast});

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'decided':
        return NyayColors.lowRisk;
      case 'pending':
        return NyayColors.modRisk;
      case 'transferred':
        return const Color(0xFF888888);
      case 'adjourned':
        return NyayColors.highRisk;
      default:
        return NyayColors.slate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(courtCase.status);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(courtCase.caseTitle,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white)),
                        const SizedBox(height: 3),
                        Text(courtCase.caseNumber,
                            style: const TextStyle(
                                fontSize: 11,
                                fontFamily: 'Courier',
                                color: Color(0xFF888888))),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      courtCase.status,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: statusColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  _MiniChip(label: courtCase.caseType, icon: Icons.category),
                  _MiniChip(
                      label: '${courtCase.daysPending}d pending',
                      icon: Icons.schedule),
                  _MiniChip(
                      label: '₹${courtCase.caseValueLakhs.toStringAsFixed(0)}L',
                      icon: Icons.currency_rupee),
                  _MiniChip(
                      label: '${courtCase.hearingCount} hearings',
                      icon: Icons.mic),
                  if (courtCase.publicInterestTag)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8D44D).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                        border:
                            Border.all(color: const Color(0xFFE8D44D).withValues(alpha: 0.4)),
                      ),
                      child: const Text('PIL',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFE8D44D))),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Text('Filed: ${courtCase.filingDate}',
                      style: NyayTypography.caption),
                  const SizedBox(width: 12),
                  Text('Law: ${courtCase.lawId}',
                      style: NyayTypography.caption),
                  if (courtCase.outcome != null) ...[
                    const SizedBox(width: 12),
                    Text(
                      courtCase.outcome == 1
                          ? '✓ Favourable'
                          : '✗ Unfavourable',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: courtCase.outcome == 1
                              ? NyayColors.lowRisk
                              : NyayColors.highRisk),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (!isLast)
          const Divider(height: 1, thickness: 1, color: AppColors.border),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  Section 7 – Risk Predictor
// ══════════════════════════════════════════════════════════════════════════════
class _RiskPredictorSection extends StatefulWidget {
  const _RiskPredictorSection();

  @override
  State<_RiskPredictorSection> createState() => _RiskPredictorSectionState();
}

class _RiskPredictorSectionState extends State<_RiskPredictorSection> {
  final _formKey = GlobalKey<FormState>();
  final _judgeStrength = TextEditingController(text: '10');
  final _pendingCases = TextEditingController(text: '10000');
  final _monthlyFiling = TextEditingController(text: '20');
  final _monthlyDisposal = TextEditingController(text: '10');
  final _avgDisposal = TextEditingController(text: '50');
  final _infra = TextEditingController(text: '7.5');
  final _digitization = TextEditingController(text: '0.75');

  @override
  void dispose() {
    for (final c in [
      _judgeStrength,
      _pendingCases,
      _monthlyFiling,
      _monthlyDisposal,
      _avgDisposal,
      _infra,
      _digitization
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validateNum(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (double.tryParse(v.trim()) == null) return 'Must be a number';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final section = context.watch<CourtsProvider>().riskPrediction;
    final isLoading = section.state == SectionState.loading;

    return SectionCard(
      title: 'Backlog Risk Predictor',
      subtitle: 'ML-based risk assessment for hypothetical court parameters',
      icon: Icons.psychology_rounded,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ML notice
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFE8D44D).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE8D44D).withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, size: 15, color: Color(0xFFE8D44D)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Uses an ML model on the server. If the model is not loaded, a 503 error will be returned.',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: NyayTextField(
                    controller: _judgeStrength,
                    label: 'Judge Strength',
                    keyboardType: TextInputType.number,
                    validator: _validateNum,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: NyayTextField(
                    controller: _pendingCases,
                    label: 'Pending Cases',
                    keyboardType: TextInputType.number,
                    validator: _validateNum,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: NyayTextField(
                    controller: _monthlyFiling,
                    label: 'Monthly Filing Rate',
                    keyboardType: TextInputType.number,
                    validator: _validateNum,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: NyayTextField(
                    controller: _monthlyDisposal,
                    label: 'Monthly Disposal Rate',
                    keyboardType: TextInputType.number,
                    validator: _validateNum,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            NyayTextField(
              controller: _avgDisposal,
              label: 'Avg Disposal Time (days)',
              keyboardType: TextInputType.number,
              validator: _validateNum,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: NyayTextField(
                    controller: _infra,
                    label: 'Infrastructure Score (0–10)',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: _validateNum,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: NyayTextField(
                    controller: _digitization,
                    label: 'Digitization Level (0–1)',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: _validateNum,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FetchButton(
              label: 'Run Risk Analysis',
              icon: Icons.bolt_rounded,
              loading: isLoading,
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  context.read<CourtsProvider>().predictRisk(
                        judgeStrength: int.parse(_judgeStrength.text.trim()),
                        pendingCases: int.parse(_pendingCases.text.trim()),
                        monthlyFilingRate:
                            int.parse(_monthlyFiling.text.trim()),
                        monthlyDisposalRate:
                            int.parse(_monthlyDisposal.text.trim()),
                        avgDisposalTimeDays:
                            int.parse(_avgDisposal.text.trim()),
                        infrastructureScore: double.parse(_infra.text.trim()),
                        digitizationLevel:
                            double.parse(_digitization.text.trim()),
                      );
                }
              },
            ),
            const SizedBox(height: 16),
            ResultStateWrapper(
              state: section.state,
              errorMessage: section.errorMessage,
              onSuccess: () => _RiskPredictionResult(prediction: section.data!),
            ),
          ],
        ),
      ),
    );
  }
}

class _RiskPredictionResult extends StatelessWidget {
  final RiskPrediction prediction;
  const _RiskPredictionResult({required this.prediction});

  @override
  Widget build(BuildContext context) {
    final color = prediction.riskLabel.toLowerCase().contains('high')
        ? NyayColors.highRisk
        : prediction.riskLabel.toLowerCase().contains('moderate')
            ? NyayColors.modRisk
            : NyayColors.lowRisk;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Risk verdict
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              Text(
                prediction.riskLabel,
                style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: color),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ScorePill(
                      label: 'Risk Score',
                      value: prediction.riskScore.toStringAsFixed(4),
                      color: color),
                  const SizedBox(width: 12),
                  _ScorePill(
                      label: 'Probability',
                      value:
                          '${(prediction.riskProbability * 100).toStringAsFixed(1)}%',
                      color: color),
                ],
              ),
            ],
          ),
        ),
        if (prediction.contributingFactors.isNotEmpty) ...[
          const SizedBox(height: 8),
          ...prediction.contributingFactors.map((factor) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(Icons.arrow_right,
                      size: 16, color: NyayColors.slateLight),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      factor.entries
                          .map((e) => '${e.key}: ${e.value}')
                          .join('  ·  '),
                      style: NyayTypography.bodySmall,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _ScorePill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _ScorePill(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(label.toUpperCase(),
              style: const TextStyle(
                  fontSize: 10,
                  color: NyayColors.slateLight,
                  letterSpacing: 0.8)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: color,
                  fontFamily: 'Outfit')),
        ],
      ),
    );
  }
}
