import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../notifications/notifications_screen.dart';
import '../precedents/precedents_screen.dart';
import '../profile/profile_screen.dart';
import '../similar/similar_cases_screen.dart';
import '../docs/smart_docs_screen.dart';
import '../predictor/predictor_screen.dart';
import '../../core/auth_service.dart';
import '../../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  final Function(int)? onTabChange;
  const DashboardScreen({super.key, this.onTabChange});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Timer _timer;
  late DateTime _currentTime;
  String _userName = 'User';

  static const Color kPrimary = AppColors.primary;
  static const Color kSecondary = AppColors.secondary;
  static const Color kBg = AppColors.pageBg;
  static const Color kSurface = AppColors.cardBg;
  static const Color kTextPrimary = AppColors.textPrimary;
  static const Color kTextSecondary = AppColors.textSecondary;
  static const Color kBorder = AppColors.border;

  @override
  void initState() {
    super.initState();
    _currentTime = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _currentTime = DateTime.now());
    });
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await AuthService().getUser();
    if (user != null && mounted) {
      setState(() {
        _userName = user['full_name'] ?? user['username'] ?? user['name'] ?? 'User';
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _getGreeting() {
    final h = _currentTime.hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _formatDate() => DateFormat('EEEE, d MMMM').format(_currentTime);

  void _push(Widget screen) => Navigator.push(
        context, MaterialPageRoute(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildTopHeader()),
            SliverToBoxAdapter(child: _buildGreetingBanner()),
            SliverToBoxAdapter(child: _buildSearchBar()),
            SliverToBoxAdapter(child: _buildSectionTitle('Primary Workflows')),
            SliverToBoxAdapter(child: _buildMainGrid()),
            SliverToBoxAdapter(child: _buildSectionTitle('AI Specializations')),
            SliverToBoxAdapter(child: _buildAIToolsStrip()),
            SliverToBoxAdapter(child: _buildExecutiveBanner()),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        ),
      ),
    );
  }

  // ─── TOP HEADER ───────────────────────────────────────────────────────────

  Widget _buildTopHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: kSecondary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                'N',
                style: TextStyle(
                  color: kPrimary,
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'NyayMarg',
            style: GoogleFonts.outfit(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: kTextPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => _push(const NotificationsScreen()),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: kSurface,
                shape: BoxShape.circle,
                border: Border.all(color: kBorder),
              ),
              child: const Icon(Icons.notifications_none_rounded, size: 18, color: kTextPrimary),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => _push(const ProfileScreen()),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: kPrimary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U',
                  style: GoogleFonts.inter(
                    color: kSecondary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  // ─── GREETING BANNER ──────────────────────────────────────────────────────

  Widget _buildGreetingBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_getGreeting()}, $_userName',
                  style: GoogleFonts.outfit(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.successBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.success.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'eCourts Live',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            _formatDate(),
            style: GoogleFonts.inter(
              fontSize: 12.5,
              color: kTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ─── SEARCH BAR ───────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      child: GestureDetector(
        onTap: () => _push(const SimilarCasesScreen()),
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: kSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kBorder),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: kSecondary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Search judgments, laws, case numbers...',
                  style: GoogleFonts.inter(
                    color: kTextSecondary,
                    fontSize: 13.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: kPrimary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'SEARCH',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: kSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── SECTION TITLE ────────────────────────────────────────────────────────

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Text(
        title,
        style: GoogleFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: kTextPrimary,
          letterSpacing: -0.2,
        ),
      ),
    );
  }

  // ─── MAIN WORKFLOW GRID ──────────────────────────────────────────────────

  Widget _buildMainGrid() {
    final tools = [
      _GridTool(
        title: 'Precedents Search',
        subtitle: 'Judgments & statutes',
        icon: Icons.gavel_rounded,
        onTap: () => _push(const PrecedentsScreen()),
      ),
      _GridTool(
        title: 'Court Intelligence',
        subtitle: 'eCourts live status',
        icon: Icons.account_balance_rounded,
        onTap: () => widget.onTabChange?.call(1),
      ),
      _GridTool(
        title: 'NyayMitra AI',
        subtitle: 'Plain language legal AI',
        icon: Icons.psychology_rounded,
        onTap: () => widget.onTabChange?.call(2),
      ),
      _GridTool(
        title: 'Court Analytics',
        subtitle: 'Pendency & risk trends',
        icon: Icons.bar_chart_rounded,
        onTap: () => widget.onTabChange?.call(3),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.25,
        ),
        itemCount: tools.length,
        itemBuilder: (_, i) => _buildGridCard(tools[i]),
      ),
    );
  }

  Widget _buildGridCard(_GridTool tool) {
    return Container(
      decoration: BoxDecoration(
        color: kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: tool.onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: kPrimary.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(tool.icon, color: kSecondary, size: 20),
                    ),
                    const Icon(Icons.arrow_forward_rounded, size: 14, color: kTextSecondary),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tool.title,
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      tool.subtitle,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: kTextSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── AI SPECIALIZATIONS STRIP ──────────────────────────────────────────────

  Widget _buildAIToolsStrip() {
    final aiTools = [
      _AITool(
        title: 'Smart Docs Analysis',
        desc: 'Extract key clauses & summarize legal documents instantly',
        icon: Icons.description_rounded,
        onTap: () => _push(const SmartDocsScreen()),
      ),
      _AITool(
        title: 'Outcome Predictor',
        desc: 'AI win-probability analysis & judicial trend evaluation',
        icon: Icons.analytics_rounded,
        onTap: () => _push(const PredictorScreen()),
      ),
      _AITool(
        title: 'Similar Cases Discovery',
        desc: 'Semantic match against High Court & Supreme Court orders',
        icon: Icons.auto_awesome_rounded,
        onTap: () => _push(const SimilarCasesScreen()),
      ),
    ];

    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: aiTools.length,
        itemBuilder: (_, i) {
          final t = aiTools[i];
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              width: 220,
              decoration: BoxDecoration(
                color: kSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: kBorder),
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: t.onTap,
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(t.icon, color: kSecondary, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                t.title,
                                style: GoogleFonts.outfit(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: kTextPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          t.desc,
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: kTextSecondary,
                            height: 1.35,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ─── EXECUTIVE BANNER ─────────────────────────────────────────────────────

  Widget _buildExecutiveBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: kSecondary,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'NyayMitra Legal AI',
                    style: GoogleFonts.outfit(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Instant answers on Indian laws, court procedure & precedent analysis.',
                    style: GoogleFonts.inter(
                      fontSize: 11.5,
                      color: Colors.white70,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: () => widget.onTabChange?.call(2),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: kPrimary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Launch Assistant →',
                        style: GoogleFonts.inter(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: kSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome_rounded, color: kPrimary, size: 24),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── HELPER MODELS ───────────────────────────────────────────────────────────

class _GridTool {
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  const _GridTool({required this.title, required this.subtitle, required this.icon, required this.onTap});
}

class _AITool {
  final String title, desc;
  final IconData icon;
  final VoidCallback onTap;
  const _AITool({required this.title, required this.desc, required this.icon, required this.onTap});
}
