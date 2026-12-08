import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../core/hive_service.dart';
import '../../core/auth_service.dart';
import '../../core/api_service.dart';
import '../../models/marketplace_case.dart';
import '../../theme/app_theme.dart';

class PostCaseScreen extends StatefulWidget {
  const PostCaseScreen({super.key});

  @override
  State<PostCaseScreen> createState() => _PostCaseScreenState();
}

class _PostCaseScreenState extends State<PostCaseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl       = TextEditingController();
  final _descCtrl        = TextEditingController();
  final _postedByCtrl    = TextEditingController();
  String _category = 'Criminal';

  final List<String> _categories = [
    'Criminal', 'Civil', 'Property', 'Family', 'Tax', 'Cybercrime', 'Environmental', 'Corporate',
  ];

  @override
  void initState() {
    super.initState();
    _prefillUser();
  }

  Future<void> _prefillUser() async {
    final loggedIn = await AuthService().isLoggedIn;
    if (!loggedIn) return;
    try {
      final user = await ApiService().getMe();
      if (mounted) {
        _postedByCtrl.text = user['full_name'] ?? user['name'] ?? user['email'] ?? '';
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _postedByCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final c = MarketplaceCase(
      caseId: const Uuid().v4(),
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _category,
      postedBy: _postedByCtrl.text.trim().isEmpty ? 'Anonymous' : _postedByCtrl.text.trim(),
      postedAt: DateTime.now(),
      responses: [],
      status: 'open',
    );

    HiveService.marketplaceBox.put(c.caseId, c);

    Fluttertoast.showToast(
      msg: 'Case posted successfully!',
      backgroundColor: AppColors.success,
      textColor: Colors.white,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(title: const Text('Post Your Case')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                  labelText: 'Case Title *',
                  prefixIcon: Icon(Icons.title_rounded)),
              validator: (v) =>
                  v == null || v.trim().length < 5 ? 'Title must be at least 5 characters' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category_rounded)),
              items: _categories.map((c) =>
                  DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descCtrl,
              maxLines: 6,
              maxLength: 3000,
              decoration: const InputDecoration(
                labelText: 'Case Description *',
                hintText: 'Describe your legal situation in detail...',
                alignLabelWithHint: true,
              ),
              validator: (v) =>
                  v == null || v.trim().length < 20
                      ? 'Description must be at least 20 characters'
                      : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _postedByCtrl,
              decoration: const InputDecoration(
                  labelText: 'Posted By',
                  hintText: 'Your name (optional)',
                  prefixIcon: Icon(Icons.person_outline_rounded)),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.send_rounded),
                label: const Text('Post Case'),
                onPressed: _submit,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'Your case will be visible to lawyers in the marketplace.',
                style: GoogleFonts.inter(fontSize: 12, color: AppColors.mutedText),
                textAlign: TextAlign.center,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
