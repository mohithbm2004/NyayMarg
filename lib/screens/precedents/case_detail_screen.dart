import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/app_toast.dart';
import '../../api/precedents_api.dart';
import '../../api/bookmarks_api.dart';

class CaseDetailScreen extends StatefulWidget {
  final String caseId;
  final bool isIk;

  const CaseDetailScreen({super.key, required this.caseId, required this.isIk});

  @override
  State<CaseDetailScreen> createState() => _CaseDetailScreenState();
}

class _CaseDetailScreenState extends State<CaseDetailScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _caseData;
  Map<String, dynamic>? _ikMetadata;
  Map<String, dynamic>? _ikDoc;
  List<dynamic> _similarCases = [];

  @override
  void initState() {
    super.initState();
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    try {
      if (widget.isIk) {
        final res = await Future.wait([
          IkApi.getDoc(widget.caseId),
          IkApi.getMetadata(widget.caseId),
        ]);
        _ikDoc = res[0];
        _ikMetadata = res[1];
        _caseData = {
          'case_title': _ikDoc?['title'] ?? 'IK Document',
          'court_name': 'Indian Kanoon Archive',
          'status': 'Archived',
        };
      } else {
        _caseData = await CasesApi.getCase(widget.caseId);
        _similarCases = await SimilarApi.searchSimilar(widget.caseId);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _bookmark() {
    BookmarksApi.addBookmark({
      'item_type': 'case',
      'item_data': {'id': widget.caseId, 'title': _caseData?['case_title'] ?? 'Case'}
    });
    AppToast.show('Saved to bookmarks');
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(backgroundColor: AppColors.pageBg, body: Center(child: CircularProgressIndicator(color: AppColors.accent)));
    }

    final title = _caseData?['case_title'] ?? 'Case Details';
    
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        title: const Text('Case Details', style: TextStyle(color: AppColors.primaryText)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: AppColors.primaryText),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _bookmark,
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.bookmark_border, color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              StatusBadge(status: _caseData?['status'] ?? 'Unknown'),
            ],
          ),
          const SizedBox(height: 24),
          
          _buildExpansionTile('Case Info', _buildCaseInfo()),
          if (widget.isIk && _ikMetadata != null)
            _buildExpansionTile('Legal Acts Cited', _buildActsCited()),
          _buildExpansionTile('Hearing History', const Text('History records unmapped in this view.')),
          if (widget.isIk && _ikDoc?['text'] != null)
            _buildExpansionTile('Full Judgment Text', _buildFullText(_ikDoc!['text'])),
          if (!widget.isIk && _similarCases.isNotEmpty)
            _buildExpansionTile('Similar Cases', _buildSimilarCases()),
        ],
      ),
    );
  }

  Widget _buildExpansionTile(String title, Widget content) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ExpansionTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryText)),
        collapsedIconColor: AppColors.accent,
        iconColor: AppColors.accent,
        childrenPadding: const EdgeInsets.all(16),
        children: [content],
      ),
    );
  }

  Widget _buildCaseInfo() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _infoRow('Court', _caseData?['court_name']),
        _infoRow('Case Type', _caseData?['case_type']),
        _infoRow('Filing Date', _caseData?['filing_date']),
      ],
    );
  }

  Widget _infoRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13))),
          Expanded(child: Text(value?.toString() ?? '--', style: const TextStyle(color: AppColors.primaryText, fontSize: 13, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildActsCited() {
    final acts = _ikMetadata?['acts'] as List?;
    if (acts == null || acts.isEmpty) return const Text('No explicit acts cited.');
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: acts.map((a) => Chip(
        backgroundColor: AppColors.accentLight,
        side: BorderSide.none,
        label: Text(a.toString(), style: const TextStyle(fontSize: 12, color: AppColors.accent)),
      )).toList(),
    );
  }

  Widget _buildFullText(String content) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 400),
      child: SingleChildScrollView(
        child: SelectableText(content, style: const TextStyle(fontSize: 13, height: 1.5)),
      ),
    );
  }

  Widget _buildSimilarCases() {
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _similarCases.length,
        itemBuilder: (ctx, i) {
          final c = _similarCases[i];
          return Container(
            width: 240,
            margin: const EdgeInsets.only(right: 12),
            child: AppCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c['case_title'] ?? 'Case', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const Spacer(),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text(c['case_type'] ?? '', style: const TextStyle(color: AppColors.secondaryText, fontSize: 11)),
                    Text('${(c['similarity'] * 100).toStringAsFixed(1)}% match', style: const TextStyle(color: AppColors.success, fontSize: 11, fontWeight: FontWeight.bold)),
                  ])
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
