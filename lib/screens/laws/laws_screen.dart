import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/shimmer_box.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_widget.dart';

class LawsScreen extends StatefulWidget {
  const LawsScreen({super.key});

  @override
  State<LawsScreen> createState() => _LawsScreenState();
}

class _LawsScreenState extends State<LawsScreen> {
  final List<String> _categories = [
    'All', 'Criminal', 'Civil', 'Constitutional', 'Tax',
    'Cybercrime', 'Environmental', 'Labor', 'Corporate', 'Family',
  ];
  String _selected = 'All';
  bool _loading = true;
  List<dynamic> _laws = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final laws = _selected == 'All'
          ? await ApiService().getLaws()
          : await ApiService().getLawsByCategory(_selected.toLowerCase());
      setState(() { _laws = laws; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        backgroundColor: AppColors.pageBg,
        surfaceTintColor: Colors.transparent,
        title: Text('Legal Framework', style: GoogleFonts.outfit(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.pageBg,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final c = _categories[i];
                  final sel = c == _selected;
                  return InkWell(
                    onTap: () {
                      setState(() => _selected = c);
                      _load();
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: sel ? AppColors.secondary : AppColors.cardBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: sel ? AppColors.secondary : AppColors.border, width: 1.5),
                        boxShadow: sel ? [BoxShadow(color: AppColors.secondary.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 4))] : null,
                      ),
                      child: Center(
                        child: Text(
                          c,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: sel ? FontWeight.w700 : FontWeight.w600,
                            color: sel ? AppColors.primary : AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const ShimmerList(count: 6)
                : _error != null
                    ? AppErrorWidget(message: _error!, onRetry: _load)
                    : _laws.isEmpty
                        ? const EmptyState(
                            icon: Icons.gavel_rounded,
                            title: 'No laws found',
                            subtitle: 'Try a different category',
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _laws.length,
                            itemBuilder: (_, i) => _buildLawCard(_laws[i]),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildLawCard(Map<String, dynamic> law) {
    final severity = (law['severity'] as num?)?.toDouble() ?? 0;
    final category = law['category']?.toString() ?? '';

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: AppColors.accentLight, borderRadius: BorderRadius.circular(6)),
              child: Text(law['law_id']?.toString() ?? law['id']?.toString() ?? 'LAW',
                  style: GoogleFonts.robotoMono(
                      fontSize: 10,
                      fontWeight: FontWeight.w700, color: AppColors.accent)),
            ),
            const SizedBox(width: 8),
            if (category.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: AppColors.infoLight, borderRadius: BorderRadius.circular(6)),
                child: Text(category,
                    style: GoogleFonts.inter(
                        fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.info)),
              ),
          ]),
          const SizedBox(height: 8),
          Text(law['law_name'] ?? law['name'] ?? '',
              style: Theme.of(context).textTheme.titleSmall),
          if (law['description'] != null) ...[
            const SizedBox(height: 4),
            Text(law['description'].toString(),
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
          if (severity > 0) ...[
            const SizedBox(height: 10),
            Row(children: [
              Text('Severity ${severity.toInt()}/10',
                  style: GoogleFonts.inter(fontSize: 11, color: AppColors.secondaryText)),
              const SizedBox(width: 8),
              Expanded(
                child: LinearProgressIndicator(
                  value: (severity / 10).clamp(0.0, 1.0),
                  color: severity >= 7
                      ? AppColors.danger
                      : severity >= 4
                          ? AppColors.warning
                          : AppColors.success,
                  backgroundColor: AppColors.border,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ]),
          ],
        ]),
      ),
    );
  }
}
