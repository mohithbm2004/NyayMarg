import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/api_service.dart';
import '../../core/exceptions.dart';
import '../../core/auth_service.dart';
import '../../theme/app_theme.dart';
import 'login_screen.dart';

/// RegisterScreen
/// Backend: POST /api/v1/auth/register
/// Payload:
///   email     – valid email (EmailStr)
///   password  – min 8 chars, at least 1 uppercase, at least 1 digit
///   full_name – 2–200 characters
///   role      – one of: "citizen" | "lawyer" | "researcher"
///               (default: "citizen"; "admin" is NOT allowed for self-registration)
/// Response: { "access_token": String, "refresh_token": String,
///             "token_type": "bearer", "user": {...} }
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _name     = TextEditingController();   // → full_name
  final _email    = TextEditingController();   // → email
  final _password = TextEditingController();   // → password

  String  _role    = 'citizen';                // → role (default backend value)
  bool    _loading = false;
  bool    _obscure = true;
  String? _error;

  // Roles allowed by backend validator (citizen | lawyer | researcher)
  static const List<Map<String, String>> _roles = [
    {'value': 'citizen',    'label': 'Citizen'},
    {'value': 'lawyer',     'label': 'Lawyer'},
    {'value': 'researcher', 'label': 'Researcher'},
  ];

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // ── Backend call ──────────────────────────────────────────────────────────
  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    try {
      // ── Sanitize inputs exactly as the backend expects ──

      // email: lowercase + trim  (backend does: str(body.email).strip().lower())
      final email = _email.text.trim().toLowerCase();

      // full_name: trim whitespace, collapse internal spaces
      // backend runs bleach.clean() — strip any HTML chars that could cause bleach to throw
      final fullName = _name.text
          .trim()
          .replaceAll(RegExp(r'\s+'), ' ')
          .replaceAll('<', '').replaceAll('>', '')
          .replaceAll('&', '').replaceAll('"', '')
          .replaceAll("'", '').replaceAll('`', '');

      // password: bcrypt limit is 72 BYTES not characters
      // encode to UTF-8 first, take first 72 bytes, decode back to string
      final pwdRaw   = _password.text.trim();
      final pwdBytes = List<int>.from(pwdRaw.codeUnits);
      final safeBytes = pwdBytes.length > 72 ? pwdBytes.sublist(0, 72) : pwdBytes;
      // Build string from safe bytes safely
      final safePwd = String.fromCharCodes(safeBytes);

      // role: must be exactly one of citizen|lawyer|researcher
      final role = _role; // already controlled by dropdown, always valid

      // ── Send to backend ──
      final res = await ApiService().register(email, safePwd, fullName, role);

      final token = res['access_token']?.toString() ?? '';
      if (token.isEmpty) throw Exception('Server did not return a token');

      await AuthService().saveToken(token);
      if (res['user'] != null) {
        await AuthService().saveUser(res['user'] as Map<String, dynamic>);
      }
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/dashboard');

    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        // Show the exact backend error (409 duplicate, 422 validation, 500 db error)
        _error   = e.message;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      // Show the actual error, not a generic message, to help debugging
      final msg = e.toString();
      setState(() {
        _error   = msg.contains('SocketException') || msg.contains('Connection')
            ? 'No internet connection — check your network'
            : 'Error: ${msg.replaceAll("Exception: ", "")}';
        _loading = false;
      });
    }
  }

  // ── Password strength (UI only, backend validates separately) ─────────────
  int _strength(String p) {
    int s = 0;
    if (p.length >= 8) s++;
    if (p.contains(RegExp(r'[A-Z]'))) s++;
    if (p.contains(RegExp(r'[0-9]'))) s++;
    if (p.contains(RegExp(r'[!@#$%^&*]'))) s++;
    return s;
  }

  // ── UI ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(
          color: AppColors.textPrimary,
          onPressed: () => Navigator.pushReplacement(
              context, MaterialPageRoute(builder: (_) => const LoginScreen())),
        ),
        title: Text('Create Account',
            style: GoogleFonts.outfit(
              fontSize: 18, fontWeight: FontWeight.w700,
              color: AppColors.textPrimary)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Icon ──────────────────────────────────────────────────
                Center(
                  child: Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        blurRadius: 24, offset: const Offset(0, 12))],
                    ),
                    child: const Icon(
                      Icons.person_add_rounded,
                      color: AppColors.secondary, size: 32),
                  ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
                ),

                const SizedBox(height: 28),

                Text('Join NyayMarg',
                    style: GoogleFonts.outfit(
                      fontSize: 26, fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary))
                  .animate().fadeIn(delay: 200.ms).moveY(begin: 10, end: 0),

                const SizedBox(height: 4),

                Text('Access India\'s AI legal intelligence platform',
                    style: GoogleFonts.inter(
                      fontSize: 14, color: AppColors.textSecondary))
                  .animate().fadeIn(delay: 280.ms),

                const SizedBox(height: 32),

                // ── Full Name (→ full_name, backend min 2, max 200) ───────
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    hintText: 'Arjun Sharma',
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Full name is required';
                    }
                    if (v.trim().length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    if (v.trim().length > 200) {
                      return 'Name must be 200 characters or less';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: 350.ms).moveX(begin: -15, end: 0),

                const SizedBox(height: 20),

                // ── Email (→ email, backend uses EmailStr / Pydantic) ─────
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autocorrect: false,
                  style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w600),
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    hintText: 'you@example.com',
                    prefixIcon: Icon(Icons.alternate_email_rounded, size: 20),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Email is required';
                    }
                    if (!RegExp(r'^[\w.+\-]+@[\w\-]+\.[\w.]+$')
                        .hasMatch(v.trim())) {
                      return 'Enter a valid email (e.g. name@domain.com)';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: 420.ms).moveX(begin: -15, end: 0),

                const SizedBox(height: 20),

                // ── Password (→ password, backend: min 8, 1 upper, 1 digit)
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => setState(() {}),
                  style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(
                      Icons.lock_outline_rounded, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20),
                      onPressed: () =>
                          setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Password is required';
                    }
                    // Mirror backend validator exactly
                    if (v.length < 8) {
                      return 'Password must be at least 8 characters';
                    }
                    if (!v.contains(RegExp(r'[A-Z]'))) {
                      return 'Password must contain at least one uppercase letter';
                    }
                    if (!v.contains(RegExp(r'[0-9]'))) {
                      return 'Password must contain at least one digit';
                    }
                    return null;
                  },
                ).animate().fadeIn(delay: 490.ms).moveX(begin: -15, end: 0),

                const SizedBox(height: 10),

                // Password strength bar (visual only)
                _StrengthBar(strength: _strength(_password.text))
                  .animate().fadeIn(delay: 530.ms),

                const SizedBox(height: 6),

                Text(
                  'Requirements: 8+ chars · one uppercase letter · one digit',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.textSecondary.withValues(alpha: 0.65)),
                ).animate().fadeIn(delay: 560.ms),

                const SizedBox(height: 24),

                // ── Role (→ role; backend allows: citizen, lawyer, researcher)
                DropdownButtonFormField<String>(
                  initialValue: _role,
                  decoration: const InputDecoration(
                    labelText: 'Professional Role',
                    prefixIcon: Icon(
                      Icons.workspace_premium_rounded, size: 20),
                  ),
                  items: _roles.map((r) => DropdownMenuItem(
                    value: r['value'],
                    child: Text(r['label']!,
                        style: GoogleFonts.inter(
                          fontSize: 14, fontWeight: FontWeight.w600)),
                  )).toList(),
                  onChanged: (v) => setState(() => _role = v!),
                ).animate().fadeIn(delay: 610.ms).moveX(begin: -15, end: 0),

                const SizedBox(height: 36),

                // ── Error banner ──────────────────────────────────────────
                if (_error != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.error_outline_rounded,
                            color: AppColors.error, size: 18),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(_error!,
                              style: GoogleFonts.inter(
                                fontSize: 12, color: AppColors.error,
                                fontWeight: FontWeight.w500, height: 1.4)),
                        ),
                      ],
                    ),
                  ).animate().shake(),
                  const SizedBox(height: 20),
                ],

                // ── Submit ────────────────────────────────────────────────
                SizedBox(
                  width: double.infinity, height: 54,
                  child: ElevatedButton(
                    onPressed: _loading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.secondary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 20, height: 20,
                            child: CircularProgressIndicator(
                              color: AppColors.secondary, strokeWidth: 2.2))
                        : Text('CREATE ACCOUNT',
                            style: GoogleFonts.outfit(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1)),
                  ),
                ).animate().fadeIn(delay: 680.ms).moveY(begin: 10, end: 0),

                const SizedBox(height: 28),

                // ── Login link ────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Already have an account?',
                        style: GoogleFonts.inter(
                          fontSize: 14, color: AppColors.textSecondary)),
                    TextButton(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const LoginScreen())),
                      child: Text('Sign In',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary)),
                    ),
                  ],
                ).animate().fadeIn(delay: 750.ms),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Password Strength Indicator ───────────────────────────────────────────────
class _StrengthBar extends StatelessWidget {
  final int strength;   // 0-4
  const _StrengthBar({required this.strength});

  @override
  Widget build(BuildContext context) {
    const colors = [
      Colors.transparent,
      AppColors.error,
      AppColors.warning,
      AppColors.warning,
      AppColors.success,
    ];
    const labels = ['', 'WEAK', 'FAIR', 'GOOD', 'STRONG'];

    return Row(children: [
      ...List.generate(4, (i) => Expanded(
        child: Container(
          height: 5,
          margin: EdgeInsets.only(right: i < 3 ? 5 : 0),
          decoration: BoxDecoration(
            color: i < strength
                ? colors[strength]
                : AppColors.border.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      )),
      const SizedBox(width: 10),
      SizedBox(
        width: 50,
        child: Text(
          strength > 0 ? labels[strength] : '',
          style: TextStyle(
            fontSize: 9, fontWeight: FontWeight.w800,
            color: colors[strength], letterSpacing: 0.6),
        ),
      ),
    ]);
  }
}
