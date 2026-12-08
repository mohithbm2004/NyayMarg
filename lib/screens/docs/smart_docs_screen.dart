import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/app_theme.dart';
import '../marketplace/marketplace_screen.dart';

class SmartDocsScreen extends StatefulWidget {
  const SmartDocsScreen({super.key});

  @override
  State<SmartDocsScreen> createState() => _SmartDocsScreenState();
}

class _SmartDocsScreenState extends State<SmartDocsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        title: Text('SMART DOCS', 
          style: GoogleFonts.outfit(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.textPrimary)),
        centerTitle: false,
        elevation: 0,
        backgroundColor: AppColors.pageBg,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.secondary,
          indicatorWeight: 3,
          labelColor: AppColors.textPrimary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(text: 'AI SUMMARIZER'),
            Tab(text: 'LEGAL MARKET'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _DocumentSummarizer(),
          MarketplaceScreen(),
        ],
      ),
    );
  }
}

class _DocumentSummarizer extends StatefulWidget {
  const _DocumentSummarizer();

  @override
  State<_DocumentSummarizer> createState() => _DocumentSummarizerState();
}

class _DocumentSummarizerState extends State<_DocumentSummarizer> {
  final _controller = TextEditingController();
  bool _analyzing = false;
  String? _summary;

  void _analyze() async {
    if (_controller.text.isEmpty) return;
    setState(() => _analyzing = true);
    // Simulate AI processing
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() {
        _analyzing = false;
        _summary = "This document outlines a complex legal dispute regarding contractual obligations. The primary parties remain in disagreement over the force majeure clause. Key risks include extended litigation and potential liquidated damages exceeding ₹50 Lakhs. Recommendation: Pursue early mediation.";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TRANSFORM DOCUMENTS INTO INSIGHTS', 
            style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.secondary, letterSpacing: 1.5)),
          const SizedBox(height: 12),
          Text('Analyze Drafts & Judgments', 
            style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 24),
          
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
            ),
            child: Column(
              children: [
                Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.inputBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.secondary.withValues(alpha: 0.3), style: BorderStyle.none),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.cloud_upload_outlined, size: 32, color: AppColors.secondary),
                          const SizedBox(height: 8),
                          Text('Upload PDF or Image', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textPrimary)),
                          Text('Maximum size: 10MB', style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('OR PASTE LEGAL TEXT', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                const SizedBox(height: 12),
                TextField(
                  controller: _controller,
                  maxLines: 8,
                  decoration: InputDecoration(
                    hintText: 'Enter contract clauses or case text here...',
                    hintStyle: GoogleFonts.inter(fontSize: 13, color: AppColors.textSecondary),
                    filled: true,
                    fillColor: AppColors.inputBg,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _analyzing ? null : _analyze,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: _analyzing 
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.auto_awesome, size: 18, color: AppColors.secondary),
                            const SizedBox(width: 10),
                            Text('Generate AI Summary', style: GoogleFonts.inter(fontWeight: FontWeight.w800)),
                          ],
                        ),
                  ),
                ),
              ],
            ),
          ),

          if (_summary != null) ...[
            const SizedBox(height: 32),
            Text('ANALYSIS RESULT', 
              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.secondary, letterSpacing: 1.5))
              .animate().fadeIn(),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.secondary.withValues(alpha: 0.1), AppColors.secondary.withValues(alpha: 0.05)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.secondary.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.description_rounded, color: AppColors.secondary, size: 20),
                      const SizedBox(width: 8),
                      Text('AI Insights', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(_summary!, 
                    style: GoogleFonts.inter(fontSize: 15, height: 1.6, color: AppColors.textPrimary)),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _MiniAction(icon: Icons.copy_rounded, label: 'Copy', onTap: () {}),
                      const SizedBox(width: 12),
                      _MiniAction(icon: Icons.share_rounded, label: 'Share', onTap: () {}),
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0),
          ],
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MiniAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: AppColors.textPrimary),
            const SizedBox(width: 6),
            Text(label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}
