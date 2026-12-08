import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/shimmer_box.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_widget.dart';
import '../../widgets/status_badge.dart';

class SimilarCasesScreen extends StatefulWidget {
  final String? initialQuery;
  const SimilarCasesScreen({super.key, this.initialQuery});

  @override
  State<SimilarCasesScreen> createState() => _SimilarCasesScreenState();
}

class _SimilarCasesScreenState extends State<SimilarCasesScreen> {
  final _queryCtrl = TextEditingController();
  String _courtFilter = 'All';
  final String _outcomeFilter = 'All';
  double _topN = 5;

  bool _loading = false;
  bool _searched = false;
  List<dynamic> _results = [];
  String? _error;

  final List<String> _courtFilters = ['All', 'District Court', 'High Court', 'Supreme Court'];


  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null) {
      _queryCtrl.text = widget.initialQuery!;
      WidgetsBinding.instance.addPostFrameCallback((_) => _search());
    }
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_queryCtrl.text.trim().isEmpty) return;
    setState(() { _loading = true; _error = null; _searched = true; });
    try {
      final results = await ApiService().searchSimilar(
        _queryCtrl.text.trim(),
        topN: _topN.toInt(),
        courtFilter: _courtFilter == 'All' ? null : _courtFilter,
        outcomeFilter: _outcomeFilter == 'All' ? null : _outcomeFilter,
      );
      setState(() { _results = results; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(title: const Text('Find Legal Precedents')),
      body: Column(
        children: [
          Container(
            color: AppColors.cardBg,
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              TextField(
                controller: _queryCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Describe your case scenario...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 10),
              Row(children: [
                Text('Top N: ${_topN.toInt()}',
                    style: GoogleFonts.inter(fontSize: 12, color: AppColors.secondaryText)),
                Expanded(
                  child: Slider(
                    value: _topN, min: 3, max: 15, divisions: 12,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => _topN = v),
                  ),
                ),
              ]),
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _courtFilters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 6),
                  itemBuilder: (_, i) {
                    final f = _courtFilters[i];
                    final sel = f == _courtFilter;
                    return FilterChip(
                      label: Text(f),
                      selected: sel,
                      onSelected: (_) => setState(() => _courtFilter = f),
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      labelStyle: GoogleFonts.inter(
                          fontSize: 11,
                          color: sel ? AppColors.secondary : AppColors.textPrimary),
                      side: BorderSide(color: sel ? AppColors.primary : AppColors.border),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.search_rounded),
                  label: const Text('Search Precedents'),
                  onPressed: _search,
                ),
              ),
            ]),
          ),

          Expanded(
            child: _loading
                ? const ShimmerList(count: 5)
                : _error != null
                    ? AppErrorWidget(message: _error!, onRetry: _search)
                    : !_searched
                        ? const EmptyState(
                            icon: Icons.library_books_rounded,
                            title: 'Search Legal Precedents',
                            subtitle:
                                'Describe your case to find similar past judgments using AI similarity search.',
                          )
                        : _results.isEmpty
                            ? const EmptyState(
                                icon: Icons.search_off_rounded,
                                title: 'No similar cases found',
                                subtitle: 'Try a different description or broader keywords.',
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(16),
                                itemCount: _results.length,
                                itemBuilder: (_, i) => _buildResultCard(_results[i], i),
                              ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(dynamic item, int idx) {
    final score = ((item['similarity_score'] ?? item['score'] ?? 0) as num).toDouble();
    final outcome = item['status'] ?? item['predicted_outcome'] ?? '';
    final caseId = item['case_id'] ?? item['id'] ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text(
                caseId.toString(),
                style: GoogleFonts.robotoMono(
                    fontSize: 11, color: AppColors.primary),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('${(score * 100).toStringAsFixed(0)}% match',
                  style: GoogleFonts.inter(
                      fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.secondary)),
            ),
          ]),
          const SizedBox(height: 6),
          if (item['case_title'] != null)
            Text(item['case_title'].toString(),
                style: Theme.of(context).textTheme.bodyMedium,
                maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: score.clamp(0.0, 1.0),
            color: AppColors.primary,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
          const SizedBox(height: 8),
          Row(children: [
            if (item['court_name'] != null) ...[
              const Icon(Icons.account_balance_rounded,
                  size: 12, color: AppColors.secondaryText),
              const SizedBox(width: 4),
              Text(item['court_name'].toString(),
                  style: GoogleFonts.inter(fontSize: 11, color: AppColors.secondaryText)),
              const SizedBox(width: 12),
            ],
            if (outcome.isNotEmpty) StatusBadge(status: outcome),
          ]),
        ]),
      ),
    );
  }
}
