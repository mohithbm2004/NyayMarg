// ─────────────────────────────────────────────
//  NyayMarg – Shared Widget Components
// ─────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/state_models.dart';
import '../theme/app_theme.dart';

// ── Design Tokens ──────────────────────────────────────────────────────────────
class NyayColors {
  static const Color surface = AppColors.pageBg;
  static const Color canvas = AppColors.cardBg;
  static const Color navy = AppColors.primary;
  static const Color navyLight = AppColors.primaryDark;
  static const Color gold = AppColors.secondary;
  static const Color slate = AppColors.textPrimary;
  static const Color slateLight = AppColors.textSecondary;
  static const Color border = AppColors.border;
  static const Color divider = AppColors.border;
  static const Color primary = AppColors.primary;
  static const Color secondary = AppColors.secondary;
  static const Color inputBg = AppColors.inputBg;
  static const Color pageBg = AppColors.pageBg;
  static const Color textPrimary = AppColors.textPrimary;
  static const Color textSecondary = AppColors.textSecondary;
  static const Color textMuted = AppColors.textMuted;
  static const Color cardBg = AppColors.cardBg;
  static const Color primaryDark = AppColors.primaryDark;
  static const Color success = AppColors.success;
  static const Color danger = AppColors.danger;

  // Risk Tokens
  static const Color lowRisk = Color(0xFF276749);
  static const Color lowRiskBg = Color(0xFFEBF7F0);
  static const Color modRisk = Color(0xFF92400E);
  static const Color modRiskBg = Color(0xFFFEF3C7);
  static const Color highRisk = Color(0xFF9B1C1C);
  static const Color highRiskBg = Color(0xFFFEE2E2);
}

class NyayTypography {
  static const String fontFamily = 'Inter';

  static TextStyle screenTitle = GoogleFonts.outfit(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle sectionTitle = GoogleFonts.outfit(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static TextStyle label = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    color: AppColors.textSecondary,
    letterSpacing: 1.0,
  );

  static TextStyle value = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static TextStyle bodySmall = GoogleFonts.inter(
    fontSize: 13,
    color: AppColors.textPrimary,
    height: 1.5,
  );

  static TextStyle caption = GoogleFonts.inter(
    fontSize: 12,
    color: AppColors.textSecondary,
  );
}

// ── Core Components ────────────────────────────────────────────────────────────

class SectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget child;

  const SectionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppColors.secondary, size: 18),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: NyayTypography.sectionTitle.copyWith(color: theme.colorScheme.onPrimary)),
                      const SizedBox(height: 2),
                      Text(subtitle,
                          style: NyayTypography.caption.copyWith(color: theme.colorScheme.onPrimary.withValues(alpha: 0.6))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: child,
          ),
        ],
      ),
    );
  }
}

class FetchButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool loading;
  final IconData? icon;

  const FetchButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.secondary,
          foregroundColor: theme.colorScheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: loading
            ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: theme.colorScheme.primary))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[Icon(icon!, size: 18), const SizedBox(width: 8)],
                  Text(label, style: GoogleFonts.outfit(fontWeight: FontWeight.w700)),
                ],
              ),
      ),
    );
  }
}

class NyayTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int? maxLines;

  const NyayTextField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      style: NyayTypography.value.copyWith(color: Theme.of(context).colorScheme.onSurface),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
        hintText: hint,
        filled: true,
        fillColor: Theme.of(context).inputDecorationTheme.fillColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
    );
  }
}

class NyayDropdown extends StatelessWidget {
  final String? value;
  final String label;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const NyayDropdown({
    super.key,
    required this.value,
    required this.label,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: (value == null || value!.isEmpty) ? null : value,
      onChanged: onChanged,
      style: NyayTypography.value.copyWith(color: Theme.of(context).colorScheme.onSurface),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
        filled: true,
        fillColor: Theme.of(context).inputDecorationTheme.fillColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      ),
      isExpanded: true,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
    );
  }
}

class ResultStateWrapper extends StatelessWidget {
  final SectionState state;
  final String? errorMessage;
  final Widget Function() onSuccess;

  const ResultStateWrapper({
    super.key,
    required this.state,
    this.errorMessage,
    required this.onSuccess,
  });

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case SectionState.idle:
        return const Center(child: Text('Idle'));
      case SectionState.loading:
        return const Center(child: CircularProgressIndicator());
      case SectionState.error:
        return Center(child: Text(errorMessage ?? 'Error', style: const TextStyle(color: Colors.red)));
      case SectionState.success:
        return onSuccess();
    }
  }
}

class RiskBadge extends StatelessWidget {
  final String riskCategory;

  const RiskBadge({super.key, required this.riskCategory});

  @override
  Widget build(BuildContext context) {
    Color bg, fg;
    IconData icon;
    final lower = riskCategory.toLowerCase();
    
    if (lower.contains('high')) {
      bg = NyayColors.highRiskBg;
      fg = NyayColors.highRisk;
      icon = Icons.warning_rounded;
    } else if (lower.contains('moderate')) {
      bg = NyayColors.modRiskBg;
      fg = NyayColors.modRisk;
      icon = Icons.info_rounded;
    } else {
      bg = NyayColors.lowRiskBg;
      fg = NyayColors.lowRisk;
      icon = Icons.check_circle_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 6),
          Text(riskCategory, style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: fg)),
        ],
      ),
    );
  }
}

class KVRow extends StatelessWidget {
  final String label;
  final String value;
  final bool last;

  const KVRow({super.key, required this.label, required this.value, this.last = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(children: [
        Row(children: [
          Expanded(child: Text(label.toUpperCase(), style: NyayTypography.label.copyWith(color: Theme.of(context).textTheme.bodySmall?.color))),
          Expanded(child: Text(value, style: NyayTypography.value.copyWith(color: Theme.of(context).colorScheme.onSurface))),
        ]),
        if (!last) Divider(height: 24, color: Theme.of(context).dividerColor),
      ]),
    );
  }
}

class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;

  const StatCard({super.key, required this.label, required this.value, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: NyayTypography.label.copyWith(color: Theme.of(context).textTheme.bodySmall?.color)),
          const SizedBox(height: 8),
          Text(value, style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: color ?? Theme.of(context).colorScheme.onSurface)),
        ],
      ),
    );
  }
}

class NyaySectionDivider extends StatelessWidget {
  const NyaySectionDivider({super.key});
  @override
  Widget build(BuildContext context) => const Divider(height: 48);
}
