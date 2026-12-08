import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/api_service.dart';
import '../../core/exceptions.dart';
import '../../core/auth_service.dart';
import '../../theme/app_theme.dart';
import 'register_screen.dart';

/// LoginScreen
/// Backend: POST /api/v1/auth/login
/// Payload : { "email": String, "password": String }
/// Response: { "access_token": String, "refresh_token": String,
///             "token_type": "bearer", "user": {...} }
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey  = GlobalKey<FormState>();
  final _email    = TextEditingController();
  final _password = TextEditingController();

  bool    _loading = false;
  bool    _obscure = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // ── Backend call ──────────────────────────────────────────────────────────
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });

    try {
      // ApiService.login sends { email, password } to /api/v1/auth/login
      final res = await ApiService().login(
        _email.text.trim(),
        _password.text,
      );

      final token = res['access_token']?.toString() ?? '';
      if (token.isEmpty) throw Exception('Server did not return a token');

      await AuthService().saveToken(token);
      if (res['user'] != null) {
        await AuthService().saveUser(res['user'] as Map<String, dynamic>);
      }
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/dashboard');

    } on ApiException catch (e) {
      // Backend sends 401 "Invalid credentials" on bad login
      if (!mounted) return;
      setState(() {
        _error   = e.message;         // show exact backend message
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error   = 'Connection error — please check your network';
        _loading = false;
      });
    }
  }

  // ── UI ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pageBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 72),

              // ── Brand ────────────────────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 80, height: 80,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          blurRadius: 32, offset: const Offset(0, 16))],
                      ),
                      child: const Icon(
                        Icons.shield_rounded, color: AppColors.secondary, size: 34),
                    ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),

                    const SizedBox(height: 20),

                    Text('NyayMarg',
                        style: GoogleFonts.outfit(
                          fontSize: 36, fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary, letterSpacing: -1))
                      .animate().fadeIn(delay: 200.ms),

                    const SizedBox(height: 6),

                    Text('AI-POWERED LEGAL INTELLIGENCE',
                        style: GoogleFonts.inter(
                          fontSize: 10, fontWeight: FontWeight.w800,
                          color: AppColors.primary, letterSpacing: 2.5))
                      .animate().fadeIn(delay: 300.ms),
                  ],
                ),
              ),

              const SizedBox(height: 56),

              // ── Heading ──────────────────────────────────────────────────
              Text('Welcome Back',
                  style: GoogleFonts.outfit(
                    fontSize: 26, fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary))
                .animate().fadeIn(delay: 350.ms).moveY(begin: 10, end: 0),

              const SizedBox(height: 4),

              Text('Sign in to access your legal dashboard',
                  style: GoogleFonts.inter(
                    fontSize: 14, color: AppColors.textSecondary))
                .animate().fadeIn(delay: 400.ms),

              const SizedBox(height: 32),

              // ── Form ─────────────────────────────────────────────────────
              Form(
                key: _formKey,
                child: Column(
                  children: [

                    // Email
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
                        if (v == null || v.trim().isEmpty) return 'Email is required';
                        if (!RegExp(r'^[\w.+\-]+@[\w\-]+\.[\w.]+$')
                            .hasMatch(v.trim())) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                    ).animate().fadeIn(delay: 450.ms).moveX(begin: -15, end: 0),

                    const SizedBox(height: 20),

                    // Password
                    TextFormField(
                      controller: _password,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _login(),
                      style: GoogleFonts.inter(
                        fontSize: 14, fontWeight: FontWeight.w600),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(
                          Icons.lock_person_rounded, size: 20),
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
                        if (v == null || v.isEmpty) return 'Password is required';
                        return null;
                      },
                    ).animate().fadeIn(delay: 500.ms).moveX(begin: -15, end: 0),

                    const SizedBox(height: 6),

                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},  // forgot-password placeholder
                        child: Text('Forgot password?',
                            style: GoogleFonts.inter(
                              fontSize: 12, fontWeight: FontWeight.w600,
                              color: AppColors.primary)),
                      ),
                    ).animate().fadeIn(delay: 550.ms),

                    // Error banner
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.25)),
                        ),
                        child: Row(children: [
                          const Icon(Icons.error_outline_rounded,
                              color: AppColors.error, size: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(_error!,
                                style: GoogleFonts.inter(
                                  fontSize: 12, color: AppColors.error,
                                  fontWeight: FontWeight.w500)),
                          ),
                        ]),
                      ).animate().shake(),
                      const SizedBox(height: 8),
                    ],

                    const SizedBox(height: 28),

                    // Submit
                    SizedBox(
                      width: double.infinity, height: 54,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _login,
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
                                  color: AppColors.secondary, strokeWidth: 2))
                            : Text('SIGN IN',
                                style: GoogleFonts.outfit(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1)),
                      ),
                    ).animate().fadeIn(delay: 600.ms).moveY(begin: 10, end: 0),

                    const SizedBox(height: 28),

                    // Sign-up link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("New to NyayMarg?",
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: AppColors.textSecondary)),
                        TextButton(
                          onPressed: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const RegisterScreen())),
                          child: Text('Create Account',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary)),
                        ),
                      ],
                    ).animate().fadeIn(delay: 700.ms),

                    // Guest access
                    TextButton(
                      onPressed: () =>
                          Navigator.pushReplacementNamed(context, '/dashboard'),
                      child: Text('Continue as Guest',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: AppColors.textSecondary
                                .withValues(alpha: 0.5),
                            decoration: TextDecoration.underline)),
                    ).animate().fadeIn(delay: 800.ms),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
