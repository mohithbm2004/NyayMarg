import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/shimmer_box.dart';
import '../../api/precedents_api.dart';
import 'case_detail_screen.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class PrecedentsScreen extends StatefulWidget {
  const PrecedentsScreen({super.key});

  @override
  State<PrecedentsScreen> createState() => _PrecedentsScreenState();
}

class _PrecedentsScreenState extends State<PrecedentsScreen> {
  final _searchCtrl = TextEditingController();
  final List<String> _caseTypes = ['Criminal', 'Civil', 'Family', 'Property', 'Tax', 'Cybercrime', 'Environmental'];
  String? _activeFilter;

  bool _isSearching = true; // start true to fetch initial data
  bool _isImporting = false;
  List<dynamic> _mergedResults = [];

  final Map<String, String> _aiSummaries = {};
  final Map<String, bool> _loadingSummaries = {};

  @override
  void initState() {
    super.initState();
    _fetchDefault();
  }

  Future<void> _fetchDefault() async {
    setState(() => _isSearching = true);
    final cases = await CasesApi.getCases(caseType: _activeFilter);
    setState(() {
      _mergedResults = cases;
      _isSearching = false;
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) return _fetchDefault();
    setState(() {
      _isSearching = true;
      _activeFilter = null;
    });

    final results = await Future.wait([
      IkApi.search(query, doctype: 'judgments'),
      CasesApi.search(query),
    ]);

    setState(() {
      _mergedResults = [...results[0], ...results[1]];
      _isSearching = false;
    });
  }

  Future<void> _filterType(String type) async {
    setState(() {
      _activeFilter = (_activeFilter == type) ? null : type;
      _isSearching = true;
    });
    final cases = await CasesApi.getCases(caseType: _activeFilter);
    setState(() {
      _mergedResults = cases;
      _isSearching = false;
    });
  }

  Future<void> _importIk() async {
    setState(() => _isImporting = true);
    await IkApi.importIK(_searchCtrl.text, count: 10);
    setState(() => _isImporting = false);
    _performSearch(_searchCtrl.text);
  }

  Future<void> _generateAiSummary(dynamic item, String idKey) async {
    final caseTitle = item['case_title'] ?? item['title'] ?? 'Unknown Case';
    final caseType = item['case_type'] ?? 'General';
    final status = item['status'] ?? 'Unknown';
    final court = item['court_name'] ?? 'Unknown Court';
    final days = item['days_pending'] ?? item['duration_days'] ?? 0;
    final complex = item['complexity_score'] ?? 5.0;

    final prompt = '''Summarize this Indian legal case in exactly 3 sentences for a lawyer:
Case: $caseTitle
Type: $caseType, Status: $status
Court: $court, Days Pending: $days
Complexity: $complex/10

Sentence 1: What the case is about. Sentence 2: Current status and significance. Sentence 3: Key legal consideration or risk.''';

    setState(() => _loadingSummaries[idKey] = true);

    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: dotenv.env['GEMINI_API_KEY'] ?? '',
      );
      final response = await model.generateContent([Content.text(prompt)]);
      setState(() {
        _aiSummaries[idKey] = response.text ?? 'Failed to parse response.';
        _loadingSummaries[idKey] = false;
      });
    } catch (e) {
      setState(() {
        _aiSummaries[idKey] = 'AI Summary generation failed.';
        _loadingSummaries[idKey] = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        title: Text('Precedents Explorer', 
          style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        backgroundColor: AppColors.pageBg,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.filter_list, color: AppColors.primary), onPressed: () {}),
          IconButton(icon: const Icon(Icons.sort, color: AppColors.primary), onPressed: () {}),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.pageBg,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Search judgments, laws, case types...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                    filled: true,
                    fillColor: AppColors.inputBg,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
                  ),
                  onSubmitted: _performSearch,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _caseTypes.length,
                    separatorBuilder: (c, i) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final type = _caseTypes[index];
                      final isActive = _activeFilter == type;
                      return ActionChip(
                        label: Text(type, style: TextStyle(color: isActive ? AppColors.secondary : AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w500)),
                        backgroundColor: isActive ? AppColors.primary : AppColors.cardBg,
                        side: BorderSide(color: isActive ? AppColors.primary : AppColors.border),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                        onPressed: () => _filterType(type),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          if (_isImporting) const LinearProgressIndicator(color: AppColors.primary),
          Expanded(
            child: _isSearching 
                ? ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: 4,
                    itemBuilder: (c, i) => const Padding(padding: EdgeInsets.only(bottom: 12), child: ShimmerBox(width: double.infinity, height: 140)),
                  )
                : _mergedResults.isEmpty 
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _mergedResults.length,
                        itemBuilder: (context, index) => _buildCaseCard(_mergedResults[index]),
                      ),
          )
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.balance, size: 64, color: AppColors.primary),
          const SizedBox(height: 16),
          Text('No results found', style: GoogleFonts.outfit(fontSize: 18, color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Search Indian Kanoon archive manually.', style: TextStyle(color: AppColors.secondaryText)),
          const SizedBox(height: 24),
          if (_searchCtrl.text.isNotEmpty)
            ElevatedButton.icon(
              icon: const Icon(Icons.cloud_download),
              label: const Text('Import from Indian Kanoon'),
              onPressed: _isImporting ? null : _importIk,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.secondary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCaseCard(dynamic item) {
    // Handling IK vs Synthetic keys interchangeably
    final idKey = item['id']?.toString() ?? item['ik_doc_id']?.toString() ?? UniqueKey().toString();
    final isIk = item.containsKey('ik_doc_id');

    final title = item['case_title'] ?? item['title'] ?? 'Unknown Case';
    final court = item['court_name'] ?? 'Unknown Court';
    final caseNum = item['case_number'] ?? (isIk ? 'IK Document' : 'No#');
    final status = item['status'] ?? 'Decided';
    final type = item['case_type'] ?? 'General';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text('$caseNum • $court', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            Row(
              children: [
                StatusBadge(status: type),
                const SizedBox(width: 8),
                StatusBadge(status: status),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CaseDetailScreen(caseId: idKey, isIk: isIk))),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                    child: const Text('View Details', style: TextStyle(color: AppColors.primaryText, fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _generateAiSummary(item, idKey),
                    icon: const Icon(Icons.auto_awesome, color: AppColors.primary, size: 16),
                    label: const Text('AI Summary', style: TextStyle(color: AppColors.primary, fontSize: 13)),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primary), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                  ),
                ),
              ],
            ),
            if (_loadingSummaries[idKey] == true)
              const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator(color: AppColors.primary)),
            if (_aiSummaries[idKey] != null)
              Container(
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.inputBg, borderRadius: BorderRadius.circular(8)),
                child: Text(_aiSummaries[idKey]!, style: const TextStyle(fontSize: 13, color: AppColors.primaryText, height: 1.4)),
              )
          ],
        ),
      ),
    );
  }
}
