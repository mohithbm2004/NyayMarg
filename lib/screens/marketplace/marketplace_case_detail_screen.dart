import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../core/hive_service.dart';
import '../../core/auth_service.dart';
import '../../core/api_service.dart';
import '../../models/marketplace_case.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/empty_state.dart';

class MarketplaceCaseDetailScreen extends StatefulWidget {
  final String caseId;
  const MarketplaceCaseDetailScreen({super.key, required this.caseId});

  @override
  State<MarketplaceCaseDetailScreen> createState() =>
      _MarketplaceCaseDetailScreenState();
}

class _MarketplaceCaseDetailScreenState extends State<MarketplaceCaseDetailScreen> {
  MarketplaceCase? _case;
  String _currentUserName = '';

  @override
  void initState() {
    super.initState();
    _case = HiveService.marketplaceBox.get(widget.caseId);
    _loadUser();
  }

  Future<void> _loadUser() async {
    final loggedIn = await AuthService().isLoggedIn;
    if (!loggedIn) return;
    try {
      final user = await ApiService().getMe();
      if (mounted) {
        setState(() {
          _currentUserName = user['full_name'] ?? user['name'] ?? user['email'] ?? '';
        });
      }
    } catch (_) {}
  }

  void _closeCase() {
    if (_case == null) return;
    _case!.status = 'closed';
    _case!.save();
    setState(() {});
    Fluttertoast.showToast(
      msg: 'Case status updated to Closed',
      backgroundColor: AppColors.secondaryText,
      textColor: Colors.white,
    );
  }

  void _showRespondSheet() {
    final nameCtrl = TextEditingController(
      text: _currentUserName.isNotEmpty
          ? (_currentUserName.toLowerCase().contains('adv')
              ? _currentUserName
              : 'Adv. $_currentUserName')
          : '',
    );
    final msgCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.pageBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.gavel_rounded, color: AppColors.accent),
                  const SizedBox(width: 8),
                  Text(
                    'Submit Legal Proposal / Bid',
                    style: GoogleFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Provide your counsel advice, estimated timeframe & fee structure.',
                style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Lawyer / Counsel Name *',
                  hintText: 'e.g. Adv. Rajesh Sharma',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: msgCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Legal Counsel Proposal & Strategy *',
                  hintText: 'Describe your approach, relevant experience, and next steps for the client...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Submit Legal Proposal'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.secondary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    if (msgCtrl.text.trim().isEmpty) {
                      Fluttertoast.showToast(msg: 'Please enter a proposal message');
                      return;
                    }
                    final lawyerName = nameCtrl.text.trim().isEmpty
                        ? 'Advocate Counsel'
                        : nameCtrl.text.trim();

                    _case!.responses.add(MarketplaceResponse(
                      lawyerName: lawyerName,
                      message: msgCtrl.text.trim(),
                      respondedAt: DateTime.now(),
                    ));
                    _case!.save();
                    Navigator.pop(context);
                    setState(() {});
                    Fluttertoast.showToast(
                      msg: 'Legal proposal submitted to client!',
                      backgroundColor: AppColors.success,
                      textColor: Colors.white,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
    if (_case == null) {
      return const Scaffold(body: Center(child: Text('Case not found')));
    }
    final c = _case!;

    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        title: Text(c.title, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Case Overview Card
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        c.category.toUpperCase(),
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondary,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge(status: c.status == 'open' ? 'Open' : 'Closed'),
                    const Spacer(),
                    if (c.status == 'open')
                      TextButton.icon(
                        onPressed: _closeCase,
                        icon: const Icon(Icons.check_circle_outline, size: 14, color: AppColors.danger),
                        label: Text(
                          'Mark Closed',
                          style: GoogleFonts.inter(color: AppColors.danger, fontSize: 12),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  c.title,
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.person_pin_rounded, size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      'Posted by ${c.postedBy}  ·  ${_relTime(c.postedAt)}',
                      style: GoogleFonts.inter(fontSize: 12, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Description Card
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Case Details & Legal Requirement',
                  style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
                const SizedBox(height: 10),
                SelectableText(
                  c.description,
                  style: GoogleFonts.inter(fontSize: 13, color: AppColors.textPrimary, height: 1.6),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Lawyer Bids Header
          Row(
            children: [
              const Icon(Icons.gavel_rounded, size: 18, color: AppColors.accent),
              const SizedBox(width: 8),
              Text(
                'Lawyer Proposals & Bids (${c.responses.length})',
                style: GoogleFonts.outfit(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Lawyer Responses List
          if (c.responses.isEmpty)
            const EmptyState(
              icon: Icons.forum_outlined,
              title: 'No Lawyer Bids Yet',
              subtitle: 'Qualified lawyers will review this case requirement and submit proposals here.',
            )
          else
            ...c.responses.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.verified_user_rounded, size: 14, color: AppColors.accent),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            r.lawyerName,
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent,
                              fontSize: 13,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _relTime(r.respondedAt),
                            style: GoogleFonts.inter(fontSize: 11, color: AppColors.mutedText),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        r.message,
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          color: AppColors.textPrimary,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Fluttertoast.showToast(
                              msg: 'Connecting to ${r.lawyerName}...',
                              backgroundColor: AppColors.primary,
                              textColor: Colors.white,
                            );
                          },
                          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 14),
                          label: const Text('Contact Lawyer'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.accent,
                            side: const BorderSide(color: AppColors.accent),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Lawyer Response Action CTA
          if (c.status == 'open')
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.gavel_rounded),
                label: const Text('Submit Lawyer Bid / Proposal'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.secondary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _showRespondSheet,
              ),
            ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
