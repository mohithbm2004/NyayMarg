import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../core/api_service.dart';
import '../../core/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/shimmer_box.dart';
import '../jc/live_api_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Map<String, dynamic>? _user;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  final _nameCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      // Add a higher level timeout to ensure we never get stuck
      final user = await ApiService().getMe().timeout(const Duration(seconds: 15));
      
      if (mounted) {
        setState(() {
          _user = user;
          _nameCtrl.text = user['full_name'] ?? user['name'] ?? '';
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = e.toString().contains('ApiException') 
              ? e.toString().split(':').last.trim() 
              : 'Failed to load profile. Please tap to retry.';
        });
      }
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    setState(() => _saving = true);
    try {
      await ApiService().updateProfile(_nameCtrl.text.trim());
      Fluttertoast.showToast(
          msg: 'Profile updated!',
          backgroundColor: AppColors.success,
          textColor: Colors.white);
    } catch (e) {
      Fluttertoast.showToast(
          msg: e.toString(),
          backgroundColor: AppColors.danger,
          textColor: Colors.white);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(title: const Text('Settings')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: ShimmerList(count: 4),
      );
    }

    if (_error != null && _user == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.danger),
              const SizedBox(height: 16),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(color: AppColors.secondaryText),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Profile card
        AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Profile', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 16),
            Row(children: [
              Container(
                width: 56, height: 56,
                decoration: const BoxDecoration(
                    color: AppColors.accentLight, shape: BoxShape.circle),
                child: Center(
                  child: Text(
                    (_nameCtrl.text.isNotEmpty ? _nameCtrl.text[0] : 'U')
                        .toUpperCase(),
                    style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_nameCtrl.text.isEmpty ? 'User' : _nameCtrl.text,
                      style: Theme.of(context).textTheme.titleSmall),
                  if (_user?['email'] != null)
                    Text(_user!['email'].toString(),
                        style: Theme.of(context).textTheme.bodySmall),
                  if (_user?['role'] != null)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                          color: AppColors.accentLight,
                          borderRadius: BorderRadius.circular(10)),
                      child: Text(
                        (_user!['role'] as String).toUpperCase(),
                        style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent),
                      ),
                    ),
                ]),
              ),
            ]),
            const SizedBox(height: 16),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline_rounded)),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(
                        height: 18, width: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Save Changes'),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),

        // App section
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(children: [
            _tile(
              icon: Icons.history_rounded,
              title: 'Judicial Intelligence',
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const LiveApiScreen())),
            ),
            const Divider(height: 1, indent: 56),
            _tile(
              icon: Icons.info_outline_rounded,
              title: 'About NyayMarg',
              onTap: () => _showAbout(),
            ),
          ]),
        ),
        const SizedBox(height: 12),

        // Sign out
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: _tile(
            icon: Icons.logout_rounded,
            title: 'Sign Out',
            iconColor: AppColors.danger,
            titleColor: AppColors.danger,
            onTap: () => _confirmSignOut(),
          ),
        ),

        const SizedBox(height: 32),
        Center(
          child: Text(
            'NyayMarg v1.0.0\nPowered by AI • Made for India',
            style: GoogleFonts.inter(fontSize: 11, color: AppColors.mutedText),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? titleColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor ?? AppColors.secondaryText, size: 22),
      title: Text(title,
          style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: titleColor ?? AppColors.primaryText)),
      trailing: const Icon(Icons.chevron_right_rounded,
          size: 18, color: AppColors.mutedText),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    );
  }

  void _showAbout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('About NyayMarg'),
        content: Text(
          'NyayMarg is an AI-powered legal intelligence platform for India.\n\n'
          'It provides predictive analytics on court outcomes, '
          'legal precedent search, court explorer, and a marketplace '
          'to connect clients with lawyers.',
          style: GoogleFonts.inter(fontSize: 13, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              AuthService().logout(context);
            },
            child: Text('Sign Out',
                style: GoogleFonts.inter(color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}
