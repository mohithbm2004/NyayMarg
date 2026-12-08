// external_apis_screen.dart
// NyayMarg — External APIs Hub
// Base URL: https://justicegraph-api.mangodune-849f67c0.centralindia.azurecontainerapps.io
// Theme: dark pastel yellow (#E8D44D) + white on deep-charcoal bg

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_html/flutter_html.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/app_theme.dart';

// ─── Constants ──────────────────────────────────────────────────────────────

const String _kBase = 'https://justicegraph-api.mangodune-849f67c0.centralindia.azurecontainerapps.io/api/v1';

const Color _kBg         = AppColors.pageBg;
const Color _kSurface     = AppColors.cardBg;
const Color _kCard        = AppColors.inputBg;
const Color _kBorder      = AppColors.border;
const Color _kYellow      = AppColors.primary;
const Color _kYellowDim   = AppColors.primaryDark;
const Color _kYellowFaint = AppColors.primaryLight;
const Color _kWhite       = AppColors.textPrimary;
const Color _kGrey        = AppColors.textSecondary;
const Color _kGreyLight   = AppColors.textMuted;
const Color _kSuccess     = AppColors.success;
const Color _kError       = AppColors.error;

// ─── Model ───────────────────────────────────────────────────────────────────

class _ApiResult {
  final bool loading;
  final bool success;
  final dynamic data;
  final String? error;
  const _ApiResult.idle()    : loading = false, success = false, data = null, error = null;
  const _ApiResult.loading() : loading = true,  success = false, data = null, error = null;
  const _ApiResult.success(this.data) : loading = false, success = true, error = null;
  const _ApiResult.error(this.error)  : loading = false, success = false, data = null;
  bool get isIdle => !loading && !success && error == null;
}

// ─── HTTP Helper ─────────────────────────────────────────────────────────────

Future<_ApiResult> _get(String path, {Map<String, String>? params}) async {
  try {
    final uri = Uri.parse('$_kBase$path').replace(queryParameters: params);
    final res = await http.get(uri, headers: {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 20));
    if (res.statusCode == 200) {
      final decoded = json.decode(res.body);
      if (decoded == null) return const _ApiResult.error('Empty response');
      return _ApiResult.success(decoded);
    }
    return _ApiResult.error('HTTP ${res.statusCode}: ${res.reasonPhrase}');
  } on Exception catch (e) {
    return _ApiResult.error(e.toString().replaceFirst('Exception: ', ''));
  }
}

// ─── Screen ──────────────────────────────────────────────────────────────────

class LiveApiScreen extends StatefulWidget {
  const LiveApiScreen({super.key});
  @override
  State<LiveApiScreen> createState() => _LiveApiScreenState();
}

