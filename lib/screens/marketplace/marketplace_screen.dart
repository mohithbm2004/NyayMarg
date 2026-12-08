import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/hive_service.dart';
import '../../core/auth_service.dart';
import '../../core/api_service.dart';
import '../../models/marketplace_case.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/empty_state.dart';
import 'post_case_screen.dart';
import 'marketplace_case_detail_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<String> _categories = [
    'All', 'Criminal', 'Civil', 'Property', 'Family', 'Tax', 'Cybercrime', 'Environmental',
  ];
  String _selectedCat = 'All';

  // Role management: 'client' (Citizen) vs 'lawyer' (Legal Counsel)
  String _activeRole = 'client'; 
  String _currentUserName = '';
  String _currentUserEmail = '';
  bool _isLoadingUser = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
    _seedIfEmpty();
    _loadUserProfile();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadUserProfile() async {
    setState(() => _isLoadingUser = true);
    final loggedIn = await AuthService().isLoggedIn;
    if (loggedIn) {
      try {
        final user = await ApiService().getMe();
        if (mounted) {
          final role = (user['role'] ?? 'citizen').toString().toLowerCase();
          setState(() {
            _activeRole = (role == 'lawyer') ? 'lawyer' : 'client';
            _currentUserName = user['full_name'] ?? user['name'] ?? user['email'] ?? 'Client';
            _currentUserEmail = user['email'] ?? '';
            _isLoadingUser = false;
          });
        }
      } catch (_) {
        if (mounted) setState(() => _isLoadingUser = false);
      }
    } else {
      if (mounted) setState(() => _isLoadingUser = false);
    }
  }

  void _seedIfEmpty() {
    if (HiveService.marketplaceBox.isEmpty) {
      final samples = [
        MarketplaceCase(
          caseId: 'sc1',
          title: 'Property Dispute in South Mumbai',
          description: 'Looking for an experienced civil lawyer to handle a family property dispute regarding ancestral land in Colaba.',
          category: 'Property',
          postedBy: 'Sohan Singh',
          postedAt: DateTime.now().subtract(const Duration(hours: 2)),
          status: 'open',
          responses: [
            MarketplaceResponse(
              lawyerName: 'Adv. Rajesh Sharma',
              message: 'I specialize in Mumbai land title disputes. Available for consultation.',
              respondedAt: DateTime.now().subtract(const Duration(hours: 1)),
            )
          ],
        ),
        MarketplaceCase(
          caseId: 'sc2',
          title: 'Cybercrime - Online Fraud Recovery',
          description: 'Need help recovering funds lost in a sophisticated phishing attack. Investigation is already underway with local police.',
          category: 'Cybercrime',
          postedBy: 'Anita Verma',
          postedAt: DateTime.now().subtract(const Duration(hours: 5)),
          status: 'open',
          responses: [],
        ),
        MarketplaceCase(
          caseId: 'sc3',
          title: 'Matrimonial Case - Mutual Divorce',
          description: 'Seeking legal guidance for a mutual consent divorce and child custody arrangement.',
          category: 'Family',
          postedBy: 'Rahul Khanna',
          postedAt: DateTime.now().subtract(const Duration(days: 1)),
          status: 'open',
          responses: [],
        ),
        MarketplaceCase(
          caseId: 'sc4',
          title: 'Tax Evasion Notice Clarification',
          description: 'Received an IT notice for discrepancy in returns. Need a tax expert to represent and file a response.',
          category: 'Tax',
          postedBy: 'Manoj Gupta',
          postedAt: DateTime.now().subtract(const Duration(days: 2)),
          status: 'open',
          responses: [],
        ),
        MarketplaceCase(
          caseId: 'sc5',
          title: 'Defamation Case - Social Media',
          description: 'A competitor is spreading false information on Twitter. Need to send a legal notice and file for defamation.',
          category: 'Civil',
          postedBy: 'Priya Das',
          postedAt: DateTime.now().subtract(const Duration(days: 3)),
          status: 'open',
          responses: [],
        ),
      ];
      for (var s in samples) {
        HiveService.marketplaceBox.put(s.caseId, s);
      }
    }
  }

  // Filter cases based on Tab 0 (All Cases) vs Tab 1 (My Cases / My Bids)
  List<MarketplaceCase> _getFilteredCases(bool isMyCasesTab) {
    var allCases = HiveService.marketplaceBox.values.toList();
    allCases.sort((a, b) => b.postedAt.compareTo(a.postedAt));

    // Category filter
    if (_selectedCat != 'All') {
      allCases = allCases.where((c) => c.category == _selectedCat).toList();
    }

    if (!isMyCasesTab) {
      // Tab 0: All Marketplace Cases
      return allCases;
    } else {
      // Tab 1: Role Specific Filter
      if (_activeRole == 'client') {
        // Client view: Cases posted by current user
        if (_currentUserName.isEmpty) {
          return allCases.take(2).toList(); // Default sample view if anonymous
        }
        return allCases.where((c) {
          final p = c.postedBy.toLowerCase().trim();
          final u = _currentUserName.toLowerCase().trim();
          final e = _currentUserEmail.toLowerCase().trim();
          return p == u || (e.isNotEmpty && p.contains(e));
        }).toList();
      } else {
        // Lawyer view: Cases where current lawyer submitted a response / bid
        return allCases.where((c) {
          return c.responses.any((r) {
            final l = r.lawyerName.toLowerCase().trim();
            final u = _currentUserName.toLowerCase().trim();
            return l.contains(u) || l.contains('adv') || l.contains('lawyer');
          });
        }).toList();
      }
    }
  }

  String _relTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat.yMMMd().format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final isLawyer = _activeRole == 'lawyer';

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Legal Marketplace',
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isLawyer ? AppColors.accent.withValues(alpha: 0.15) : AppColors.secondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isLawyer ? AppColors.accent.withValues(alpha: 0.3) : AppColors.secondary.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    isLawyer ? 'LAWYER VIEW' : 'CLIENT VIEW',
                    style: GoogleFonts.inter(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: isLawyer ? AppColors.accent : AppColors.secondary,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              isLawyer
                  ? 'Browse Client Postings & Submit Legal Proposals'
                  : 'Post Requirements & Connect with Legal Counsel',
              style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          if (_isLoadingUser)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.secondary),
              ),
            ),
          // Quick Toggle Button for Client / Lawyer perspective
          PopupMenuButton<String>(
            icon: Icon(
              isLawyer ? Icons.gavel_rounded : Icons.person_pin_rounded,
              color: isLawyer ? AppColors.accent : AppColors.secondary,
            ),
            tooltip: 'Switch Mode',
            onSelected: (val) {
              setState(() => _activeRole = val);
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'client',
                child: Row(
                  children: [
                    Icon(Icons.person_rounded,
                        size: 18, color: !isLawyer ? AppColors.secondary : AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text('Client Mode (Post Cases)',
                        style: GoogleFonts.inter(fontSize: 13, fontWeight: !isLawyer ? FontWeight.bold : FontWeight.normal)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'lawyer',
                child: Row(
                  children: [
                    Icon(Icons.gavel_rounded,
                        size: 18, color: isLawyer ? AppColors.accent : AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text('Lawyer Mode (Bid on Cases)',
                        style: GoogleFonts.inter(fontSize: 13, fontWeight: isLawyer ? FontWeight.bold : FontWeight.normal)),
                  ],
                ),
              ),
            ],
          ),
          if (!isLawyer)
            IconButton(
              icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.secondary),
              tooltip: 'Post New Case',
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PostCaseScreen()),
                );
                setState(() {});
              },
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: isLawyer ? AppColors.accent : AppColors.secondary,
          labelColor: isLawyer ? AppColors.accent : AppColors.secondary,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700),
          unselectedLabelStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500),
          tabs: [
            Tab(
              text: isLawyer ? 'All Opportunities' : 'All Marketplace Cases',
            ),
            Tab(
              text: isLawyer ? 'My Submitted Bids' : 'My Posted Requirements',
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Category Filter Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.pageBg,
              border: Border(bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.5))),
            ),
            child: SizedBox(
              height: 36,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (_, i) {
                  final cat = _categories[i];
                  final isSel = cat == _selectedCat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: isSel,
                      onSelected: (_) => setState(() => _selectedCat = cat),
                      selectedColor: isLawyer ? AppColors.accent : AppColors.secondary,
                      backgroundColor: AppColors.inputBg,
                      labelStyle: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                        color: isSel ? AppColors.primary : AppColors.textPrimary,
                      ),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      showCheckmark: false,
                    ),
                  );
                },
              ),
            ),
          ),

          // Role Info Banner
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isLawyer ? AppColors.accent.withValues(alpha: 0.08) : AppColors.secondary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isLawyer ? AppColors.accent.withValues(alpha: 0.2) : AppColors.secondary.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isLawyer ? Icons.gavel_rounded : Icons.info_outline_rounded,
                  size: 16,
                  color: isLawyer ? AppColors.accent : AppColors.secondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isLawyer
                        ? 'Lawyer View: Tap any client case to review details & submit your legal bid.'
                        : 'Client View: Tap "Post New Case" to get proposals from verified lawyers.',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (!isLawyer)
                  InkWell(
                    onTap: () async {
                      await Navigator.push(
                          context, MaterialPageRoute(builder: (_) => const PostCaseScreen()));
                      setState(() {});
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Post Case',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildCaseList(isMyCasesTab: false),
                _buildCaseList(isMyCasesTab: true),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: !isLawyer
          ? FloatingActionButton.extended(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PostCaseScreen()),
                );
                setState(() {});
              },
              backgroundColor: AppColors.secondary,
              foregroundColor: AppColors.primary,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                'Post Case',
                style: GoogleFonts.inter(fontWeight: FontWeight.w700),
              ),
            )
          : null,
    );
  }

  Widget _buildCaseList({required bool isMyCasesTab}) {
    final cases = _getFilteredCases(isMyCasesTab);
    final isLawyer = _activeRole == 'lawyer';

    if (cases.isEmpty) {
      return EmptyState(
        icon: isMyCasesTab
            ? (isLawyer ? Icons.gavel_rounded : Icons.folder_open_rounded)
            : Icons.store_rounded,
        title: isMyCasesTab
            ? (isLawyer ? 'No Submitted Bids' : 'No Posted Cases Yet')
            : 'No Active Opportunities',
        subtitle: isMyCasesTab
            ? (isLawyer
                ? 'Browse opportunities on the main feed to submit legal proposals'
                : 'Post your legal requirement to receive responses from qualified lawyers')
            : 'Check back later or select another category',
        action: (!isLawyer && isMyCasesTab)
            ? ElevatedButton.icon(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PostCaseScreen()),
                  );
                  setState(() {});
                },
                icon: const Icon(Icons.add_rounded),
                label: const Text('Post a Requirement'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondary,
                  foregroundColor: AppColors.primary,
                ),
              )
            : null,
      );
    }

    return RefreshIndicator(
      onRefresh: () async => setState(() {}),
      color: isLawyer ? AppColors.accent : AppColors.secondary,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: cases.length,
        itemBuilder: (_, i) {
          final c = cases[i];
          final hasMyResponse = isLawyer &&
              c.responses.any((r) => r.lawyerName.toLowerCase().contains(_currentUserName.toLowerCase()));

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: AppCard(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MarketplaceCaseDetailScreen(caseId: c.caseId),
                  ),
                );
                setState(() {});
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          c.category.toUpperCase(),
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: AppColors.secondary,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: c.status == 'open'
                              ? AppColors.success.withValues(alpha: 0.15)
                              : AppColors.mutedText.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          c.status.toUpperCase(),
                          style: GoogleFonts.inter(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: c.status == 'open' ? AppColors.success : AppColors.mutedText,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _relTime(c.postedAt),
                        style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    c.title,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    c.description,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        padding: const EdgeInsets.all(4),
                        child: const Icon(Icons.person_rounded, size: 14, color: AppColors.secondary),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Client: ${c.postedBy}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      if (hasMyResponse) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle_rounded, size: 12, color: AppColors.accent),
                              const SizedBox(width: 4),
                              Text(
                                'Bid Submitted',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.accent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        Icon(Icons.forum_rounded, size: 14, color: AppColors.secondary.withValues(alpha: 0.6)),
                        const SizedBox(width: 6),
                        Text(
                          '${c.responses.length} Bids',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ).animate().fadeIn(delay: (80 * i).ms).slideX(begin: 0.05, end: 0),
          );
        },
      ),
    );
  }
}
