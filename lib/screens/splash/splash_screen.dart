import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/auth_service.dart';
import '../../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
    _navigate();
  }

  Future<void> _navigate() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;
    final loggedIn = await AuthService().isLoggedIn;
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, loggedIn ? '/dashboard' : '/login');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: FadeTransition(
        opacity: _fade,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: AppColors.secondary.withValues(alpha: 0.15), width: 1.5),
                ),
                child: const Center(child: Icon(Icons.balance_rounded, color: AppColors.secondary, size: 52)),
              ),
              const SizedBox(height: 32),
              Text(
                'NyayMarg',
                style: GoogleFonts.outfit(
                  fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'PRECISION LEGAL INTELLIGENCE',
                style: GoogleFonts.inter(
                  fontSize: 10, color: AppColors.secondary, fontWeight: FontWeight.w800, letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 100),
              SizedBox(
                width: 32,
                height: 32,
                child: CircularProgressIndicator(
                  color: AppColors.secondary.withValues(alpha: 0.3),
                  strokeWidth: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