class _LiveApiScreenState extends State<LiveApiScreen>
    with SingleTickerProviderStateMixin {

  // Controllers
  final _ikSearchCtrl     = TextEditingController();
  final _ikSearchPageCtrl = TextEditingController(text: '0');
  final _ikSearchTypeCtrl = TextEditingController(text: 'judgments');
  final _ikDocCtrl        = TextEditingController();
  final _ikFragQueryCtrl  = TextEditingController();
  final _eciCnrCtrl       = TextEditingController();
  final _eciPartyCtrl     = TextEditingController();
  final _ecwCnrCtrl       = TextEditingController();
  final _ecwCourtCtrl     = TextEditingController();
  final _ecwDateCtrl      = TextEditingController();
  final _ecwBenchCtrl     = TextEditingController();
  final _clSearchCtrl     = TextEditingController();
  final _clOpinionIdCtrl  = TextEditingController();
  final _clDocketCtrl     = TextEditingController();
  final _clJudgeCtrl      = TextEditingController();

  // States
  _ApiResult _ikSearch    = const _ApiResult.idle();
  _ApiResult _ikDoc       = const _ApiResult.idle();
  _ApiResult _ikFragment  = const _ApiResult.idle();
  _ApiResult _eciCase     = const _ApiResult.idle();
  _ApiResult _eciParty    = const _ApiResult.idle();
  _ApiResult _eciCauseList= const _ApiResult.idle();
  _ApiResult _eciCourts   = const _ApiResult.idle();
  _ApiResult _ecwCase     = const _ApiResult.idle();
  _ApiResult _ecwCauselist= const _ApiResult.idle();
  _ApiResult _ecwRefresh  = const _ApiResult.idle();
  _ApiResult _ecwOrder    = const _ApiResult.idle();
  _ApiResult _clSearch    = const _ApiResult.idle();
  _ApiResult _clDocket    = const _ApiResult.idle();
  _ApiResult _clJudge     = const _ApiResult.idle();

  // Pagination & Scroll
  int _ikSearchOffset = 0;
  final _ikScrollCtrl = ScrollController();
  final _ikDocKey = GlobalKey();

  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 5, vsync: this);
    // Pre-load courts on mount
    _loadCourts();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _ikScrollCtrl.dispose();
    _ikSearchCtrl.dispose();
    _ikSearchPageCtrl.dispose();
    _ikSearchTypeCtrl.dispose();
    _ikDocCtrl.dispose();
    _ikFragQueryCtrl.dispose();
    _eciCnrCtrl.dispose();
    _eciPartyCtrl.dispose();
    _ecwCnrCtrl.dispose();
    _ecwCourtCtrl.dispose();
    _ecwDateCtrl.dispose();
    _ecwBenchCtrl.dispose();
    _clSearchCtrl.dispose();
    _clOpinionIdCtrl.dispose();
    _clDocketCtrl.dispose();
    _clJudgeCtrl.dispose();
    super.dispose();
  }

  // ── Fetchers ────────────────────────────────────────────────────────────────

  Future<void> _loadCourts() async {
    setState(() => _eciCourts = const _ApiResult.loading());
    final res = await _get('/eci/courts');
    setState(() => _eciCourts = res);
  }

  Future<void> _runIkSearch() async {
    final q = _ikSearchCtrl.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _ikSearch = const _ApiResult.loading();
      _ikSearchOffset = 0; // Reset pagination
    });
    final res = await _get('/ik/search', params: {
      'q': q,
      'page': _ikSearchPageCtrl.text.trim(),
      'doctype': _ikSearchTypeCtrl.text.trim(),
    });
    setState(() => _ikSearch = res);
  }

  Future<void> _runIkDoc() async {
    final id = _ikDocCtrl.text.trim();
    if (id.isEmpty) return;
    setState(() => _ikDoc = const _ApiResult.loading());
    final res = await _get('/ik/doc/$id');
    setState(() => _ikDoc = res);
  }

  Future<void> _fetchIkDoc(String tid) async {
    setState(() {
      _ikDocCtrl.text = tid;
    });
    
    // Small delay to ensure layout is ready
    Future.delayed(const Duration(milliseconds: 50), () {
      if (_ikDocKey.currentContext != null) {
        Scrollable.ensureVisible(
          _ikDocKey.currentContext!, 
          duration: const Duration(milliseconds: 600), 
          curve: Curves.easeInOut,
          alignment: 0.0, // Force to the top of the viewport
        );
      }
    });
    
    await _runIkDoc();
  }


  Future<void> _runIkFragment() async {
    final id = _ikDocCtrl.text.trim();
    final q  = _ikFragQueryCtrl.text.trim();
    if (id.isEmpty || q.isEmpty) return;
    setState(() => _ikFragment = const _ApiResult.loading());
    final res = await _get('/ik/fragment/$id', params: {'q': q});
    setState(() => _ikFragment = res);
  }

  Future<void> _runEciCase() async {
    final cnr = _eciCnrCtrl.text.trim();
    if (cnr.isEmpty) return;
    setState(() => _eciCase = const _ApiResult.loading());
    final res = await _get('/eci/case/$cnr');
    setState(() => _eciCase = res);
  }

  Future<void> _runEciParty() async {
    final q = _eciPartyCtrl.text.trim();
    if (q.isEmpty) return;
    setState(() => _eciParty = const _ApiResult.loading());
    final res = await _get('/eci/search', params: {'party': q});
    setState(() => _eciParty = res);
  }

  Future<void> _runEciCauseList() async {
    setState(() => _eciCauseList = const _ApiResult.loading());
    final res = await _get('/eci/causelist');
    setState(() => _eciCauseList = res);
  }

  Future<void> _runEcwCase() async {
    final cnr = _ecwCnrCtrl.text.trim();
    if (cnr.isEmpty) return;
    setState(() => _ecwCase = const _ApiResult.loading());
    final res = await _get('/ecw/case', params: {'cnr': cnr});
    setState(() => _ecwCase = res);
  }

  Future<void> _runEcwCauselist() async {
    final court = _ecwCourtCtrl.text.trim();
    final date = _ecwDateCtrl.text.trim();
    final bench = _ecwBenchCtrl.text.trim();
    if (court.isEmpty || date.isEmpty) return;
    setState(() => _ecwCauselist = const _ApiResult.loading());
    final res = await _get('/ecw/causelist', params: {
      'court': court,
      'date': date,
      if (bench.isNotEmpty) 'bench': bench,
    });
    setState(() => _ecwCauselist = res);
  }

  Future<void> _runEcwRefresh() async {
    final cnr = _ecwCnrCtrl.text.trim();
    if (cnr.isEmpty) return;
    setState(() => _ecwRefresh = const _ApiResult.loading());
    final res = await _get('/ecw/refresh/$cnr');
    setState(() => _ecwRefresh = res);
  }

  Future<void> _runEcwOrder(String cnr, String orderId) async {
    setState(() => _ecwOrder = const _ApiResult.loading());
    final res = await _get('/ecw/order', params: {
      'cnr': cnr,
      'order_id': orderId,
    });
    setState(() => _ecwOrder = res);
    
    if (res.success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order metadata fetched successfully')),
      );
    }
  }

  Future<void> _runClSearch({String? cursor}) async {
    final q = _clSearchCtrl.text.trim();
    if (q.isEmpty) return;

    if (cursor == null) {
      setState(() => _clSearch = const _ApiResult.loading());
    }

    final res = await _get('/cl/search', params: {
      'q': q,
      if (cursor != null) 'cursor': cursor,
    });

    if (cursor == null) {
      setState(() => _clSearch = res);
    } else if (res.success) {
      final oldData = _clSearch.data as Map;
      final newData = res.data as Map;
      final combinedResults = [
        ...((oldData['results'] as List?) ?? []),
        ...((newData['results'] as List?) ?? []),
      ];
      setState(() {
        _clSearch = _ApiResult.success({
          ...newData,
          'results': combinedResults,
        });
      });
    }
  }

  Future<void> _runClDocket() async {
    final id = _clDocketCtrl.text.trim();
    if (id.isEmpty) return;
    setState(() => _clDocket = const _ApiResult.loading());
    final res = await _get('/cl/docket/$id');
    setState(() => _clDocket = res);
  }

  Future<void> _runClJudge() async {
    final id = _clJudgeCtrl.text.trim();
    if (id.isEmpty) return;
    setState(() => _clJudge = const _ApiResult.loading());
    final res = await _get('/cl/judge/$id');
    setState(() => _clJudge = res);
  }




  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: Column(
        children: [
          _buildHeader(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _buildIkTab(),
                _buildEciTab(),
                _buildEcwTab(),
                _buildClTab(),
                _buildDocTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        color: _kSurface,
        border: Border(bottom: BorderSide(color: _kBorder, width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 52, 20, 16),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              color: _kYellow,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.gavel_rounded, color: _kBg, size: 20),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('NyayMarg', style: TextStyle(
                color: _kWhite, fontSize: 18,
                fontWeight: FontWeight.w700, letterSpacing: -0.5,
              )),
              Text('External APIs Hub', style: TextStyle(
                color: _kGrey, fontSize: 12, letterSpacing: 0.2,
              )),
            ],
          ),
          const Spacer(),
          _statusDot(),
        ],
      ),
    );
  }

  Widget _statusDot() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2A1A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF2E4A2E)),
      ),
      child: Row(children: [
        Container(width: 6, height: 6, decoration: const BoxDecoration(
          color: _kSuccess, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        const Text('Live', style: TextStyle(color: _kSuccess, fontSize: 11,
            fontWeight: FontWeight.w600)),
      ]),
    );
  }

  // ── Tab Bar ─────────────────────────────────────────────────────────────────

  Widget _buildTabBar() {
    const tabs = [
      ('IK', 'Indian Kanoon'),
      ('ECI', 'eCourts API'),
      ('ECW', 'eCourts Web'),
      ('CL', 'CourtListener'),
      ('DOC', 'API Docs'),
    ];
    return Container(
      color: _kSurface,
      child: TabBar(
        controller: _tabCtrl,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: _kYellow, width: 2),
          insets: EdgeInsets.symmetric(horizontal: 4),
        ),
        labelColor: _kYellow,
        unselectedLabelColor: _kGrey,
        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.8),
        unselectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        tabs: tabs.map((t) => Tab(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(t.$1),
                Text(t.$2, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w400,
                    letterSpacing: 0.3)),
              ],
            ),
          ),
        )).toList(),
      ),
    );
  }

  // ─── Indian Kanoon Tab ───────────────────────────────────────────────────────

  Widget _buildIkTab() {
    return _tabScroll(_ikScrollCtrl, [
      // 1. Search
      _sectionHeader('Search Legal Database', Icons.search_rounded,
          'Global search across Supreme Court, High Courts, and Central Acts'),
      const Text(
        'This API searches over 3 crore documents. Use filters like page and doctype to refine results.',
        style: TextStyle(color: _kGrey, fontSize: 11),
      ),
      const SizedBox(height: 12),
      _searchBar(_ikSearchCtrl, 'Enter legal keywords (e.g. murder)', _runIkSearch),
      _exampleText('q → murder | page → 0 | doctype → judgments'),
      Row(children: [
        Expanded(child: _miniInput(_ikSearchPageCtrl, 'Page Number')),
        const SizedBox(width: 8),
        Expanded(child: _miniInput(_ikSearchTypeCtrl, 'Document Type')),
      ]),
      const SizedBox(height: 8),
      _resultCard(_ikSearch),

      const SizedBox(height: 32),
      // 2. Document
      _sectionHeader('Retrieve Full Judgment', Icons.article_outlined,
          'Fetch the complete verbatim text of a document using its TID', key: _ikDocKey),
      const Text(
        'Provide the unique TID (found in search results) to get the full judgment or law text.',
        style: TextStyle(color: _kGrey, fontSize: 11),
      ),
      const SizedBox(height: 12),
      _searchBar(_ikDocCtrl, 'Enter Document TID (e.g. 1560742)', _runIkDoc, buttonLabel: 'Fetch Text'),
      _exampleText('doc_id → 1560742'),
      _resultCard(_ikDoc),

      const SizedBox(height: 32),
      // 3. Fragment
      _sectionHeader('Targeted Content Fragment', Icons.manage_search_rounded,
          'Extract specific snippets matching a query within a document'),
      const Text(
        'This is useful for finding specific keywords within long legal texts without downloading the whole file.',
        style: TextStyle(color: _kGrey, fontSize: 11),
      ),
      const SizedBox(height: 12),
      _searchBar(_ikFragQueryCtrl, 'Keyword to find (e.g. bail)', _runIkFragment, buttonLabel: 'Get Fragment'),
      _exampleText('doc_id → 1560742 (from field above) | q → murder'),
      _resultCard(_ikFragment),
    ]);
  }

  Widget _miniInput(TextEditingController ctrl, String hint, [IconData? icon]) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(color: _kWhite, fontSize: 12),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: _kGrey, fontSize: 12),
        prefixIcon: icon != null ? Icon(icon, color: _kGrey, size: 14) : null,
        filled: true,
        fillColor: _kCard,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: _kYellow, width: 1),
        ),
      ),
    );
  }

  Widget _exampleText(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        'Example Input: $text',
        style: const TextStyle(color: _kGrey, fontSize: 10, fontStyle: FontStyle.italic),
      ),
    );
  }

  // ─── ECIAPI Tab ───────────────────────────────────────────────────────────

  Widget _buildEciTab() { return _tabScroll(null, [
      _sectionHeader('Case by CNR', Icons.folder_open_outlined,
          'Live case status'),
      _searchBar(_eciCnrCtrl, 'e.g. KARN010012342023', _runEciCase,
          buttonLabel: 'Lookup'),
      _resultCard(_eciCase),

      const SizedBox(height: 24),
      _sectionHeader('Search by Party Name', Icons.person_search_outlined,
          'Find cases involving a party'),
      _searchBar(_eciPartyCtrl, 'e.g. State of Karnataka', _runEciParty),
      _resultCard(_eciParty),

      const SizedBox(height: 24),
      _sectionHeader('Today\'s Cause List', Icons.calendar_today_outlined,
          'Daily court hearing schedule'),
      _actionButton('Fetch Cause List', Icons.refresh_rounded, _runEciCauseList,
          _eciCauseList.loading),
      _resultCard(_eciCauseList),

      const SizedBox(height: 24),
      _sectionHeader('Supported Courts', Icons.account_balance_outlined,
          'Available court list'),
      _resultCard(_eciCourts),
    ]);
  }

  // ─── eCourts Web Tab ──────────────────────────────────────────────────────

  Widget _buildEcwTab() {
    return _tabScroll(null, [
      // 1. CASE INTELLIGENCE
      _sectionHeader('Case Intelligence', Icons.stars_rounded,
          'Official data via ECW API credits'),
      _searchBar(_ecwCnrCtrl, 'Enter CNR Number', _runEcwCase,
          buttonLabel: 'Fetch Details'),
      _buildEcwResultCard(),
      
      const SizedBox(height: 24),

      // 2. CAUSE LIST
      _sectionHeader('Cause List', Icons.event_note_rounded,
          'Scheduled hearings by court/date'),
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(children: [
          _miniInput(_ecwCourtCtrl, 'Court Code (e.g. KAUP01)', Icons.account_balance),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: _miniInput(_ecwDateCtrl, 'Date (DD-MM-YYYY)', Icons.calendar_today)),
            const SizedBox(width: 8),
            Expanded(child: _miniInput(_ecwBenchCtrl, 'Bench (Optional)', Icons.chair_rounded)),
          ]),
          const SizedBox(height: 12),
          _actionButton('Fetch Cause List', Icons.search_rounded, _runEcwCauselist, _ecwCauselist.loading),
        ]),
      ),
      _resultCard(_ecwCauselist),

      const SizedBox(height: 24),

      // 3. FORCE REFRESH
      _sectionHeader('Force Live Sync', Icons.sync_rounded,
          'Trigger instant scrape for single case'),
      _searchBar(_ecwCnrCtrl, 'CNR for single refresh', _runEcwRefresh,
          buttonLabel: 'Sync Now'),
      _resultCard(_ecwRefresh),
      _resultCard(_ecwOrder),
    ]);
  }

  Widget _buildEcwResultCard() {
    final res = _ecwCase;
    if (res.loading) return _loadingCard();
    if (res.error != null) return _errorCard('Service temporarily unavailable');
    if (!res.success || res.data == null) return const SizedBox.shrink();
    return _ecwResultView(res.data);
  }

  Widget _ecwResultView(dynamic body) {
    final data = body['data'];
    if (data == null || data['courtCaseData'] == null) {
      return _errorCard('Case not found or credits exhausted');
    }

    final caseData = data['courtCaseData'];
    final enums = data['descriptions']?['enumLookup'] ?? {};

    // Lookup Helper
    String lookup(String type, String? val) {
      if (val == null) return '—';
      final map = enums[type] as Map?;
      return map?[val]?.toString() ?? val;
    }

    // Date Helper (e.g. 20 Jun 2020)
    String fmtDate(String? d) {
      if (d == null || d.isEmpty) return '—';
      try {
        final dt = DateTime.parse(d);
        final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
        return "${dt.day.toString().padLeft(2, '0')} ${months[dt.month-1]} ${dt.year}";
      } catch (_) { return d; }
    }

    Widget insightSection(String title, List<Widget> items, {IconData? icon}) {
      return Container(
        margin: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              if (icon != null) Icon(icon, color: _kYellow, size: 14),
              if (icon != null) const SizedBox(width: 8),
              Text(title.toUpperCase(), style: const TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
            ]),
            const SizedBox(height: 12),
            ...items,
          ],
        ),
      );
    }

    Widget analyticRow(String label, String value, {bool highlight = false}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 140, child: Text('$label ', style: const TextStyle(color: _kGrey, fontSize: 12))),
            Expanded(child: Text(value, style: TextStyle(color: highlight ? _kYellow : _kWhite, fontSize: 13, fontWeight: highlight ? FontWeight.w600 : FontWeight.normal))),
          ],
        ),
      );
    }

    final cnr = caseData['cnr']?.toString();
    final petitioners = (caseData['petitioners'] as List?) ?? [];
    final respondents = (caseData['respondents'] as List?) ?? [];
    final hearings = (caseData['historyOfCaseHearings'] as List?) ?? [];
    final orders = (caseData['judgmentOrders'] as List?) ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. MAIN CASE CARD
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _kYellow, borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('CNR: ${cnr ?? 'N/A'}', style: const TextStyle(color: _kBg, fontWeight: FontWeight.w900, fontSize: 18)),
              const SizedBox(height: 4),
              Text(lookup('caseStatus', caseData['caseStatus']), style: const TextStyle(color: _kBg, fontSize: 14, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const SizedBox(height: 28),

        // 2. CASE INSIGHTS ⭐
        insightSection('Case Insights ⭐', [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: _kCard, borderRadius: BorderRadius.circular(12), border: Border.all(color: _kBorder)),
            child: Text(
              'Case is ${caseData['caseStatus']?.toString().toLowerCase()} at ${caseData['courtName']}. Total duration ${caseData['caseDurationDays'] ?? 0} days with ${caseData['hearingCount'] ?? 0} hearings.',
              style: const TextStyle(color: _kWhite, fontSize: 13, height: 1.5),
            ),
          ),
        ]),

        // 3. CASE CLASSIFICATION
        insightSection('Case Classification', [
          analyticRow('Type', caseData['caseTypeSub'] ?? 'N/A'),
          analyticRow('Category', caseData['caseCategoryFacetPath'] ?? 'N/A'),
          analyticRow('Court', caseData['courtName'] ?? 'N/A'),
          analyticRow('Court No', caseData['courtNo']?.toString() ?? 'N/A'),
        ]),

        // 4. CASE LIFECYCLE
        insightSection('Case Lifecycle', [
          analyticRow('Filed', fmtDate(caseData['filingDate'])),
          analyticRow('Registered', fmtDate(caseData['registrationDate'])),
          analyticRow('First Hearing', fmtDate(caseData['firstHearingDate'])),
          analyticRow('Decision', fmtDate(caseData['decisionDate'])),
          const SizedBox(height: 8),
          analyticRow('Total Duration', '${caseData['caseDurationDays'] ?? 0} days', highlight: true),
          analyticRow('Time to First Hearing', '${caseData['filingToFirstHearingDays'] ?? 0} days', highlight: true),
        ]),

        // 5. STATUS ANALYSIS
        insightSection('Status Analysis', [
          analyticRow('Status', lookup('caseStatus', caseData['caseStatus'])),
          analyticRow('Disposal Type', caseData['disposalType'] ?? 'N/A'),
          analyticRow('Contested', caseData['contestedStatus'] ?? 'N/A'),
          analyticRow('Final Stage', caseData['purpose'] ?? 'N/A'),
        ]),

        // 6. PARTIES
        insightSection('Parties', [
          _ecwPartyGroup('Petitioners', petitioners, caseData['petitionerAdvocates']),
          const SizedBox(height: 16),
          _ecwPartyGroup('Respondents', respondents, caseData['respondentAdvocates']),
        ]),

        // 7. JUDICIAL AUTHORITY
        insightSection('Judicial Authority', [
          analyticRow('Judge', (caseData['judges'] as List?)?.join(', ') ?? 'N/A'),
          analyticRow('Court', caseData['courtName'] ?? 'N/A'),
        ]),

        // 8. CASE METRICS
        insightSection('Case Metrics', [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            _metricItem('Hearings', caseData['hearingCount']),
            _metricItem('Orders', caseData['orderCount']),
            _metricItem('Judgments', caseData['judgmentCount']),
            _metricItem('Applications', caseData['iaCount']),
          ]),
        ]),

        // 9. TIMELINE
        insightSection('Timeline', [
          if (hearings.isEmpty) const Text('No timeline data available', style: TextStyle(color: _kGrey, fontSize: 12)),
          ...hearings.take(5).map((h) => _ecwHearingItem(h, fmtDate)),
        ]),

        // 10. ORDERS & JUDGMENTS
        insightSection('Orders & Judgments', [
          if (orders.isEmpty) const Text('No documents available', style: TextStyle(color: _kGrey, fontSize: 12)),
          ...orders.map((o) => _ecwOrderItem(o, cnr, fmtDate)),
        ]),

        // 11. RELATED CASES
        insightSection('Related Cases', [
          if (((caseData['linkCases'] as List?)?.isEmpty ?? true) && ((caseData['earlierCourtDetails'] as List?)?.isEmpty ?? true))
            const Text('No linked cases available', style: TextStyle(color: _kGrey, fontSize: 12))
          else
            const Text('Linked cases data present', style: TextStyle(color: _kWhite, fontSize: 12)),
        ]),
      ],
    );
  }

  Widget _metricItem(String label, dynamic count) {
    return Column(
      children: [
        Text(count?.toString() ?? '0', style: const TextStyle(color: _kWhite, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _ecwPartyGroup(String title, dynamic parties, dynamic advocates) {
    final List pList = (parties is List) ? parties : [];
    final List aList = (advocates is List) ? advocates : [];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: _kYellow, fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        if (pList.isEmpty)
          const Text('—', style: TextStyle(color: _kGrey, fontSize: 12))
        else
          ...pList.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• ', style: TextStyle(color: _kGrey, fontSize: 12)),
                Expanded(child: Text(p.toString(), style: const TextStyle(color: _kWhite, fontSize: 13))),
              ],
            ),
          )),
        if (aList.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Text('Advocate:', style: TextStyle(color: _kGrey, fontSize: 11, fontWeight: FontWeight.bold)),
          ...aList.map((a) => Text(a.toString(), style: const TextStyle(color: _kGreyLight, fontSize: 12))),
        ],
      ],
    );
  }

  Widget _ecwHearingItem(dynamic h, String Function(String?) fmtDate) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _kBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: _kYellowFaint, borderRadius: BorderRadius.circular(8)),
            child: Column(
              children: [
                Text(fmtDate(h['businessOnDate']).split('-').first,
                    style: const TextStyle(color: _kYellow, fontSize: 16, fontWeight: FontWeight.bold)),
                Text(fmtDate(h['businessOnDate']).split('-').skip(1).join('-'),
                    style: const TextStyle(color: _kYellow, fontSize: 9)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(h['purposeOfListing'] ?? 'Hearing',
                    style: const TextStyle(color: _kWhite, fontSize: 13, fontWeight: FontWeight.w600)),
                if (h['judge'] != null)
                  Text(h['judge'].toString(),
                      style: const TextStyle(color: _kGrey, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _ecwOrderItem(dynamic o, String? cnr, String Function(String?) fmtDate) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _kBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.description_outlined, color: _kGrey, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${fmtDate(o['orderDate'])} — ${o['orderType'] ?? 'Order'}',
                    style: const TextStyle(color: _kWhite, fontSize: 13)),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              final id = o['order_id'] ?? o['orderUrl'] ?? '';
              if (cnr != null && id.isNotEmpty) {
                _runEcwOrder(cnr, id);
              }
            },
            style: TextButton.styleFrom(
              backgroundColor: _kYellow,
              foregroundColor: _kBg,
              minimumSize: const Size(80, 32),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            child: const Text('View PDF', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ─── CourtListener Tab ────────────────────────────────────────────────────

  Widget _buildClTab() {
    return _tabScroll(null, [
      _sectionHeader('US Case Precedents', Icons.travel_explore_rounded,
          'Search legal opinions via CourtListener'),
      _inputDescription('Enter keywords to search US case law and precedents.'),
      _searchBar(_clSearchCtrl, 'e.g. Miranda rights 1966', _runClSearch),
      
      const SizedBox(height: 24),
      _sectionHeader('Fetch Opinion by ID', Icons.fingerprint_rounded,
          'Directly access a known legal opinion'),
      _inputDescription('Enter the numerical Opinion ID (e.g. 4700152).'),
      _searchBar(_clOpinionIdCtrl, 'Opinion ID', () {
        final id = int.tryParse(_clOpinionIdCtrl.text.trim());
        if (id != null) _openClOpinionScreen(id, {});
      }),

      const SizedBox(height: 24),
      _sectionHeader('Fetch Docket History', Icons.history_edu_rounded,
          'View filing timeline for a specific docket'),
      _inputDescription('Enter the Docket ID to see the history of filings.'),
      _searchBar(_clDocketCtrl, 'Docket ID (e.g. 60027591)', _runClDocket),
      _resultCard(_clDocket),

      const SizedBox(height: 24),
      _sectionHeader('Fetch Judge Biography', Icons.person_search_rounded,
          'Biographic and career metadata for a judge'),
      _inputDescription('Enter the Judge ID to view their career profile.'),
      _searchBar(_clJudgeCtrl, 'Judge ID (e.g. 2712)', _runClJudge),
      _resultCard(_clJudge),
      
      const SizedBox(height: 16),
      _clResultList(),
    ]);
  }

  Widget _clResultList() {
    final res = _clSearch;
    if (res.loading) return _loadingCard();
    if (res.error != null) return _errorCard(res.error!);
    if (!res.success || res.data == null) return const SizedBox.shrink();

    final results = (res.data['results'] as List?) ?? [];
    if (results.isEmpty) return _emptyCard();

    final displayResults = results.toList();

    return Column(
      children: [
        const SizedBox(height: 16),
        ...displayResults.map((r) => _clCaseCard(r)),
        if (res.data['next'] != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _actionButton('Load More Results', Icons.arrow_downward, () {
              final nextUrl = res.data['next'].toString();
              final uri = Uri.parse(nextUrl);
              final cursor = uri.queryParameters['cursor'];
              _runClSearch(cursor: cursor);
            }, false),
          ),
      ],
    );
  }

  Widget _clCaseCard(dynamic r) {
    final opinions = (r['opinions'] as List?) ?? [];
    final firstOp = opinions.isNotEmpty ? opinions[0] : null;
    final opinionId = firstOp?['id'];
    
    final caseName = r['caseName'] ?? 'Unknown Case';
    final caseNameFull = r['caseNameFull'] ?? '';
    
    final citationsList = r['citation'] is List ? (r['citation'] as List) : [];
    final citationStr = citationsList.isNotEmpty ? citationsList.join(', ') : (r['citation']?.toString() ?? '');
    
    final docket = r['docketNumber'] ?? 'N/A';
    final docketId = r['docket_id']?.toString() ?? 'N/A';
    
    final snippetRaw = (firstOp?['snippet'] ?? r['snippet'] ?? 'No preview available.')
        .toString().replaceAll('<b>', '').replaceAll('</b>', '');
    final snippet = snippetRaw.replaceAll(RegExp(r'\s+'), ' ').trim();
    
    final court = r['court'] ?? 'N/A';
    final courtCit = r['court_citation_string'] ?? '';
    final courtId = r['court_id'] ?? 'N/A';
    
    final date = r['dateFiled'] ?? 'N/A';
    final judge = r['judge'] ?? 'N/A';
    final status = r['status'] ?? 'N/A';
    final citeCount = r['citeCount']?.toString() ?? '0';
    
    final suitNature = r['suitNature'] ?? '';
    final source = r['source'] ?? '';
    

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _kCard, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kBorder),
      ),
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
                    Text(caseName, style: const TextStyle(color: _kWhite, fontSize: 16, fontWeight: FontWeight.bold)),
                    if (caseNameFull.isNotEmpty && caseNameFull != caseName)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(caseNameFull, style: const TextStyle(color: _kGreyLight, fontSize: 12, fontStyle: FontStyle.italic)),
                      ),
                    if (citationStr.isNotEmpty || docket != 'N/A')
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('${citationStr.isNotEmpty ? "$citationStr | " : ""}$docket', 
                            style: const TextStyle(color: _kYellow, fontSize: 11, fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
              ),
              if (opinionId != null) Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: _kYellow.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                child: Text('Opinion ID: $opinionId', style: const TextStyle(color: _kYellow, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _clMetaRow('Court', '$court ($courtId)'),
          if (courtCit.isNotEmpty) _clMetaRow('Court Cit', courtCit),
          _clMetaRow('Date', date),
          _clMetaRow('Judge', judge),
          _clMetaRow('Status', status),
          if (suitNature.isNotEmpty) _clMetaRow('Nature', suitNature),
          if (source.isNotEmpty) _clMetaRow('Source', source),
          _clMetaRow('Docket ID', docketId),
          _clMetaRow('Citations', citeCount, highlight: true),
          const SizedBox(height: 16),
          Text(snippet, 
              style: const TextStyle(color: _kGreyLight, fontSize: 12, height: 1.4),
              maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _openClCaseDetails(r),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _kWhite, side: const BorderSide(color: _kBorder),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('View Case', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: opinionId != null ? () => _openClOpinionScreen(opinionId is int ? opinionId : int.parse(opinionId.toString()), r) : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kYellow, foregroundColor: _kBg,
                    disabledBackgroundColor: _kBorder,
                    disabledForegroundColor: _kGrey,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('View Opinion', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _clMetaRow(String label, String val, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(width: 80, child: Text('$label:', style: const TextStyle(color: _kGrey, fontSize: 11))),
          Expanded(child: Text(val, style: TextStyle(color: highlight ? _kYellow : _kWhite, fontSize: 12))),
        ],
      ),
    );
  }

  // ─── Documentation Tab (Feature Guide) ────────────────────────────────────

  Widget _buildDocTab() {
    return _tabScroll(null, [
      const SizedBox(height: 10),
      const Text('Explore Legal Data with NyayMarg',
          style: TextStyle(color: _kWhite, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -0.5)),
      const SizedBox(height: 8),
      const Text('Search laws, court cases, and legal opinions across India and global databases.',
          style: TextStyle(color: _kGrey, fontSize: 14, height: 1.4)),
      const SizedBox(height: 32),

      // 🔍 AGGREGATED SEARCH
      _guideSection(
        'Search Everything in One Place',
        'Type anything related to law, and NyayMarg will search across Indian Kanoon, court databases, and international case records.',
        Icons.search_rounded,
        [
          _guideItem(
            'What to enter',
            'Search for bail, specific crimes, or general legal concepts.',
            examples: ['bail under NDPS Act', 'murder punishment IPC', 'right to privacy judgment'],
          ),
          const SizedBox(height: 12),
          _guideStep('What you will get', [
            'Indian laws and sections (from Indian Kanoon)',
            'Real court cases (from eCourts, if available)',
            'International cases (from CourtListener)',
          ]),
          _guideTip('Sometimes results may come from only one source depending on availability.'),
        ],
      ),

      // 🇮🇳 INDIAN KANOON
      _guideSection(
        'Search Indian Laws & Judgments',
        'Find Indian legal documents like IPC sections, Supreme Court judgments, and legal articles.',
        Icons.account_balance_rounded,
        [
          _guideItem(
            'What to enter',
            'Look for specific sections or landmark rulings.',
            examples: ['Section 302 IPC', 'right to privacy supreme court', 'contract law india'],
          ),
          _guideStep('What you will get', [
            'Law sections and acts',
            'High Court & Supreme Court judgments',
            'Legal explanations and summaries',
          ]),
          _guideStep('Key Features', [
            'View full verbatim document',
            'Get automated summaries',
            'Extract key sections via targeted fragments',
          ]),
        ],
      ),

      // ⚖️ ECOURTS
      _guideSection(
        'Track Real Court Cases',
        'Enter a case number (CNR) to see full case details from Indian courts.',
        Icons.fact_check_rounded,
        [
          _guideItem(
            'What to enter',
            'Provide the 16-character unique Case Number Record (CNR).',
            examples: ['KAUP010008362020'],
          ),
          _guideStep('What you will get', [
            'Parties involved (Petitioner/Respondent)',
            'Hearing history and next dates',
            'Current case status',
            'Court and bench details',
          ]),
          _guideTip('You can find CNR numbers from the official eCourts website or existing case files.'),
        ],
      ),

      // 🌍 COURTLISTENER
      _guideSection(
        'Explore International Case Laws',
        'Search U.S. and international legal cases for research and comparison.',
        Icons.public_rounded,
        [
          _guideItem(
            'What to enter',
            'Search for international precedents or research topics.',
            examples: ['murder case US', 'constitutional law freedom speech'],
          ),
          _guideStep('What you will get', [
            'Detailed case summaries',
            'Full legal opinions and texts',
            'Court hierarchy and judge career details',
          ]),
          _guideStep('Key Features', [
            'Read full international judgments',
            'View extensive citation lists',
            'Compare cases across jurisdictions',
          ]),
        ],
      ),
      const SizedBox(height: 40),
    ]);
  }

  Widget _guideSection(String title, String desc, IconData icon, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 32),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _kSurface, borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: _kYellowFaint, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: _kYellow, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: _kWhite, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(desc, style: const TextStyle(color: _kGrey, fontSize: 12, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(color: _kBorder, height: 1),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _guideItem(String label, String desc, {required List<String> examples}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: const TextStyle(color: _kYellow, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
        const SizedBox(height: 6),
        Text(desc, style: const TextStyle(color: _kWhite, fontSize: 13)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: examples.map((ex) => _exampleChip(ex)).toList(),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _exampleChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _kCard, borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _kBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: const TextStyle(color: _kWhite, fontSize: 12)),
          const SizedBox(width: 8),
          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: text));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Example copied!'), duration: Duration(seconds: 1)));
            },
            child: const Icon(Icons.copy_rounded, color: _kGrey, size: 14),
          ),
        ],
      ),
    );
  }

  Widget _guideStep(String label, List<String> points) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: const TextStyle(color: _kYellow, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 8),
          ...points.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Icon(Icons.check_circle_outline_rounded, color: _kSuccess, size: 14),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(p, style: const TextStyle(color: _kGreyLight, fontSize: 13, height: 1.4))),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _guideTip(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: _kYellowFaint, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline_rounded, color: _kYellow, size: 18),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(color: _kYellowDim, fontSize: 12, height: 1.4))),
        ],
      ),
    );
  }

  // ─── Shared Widgets ───────────────────────────────────────────────────────

  Widget _tabScroll(ScrollController? ctrl, List<Widget> children) {
    return ListView(
      controller: ctrl,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
      children: children,
    );
  }

  Widget _sectionHeader(String title, IconData icon, String subtitle, {Key? key}) {
    return Padding(
      key: key,
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _kYellowFaint,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: _kYellow, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: _kWhite, fontSize: 14,
                    fontWeight: FontWeight.w600)),
                Text(subtitle, style: const TextStyle(color: _kGrey, fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputDescription(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(text, style: const TextStyle(color: Colors.grey, fontSize: 11, fontStyle: FontStyle.italic)),
    );
  }

  Widget _searchBar(TextEditingController ctrl, String hint,
      VoidCallback onSubmit, {String buttonLabel = 'Search'}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: ctrl,
              style: const TextStyle(color: _kWhite, fontSize: 13),
              onSubmitted: (_) => onSubmit(),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: _kGrey, fontSize: 13),
                filled: true,
                fillColor: _kCard,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _kBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: _kYellow, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onSubmit,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: _kYellow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(buttonLabel,
                style: const TextStyle(color: _kBg, fontSize: 13,
                    fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton(String label, IconData icon, VoidCallback onTap,
      bool loading) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton.icon(
        onPressed: loading ? null : onTap,
        icon: loading 
          ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: _kBg))
          : Icon(icon, size: 16),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          backgroundColor: _kYellow,
          foregroundColor: _kBg,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          minimumSize: const Size(double.infinity, 50),
        ),
      ),
    );
  }

  Widget _resultCard(_ApiResult r) {
    if (r.loading) return _loadingCard();
    if (r.error != null) return _errorCard(r.error!);
    if (!r.success || r.data == null) return const SizedBox.shrink();
    
    final data = r.data;

    // ─── Specialized IK Rendering ───
    if (data is Map) {
      if (data.containsKey('docs')) return _ikSearchResultsCard(data);
      if (data.containsKey('doc'))  return _ikDocResultsCard(data);
      if (data.containsKey('fragment')) return _ikFragmentCard(data);
    }
    
    return _dataCard(data);
  }

  Widget _ikSearchResultsCard(Map data) {
    final docs = (data['docs'] as List?) ?? [];
    if (docs.isEmpty) return const SizedBox.shrink();

    const int itemsPerPage = 3;
    final int totalItems = docs.length;
    final int startIndex = _ikSearchOffset;
    final int endIndex = (startIndex + itemsPerPage).clamp(0, totalItems);
    final displayedDocs = docs.sublist(startIndex, endIndex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            children: [
              Text('SEARCH RESULTS (${docs.length})', 
                style: const TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
              const Spacer(),
              Text('Showing ${startIndex + 1}-$endIndex',
                style: const TextStyle(color: _kGrey, fontSize: 10)),
            ],
          ),
        ),
        ...displayedDocs.map((d) => _ikDocItem(d)),
        
        // Horizontal Pagination Controls
        Container(
          margin: const EdgeInsets.only(top: 8, bottom: 16),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: _kCard, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _pageBtn(Icons.arrow_back_ios_new_rounded, startIndex > 0 ? () => setState(() => _ikSearchOffset -= itemsPerPage) : null),
              const SizedBox(width: 24),
              Column(
                children: [
                  Text('Page ${(startIndex / itemsPerPage).toInt() + 1}',
                    style: const TextStyle(color: _kWhite, fontSize: 14, fontWeight: FontWeight.bold)),
                  Text('of ${((totalItems / itemsPerPage).ceil())}',
                    style: const TextStyle(color: _kGrey, fontSize: 10)),
                ],
              ),
              const SizedBox(width: 24),
              _pageBtn(Icons.arrow_forward_ios_rounded, endIndex < totalItems ? () => setState(() => _ikSearchOffset += itemsPerPage) : null),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pageBtn(IconData icon, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: onTap == null ? Colors.transparent : _kBg,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: onTap == null ? _kGrey.withValues(alpha: 0.3) : _kYellow, size: 18),
      ),
    );
  }

  Widget _ikDocItem(dynamic doc) {
    if (doc is! Map) return const SizedBox();
    final tid = doc['tid']?.toString() ?? '';
    final title = (doc['title'] ?? 'Untitled Document').toString();
    
    // Clean headline: remove tags and redundant title prefix
    String headline = (doc['headline'] ?? '').toString().replaceAll(RegExp(r'<[^>]*>'), '');
    if (headline.startsWith(title)) {
      headline = headline.replaceFirst(title, '').trim();
    }
    if (headline.length > 150) headline = '${headline.substring(0, 147)}...';

    final source = doc['docsource'] ?? 'N/A';
    final date = doc['publishdate'] ?? 'N/A';
    final citedBy = doc['numcitedby']?.toString() ?? '0';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Doc ID: $tid', 
            style: const TextStyle(color: _kGrey, fontSize: 10, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(title, 
            style: const TextStyle(color: _kWhite, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (headline.isNotEmpty) ...[
            Text(headline, 
              style: const TextStyle(color: _kGreyLight, fontSize: 13, height: 1.4),
              maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 12),
          ],
          Text('Source: $source | Date: $date', 
            style: const TextStyle(color: _kGrey, fontSize: 11)),
          const SizedBox(height: 4),
          Text('Cited by: $citedBy', 
            style: const TextStyle(color: _kYellowDim, fontSize: 11, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          _ikResultButton('View Full Document', Icons.visibility_outlined, () => _fetchIkDoc(tid)),
        ],
      ),
    );
  }

  Widget _ikResultButton(String label, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: _kBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _kBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: _kYellow),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: _kWhite, fontSize: 11, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _ikDocResultsCard(Map data) {
    final tid = _ikDocCtrl.text.trim();
    final String title = data['title'] ?? 'Legal Document';
    final String htmlContent = data['doc'] ?? '<p>No content available</p>';
    final String source = data['docsource'] ?? 'N/A';
    final String date = data['publishdate'] ?? 'N/A';
    final String citedBy = data['numcitedby']?.toString() ?? '0';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _kCard, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Doc ID: $tid', 
            style: const TextStyle(color: _kYellow, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          Text(title, 
            style: const TextStyle(color: _kWhite, fontSize: 22, fontWeight: FontWeight.w900, height: 1.2)),
          const SizedBox(height: 24),
          
          // HTML Rendering section
          Html(
            data: htmlContent,
            style: {
              "body": Style(
                color: _kWhite.withValues(alpha: 0.9),
                fontSize: FontSize(15),
                lineHeight: const LineHeight(1.6),
                margin: Margins.zero,
                padding: HtmlPaddings.zero,
              ),
              "h1,h2,h3": Style(color: _kYellow, fontWeight: FontWeight.bold),
              "a": Style(color: _kYellow, textDecoration: TextDecoration.none),
              "p": Style(margin: Margins.only(bottom: 12)),
            },
          ),
          
          const Divider(color: _kBorder, height: 40),
          
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Source: $source | Date: $date', 
                      style: const TextStyle(color: _kGrey, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text('Cited by: $citedBy', 
                      style: const TextStyle(color: _kYellowDim, fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              _copyButton(htmlContent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ikFragmentCard(Map data) {
    final tid = _ikDocCtrl.text.trim();
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kSurface, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kYellowDim.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('RELEVANT EXTRACT', 
            style: TextStyle(color: _kYellow, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1)),
          const SizedBox(height: 12),
          Text(data['fragment'] ?? 'No snippet found.',
            style: const TextStyle(color: _kWhite, fontSize: 13, height: 1.5, fontStyle: FontStyle.italic),
            maxLines: 5, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 16),
          if (tid.isNotEmpty)
            _ikResultButton('View Full Document', Icons.visibility_outlined, () => _fetchIkDoc(tid)),
        ],
      ),
    );
  }

  Widget _loadingCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _kCard, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kBorder),
      ),
      child: const Row(children: [
        SizedBox(width: 16, height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: _kYellow)),
        SizedBox(width: 12),
        Text('Fetching from server…',
            style: TextStyle(color: _kGrey, fontSize: 12)),
      ]),
    );
  }

  Widget _errorCard(String msg) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1212),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kError.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline, color: _kError, size: 16),
          const SizedBox(width: 10),
          Expanded(child: Text(msg,
              style: const TextStyle(color: _kError, fontSize: 12))),
        ],
      ),
    );
  }

  Widget _dataCard(dynamic data) {
    // Smart rendering: list → items, map → key-value pairs
    if (data is List) {
      if (data.isEmpty) return _emptyCard();
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: _kCard, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _kYellowFaint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('${data.length} result${data.length > 1 ? 's' : ''}',
                      style: const TextStyle(color: _kYellow, fontSize: 10,
                          fontWeight: FontWeight.w600)),
                ),
                const Spacer(),
                _copyButton(const JsonEncoder.withIndent('  ').convert(data)),
              ]),
            ),
            const Divider(color: _kBorder, height: 1),
            ...data.take(10).map<Widget>((item) => _listItem(item)),
            if (data.length > 10)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text('+ ${data.length - 10} more…',
                    style: const TextStyle(color: _kGrey, fontSize: 11)),
              ),
          ],
        ),
      );
    }

    if (data is Map) {
      if (data.isEmpty) return _emptyCard();
      final entries = data.entries.toList();
      return Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: _kCard, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: Row(children: [
                const Text('Response', style: TextStyle(color: _kGreyLight,
                    fontSize: 12, fontWeight: FontWeight.w600)),
                const Spacer(),
                _copyButton(const JsonEncoder.withIndent('  ').convert(data)),
              ]),
            ),
            const Divider(color: _kBorder, height: 1),
            ...entries.take(20).map<Widget>((e) => _kvRow(
              e.key.toString(), _prettyValue(e.value),
            )),
          ],
        ),
      );
    }

    return _rawCard(data.toString());
  }

  Widget _listItem(dynamic item) {
    if (item is Map) {
      // Try to extract a sensible title/subtitle
      final title   = item['title'] ?? item['case_title'] ?? item['name'] ??
                      item['party_name'] ?? item['court_name'] ?? item['id'] ?? '—';
      final subtitle = item['date'] ?? item['case_no'] ?? item['cnr'] ??
                       item['status'] ?? item['doc_type'] ?? '';
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: _kBorder, width: 0.5)),
        ),
        child: Row(children: [
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title.toString(),
                  style: const TextStyle(color: _kWhite, fontSize: 13),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              if (subtitle.toString().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(subtitle.toString(),
                      style: const TextStyle(color: _kGrey, fontSize: 11)),
                ),
            ],
          )),
          const Icon(Icons.chevron_right, color: _kBorder, size: 16),
        ]),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Text(item.toString(),
          style: const TextStyle(color: _kGreyLight, fontSize: 12)),
    );
  }

  Widget _kvRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(_camelToLabel(key),
                style: const TextStyle(color: _kGrey, fontSize: 11,
                    fontWeight: FontWeight.w500)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(color: _kGreyLight, fontSize: 12),
                maxLines: 4, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  Widget _rawCard(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _kCard, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kBorder),
      ),
      child: Text(text,
          style: const TextStyle(color: _kGreyLight, fontSize: 12,
              fontFamily: 'monospace'),
          maxLines: 20, overflow: TextOverflow.fade),
    );
  }

  Widget _emptyCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
      decoration: BoxDecoration(
        color: _kCard, borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _kBorder),
      ),
      child: const Center(child: Text('No results found',
          style: TextStyle(color: _kGrey, fontSize: 12))),
    );
  }

  Widget _copyButton(String text) {
    return GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: text));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Copied to clipboard',
                style: TextStyle(color: _kBg, fontSize: 12)),
            backgroundColor: _kYellow,
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: _kBorder),
        ),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.copy_rounded, size: 11, color: _kGrey),
          SizedBox(width: 4),
          Text('Copy', style: TextStyle(color: _kGrey, fontSize: 10)),
        ]),
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────

  String _prettyValue(dynamic v) {
    if (v == null) return '—';
    if (v is String) return v.isEmpty ? '—' : v;
    if (v is List) return v.isEmpty ? '[]' : '[${v.length} items]';
    if (v is Map)  return v.isEmpty ? '{}' : '{${v.length} fields}';
    return v.toString();
  }

  String _camelToLabel(String s) {
    return s
        .replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m.group(0)}')
        .replaceAll('_', ' ')
        .toLowerCase()
        .trim();
  }

  void _openClOpinionScreen(int id, Map<String, dynamic> metadata) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ClOpinionScreen(opinionId: id, metadata: metadata),
      ),
    );
  }

  void _openClCaseDetails(Map<String, dynamic> data) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ClCaseDetailsScreen(data: data),
      ),
    );
  }
}

