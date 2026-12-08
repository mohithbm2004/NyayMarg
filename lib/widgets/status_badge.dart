import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    final lower = status.toLowerCase();

    if (lower.contains('pending') || lower.contains('moderate')) {
      color = AppColors.warning;
    } else if (lower.contains('decided') || lower.contains('favorable') || lower.contains('low')) {
      color = AppColors.success;
    } else if (lower.contains('dismissed') || lower.contains('unfavorable') || lower.contains('high')) {
      color = AppColors.danger;
    } else {
      color = AppColors.secondaryText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