class _ClOpinionScreen extends StatefulWidget {
  final int opinionId;
  final Map<String, dynamic> metadata;
  const _ClOpinionScreen({required this.opinionId, required this.metadata});

  @override
  State<_ClOpinionScreen> createState() => _ClOpinionScreenState();
}

class _ClOpinionScreenState extends State<_ClOpinionScreen> {
  _ApiResult _res = const _ApiResult.loading();

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      final response = await http.get(Uri.parse('$_kBase/cl/opinion/${widget.opinionId}'));
      if (response.statusCode == 200) {
        setState(() => _res = _ApiResult.success(jsonDecode(response.body)));
      } else {
        setState(() => _res = const _ApiResult.error('Failed to load opinion'));
      }
    } catch (e) {
      setState(() => _res = _ApiResult.error(e.toString()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: const Text('Case Opinion', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_res.loading) return const Center(child: CircularProgressIndicator(color: Color(0xFFE8D44D)));
    if (_res.error != null) return Center(child: Text(_res.error!, style: const TextStyle(color: Colors.red)));
    if (!_res.success || _res.data == null) return const Center(child: Text('No data found'));

    final rawText = (_res.data['plain_text'] ?? '').toString();
    
    // Combine fetched data with passed metadata for maximum richness
    final meta = widget.metadata;
    final caseTitle = meta['caseName'] ?? meta['caseNameFull'] ?? _res.data['caseName'] ?? 'Unknown Case';
    final caseFull = meta['caseNameFull'] ?? '';
    
    final court = meta['court'] ?? _res.data['court'] ?? 'N/A';
    final date = meta['dateFiled'] ?? _res.data['dateFiled'] ?? 'N/A';
    final judge = meta['judge'] ?? _res.data['judge'] ?? 'N/A';
    
    final citationsList = meta['citation'] is List ? (meta['citation'] as List) : [];
    final citationStr = citationsList.isNotEmpty ? citationsList.join(', ') : (meta['citation']?.toString() ?? _res.data['citation'] ?? 'N/A');
    
    final docket = meta['docketNumber'] ?? _res.data['docketNumber'] ?? 'N/A';
    final status = meta['status'] ?? _res.data['status'] ?? 'Published';
    
    final courtType = _res.data['courtType'] ?? 'N/A';
    final jurisdiction = meta['court_jurisdiction'] ?? _res.data['jurisdiction'] ?? 'N/A';
    final citeCount = meta['citeCount']?.toString() ?? _res.data['citeCount']?.toString() ?? '0';

    if (rawText.isEmpty) {
       return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
         const Text('Full opinion not available.', style: TextStyle(color: Colors.grey, fontSize: 16)),
         const SizedBox(height: 8),
         const Text('Try opening original source.', style: TextStyle(color: Colors.grey, fontSize: 14)),
         const SizedBox(height: 24),
         _clCaseSourceButton(),
       ]));
    }

    final pages = _res.data['page_count'] ?? 0;
    final pdf = _res.data['download_url'] ?? '';

    final paragraphs = _processText(rawText);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('US COURT PRECEDENT', style: TextStyle(color: Color(0xFFE8D44D), fontSize: 12, fontWeight: FontWeight.w900)),
              Text('$pages Pages', style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF2E2E2E)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(caseTitle, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.3)),
                if (caseFull.isNotEmpty && caseFull != caseTitle)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(caseFull, style: const TextStyle(color: Colors.grey, fontSize: 13, fontStyle: FontStyle.italic)),
                  ),
                const SizedBox(height: 16),
                _headerMetaRow(Icons.account_balance_rounded, court),
                _headerMetaRow(Icons.calendar_today_rounded, date),
                _headerMetaRow(Icons.person_rounded, judge),
                _headerMetaRow(Icons.format_quote_rounded, citationStr),
                _headerMetaRow(Icons.tag_rounded, 'DOCKET: $docket'),
                _headerMetaRow(Icons.info_outline_rounded, 'STATUS: $status'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.2,
            children: [
              _infoCard('Court Type', courtType, Icons.gavel_rounded),
              _infoCard('Jurisdiction', jurisdiction, Icons.public_rounded),
              _infoCard('Citations', citeCount, Icons.format_list_numbered_rounded),
              _infoCard('Year', date.split('-')[0], Icons.event_note_rounded),
            ],
          ),
          const SizedBox(height: 40),
          ...paragraphs.map((p) => _paragraphWidget(p)),
          if (pdf.isNotEmpty) ...[
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openUrl(pdf),
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('DOWNLOAD PDF VERSION', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE8D44D),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _clCaseSourceButton() {
     final absUrl = _res.data?['absolute_url'] ?? '';
     if (absUrl.isEmpty) return const SizedBox.shrink();
     final url = absUrl.startsWith('http') ? absUrl : 'https://www.courtlistener.com$absUrl';
     return OutlinedButton(
       onPressed: () => _openUrl(url),
       style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFE8D44D), side: const BorderSide(color: Color(0xFFE8D44D))),
       child: const Text('View on CourtListener'),
     );
  }

  Widget _headerMetaRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.grey, fontSize: 13))),
        ],
      ),
    );
  }

  Widget _infoCard(String label, String val, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2E2E2E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(children: [
            Icon(icon, color: const Color(0xFFE8D44D), size: 14),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
          ]),
          const SizedBox(height: 6),
          Text(val, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold), 
               maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _paragraphWidget(String text) {
    if (text.startsWith("__HEADER__")) {
      final content = text.replaceFirst("__HEADER__\n", "");
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        margin: const EdgeInsets.only(bottom: 32),
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF2E2E2E)),
        ),
        child: Text(
          content,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFE8D44D),
            fontSize: 14,
            fontWeight: FontWeight.bold,
            height: 1.6,
            letterSpacing: 1.2,
          ),
        ),
      );
    }

    final headers = ['OPINION', 'STATEMENT OF THE CASE', 'FACTS', 'ANALYSIS', 'CONCLUSION', 'ORDER', 'JUDGMENT', 'MEMORANDUM'];
    bool isSection = text.length < 100 && (
      headers.any((h) => text.contains(h)) ||
      text == text.toUpperCase()
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: SelectableText(
        text,
        style: TextStyle(
          color: isSection ? const Color(0xFFE8D44D) : Colors.white.withValues(alpha: 0.9),
          fontSize: isSection ? 19 : 15,
          fontWeight: isSection ? FontWeight.bold : FontWeight.normal,
          height: 1.7,
        ),
      ),
    );
  }

  List<String> _processText(String raw) {
    if (raw.isEmpty) return [];
    
    String clean = raw
        .replaceAll(RegExp(r'^[ \t]*[)\]\-—_][ \t]*$', multiLine: true), '')
        .replaceAll(RegExp(r' {2,}'), ' ');

    List<String> rawLines = clean.split('\n');
    List<String> structured = [];
    String headerBuffer = '';
    
    for (var line in rawLines) {
       String trimmed = line.trim();
       if (trimmed.length < 60 && trimmed == trimmed.toUpperCase() && trimmed.isNotEmpty) {
         headerBuffer += (headerBuffer.isEmpty ? "" : "\n") + trimmed;
       } else {
         if (headerBuffer.isNotEmpty) {
           structured.add("__HEADER__\n$headerBuffer");
           headerBuffer = '';
         }
         if (trimmed.isNotEmpty) structured.add(trimmed);
       }
    }
    if (headerBuffer.isNotEmpty) structured.add("__HEADER__\n$headerBuffer");

    String rejoined = structured.join('\n');
    List<String> blocks = rejoined.split(RegExp(r'\n\s*\n'));
    
    List<String> processed = [];
    for (var block in blocks) {
      if (block.startsWith("__HEADER__")) {
        processed.add(block);
        continue;
      }
      
      List<String> lines = block.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
      String currentParagraph = '';
      for (int i = 0; i < lines.length; i++) {
        String line = lines[i];
        currentParagraph += line;
        if (i < lines.length - 1) {
          String nextLine = lines[i + 1];
          bool nextStartsLower = nextLine.isNotEmpty && 
              nextLine[0] == nextLine[0].toLowerCase() && 
              RegExp(r'[a-z]').hasMatch(nextLine[0]);
          bool isHeader = line.length < 30 || line == line.toUpperCase() || line.endsWith(':');
          if (nextStartsLower || (!isHeader && line.length > 20)) {
            currentParagraph += ' ';
          } else {
            currentParagraph += '\n';
          }
        }
      }
      processed.add(currentParagraph.trim());
    }
    
    return processed.where((p) => p.length > 2).toList();
  }

  Future<void> _openUrl(String url) async {
    if (url.isEmpty) return;
    try {
      final uri = Uri.parse(url);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }
}

class _ClCaseDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  const _ClCaseDetailsScreen({required this.data});

  @override
  Widget build(BuildContext context) {
    final caseName = data['caseName'] ?? 'Unknown Case';
    final caseFull = data['caseNameFull'] ?? '';
    final absUrl = data['absolute_url'] ?? '';
    final url = absUrl.startsWith('http') ? absUrl : 'https://www.courtlistener.com$absUrl';
    
    final opinions = (data['opinions'] as List?) ?? [];
    
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        title: const Text('Case Summary', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.open_in_new, color: Color(0xFFE8D44D)),
            onPressed: () => _openUrl(url),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(caseName, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, height: 1.2)),
            if (caseFull.isNotEmpty && caseFull != caseName)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(caseFull, style: const TextStyle(color: Colors.grey, fontSize: 14, fontStyle: FontStyle.italic)),
              ),
            const SizedBox(height: 32),
            _sectionHeader('PRIMARY IDENTIFICATION'),
            _detailRow('Court', data['court']),
            _detailRow('Court Citation', data['court_citation_string']),
            _detailRow('Court ID', data['court_id']),
            _detailRow('Jurisdiction', data['court_jurisdiction']),
            _detailRow('Docket Number', data['docketNumber']),
            _detailRow('Docket ID', data['docket_id']),
            _detailRow('Cluster ID', data['cluster_id']),
            
            const SizedBox(height: 24),
            _sectionHeader('LIFECYCLE & DATES'),
            _detailRow('Date Filed', data['dateFiled']),
            _detailRow('Date Argued', data['dateArgued']),
            _detailRow('Date Reargued', data['dateReargued']),
            _detailRow('Reargument Denied', data['dateReargumentDenied']),
            _detailRow('Status', data['status']),
            
            const SizedBox(height: 24),
            _sectionHeader('JUDICIAL INFO'),
            _detailRow('Judge(s)', data['judge']),
            _detailRow('Attorney(s)', data['attorney']),
            
            const SizedBox(height: 24),
            _sectionHeader('CITATIONS & CLASSIFICATION'),
            _detailRow('Citations', data['citation'] is List ? (data['citation'] as List).join(', ') : data['citation']),
            _detailRow('Citation Count', data['citeCount']),
            _detailRow('Lexis Citation', data['lexisCite']),
            _detailRow('Neutral Citation', data['neutralCite']),
            _detailRow('Suit Nature', data['suitNature']),
            _detailRow('Source', data['source']),
            _detailRow('Posture', data['posture']),
            _detailRow('Procedural History', data['procedural_history']),
            
            if (opinions.isNotEmpty) ...[
              const SizedBox(height: 32),
              _sectionHeader('AVAILABLE OPINIONS (${opinions.length})'),
              const SizedBox(height: 16),
              ...opinions.map((op) => _opinionMiniCard(context, op)),
            ],
            
            const SizedBox(height: 40),
            Center(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _openUrl(url),
                  icon: const Icon(Icons.launch_rounded),
                  label: const Text('View Original Source'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE8D44D),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          const Icon(Icons.label_important_outline, color: Color(0xFFE8D44D), size: 16),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(color: Color(0xFFE8D44D), fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        ],
      ),
    );
  }

  Widget _detailRow(String label, dynamic val) {
    final v = val?.toString() ?? '';
    if (v.isEmpty || v == 'null' || v == 'N/A') return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ),
          Expanded(
            child: Text(v, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  Widget _opinionMiniCard(BuildContext context, dynamic op) {
    final id = op['id'];
    final snippet = (op['snippet'] ?? 'No preview available').toString().replaceAll('<b>', '').replaceAll('</b>', '');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2E2E2E)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Opinion ID: $id', style: const TextStyle(color: Color(0xFFE8D44D), fontSize: 12, fontWeight: FontWeight.bold)),
              const Icon(Icons.description_outlined, color: Colors.grey, size: 16),
            ],
          ),
          const SizedBox(height: 12),
          Text(snippet, 
               style: const TextStyle(color: Colors.grey, fontSize: 12, height: 1.4),
               maxLines: 3, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _ClOpinionScreen(opinionId: id is int ? id : int.parse(id.toString()), metadata: data),
                  ),
                );
              },
              child: const Text('Read Full Opinion', style: TextStyle(color: Color(0xFFE8D44D), fontSize: 12, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  void _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
