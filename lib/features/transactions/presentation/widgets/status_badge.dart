import 'package:flutter/material.dart';
import 'package:orbit_investment_tracker/core/constants/app_colors.dart';
import 'package:orbit_investment_tracker/core/utils/formatters.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toUpperCase();
    final (Color bg, Color fg, String label) = switch (normalized) {
      'SUCCESS' => (
        AppColors.gainGreen.withValues(alpha: 0.14),
        AppColors.gainGreen,
        'SUCCESSFUL',
      ),
      'PENDING' => (
        AppColors.pendingAmber.withValues(alpha: 0.16),
        AppColors.pendingAmber,
        'PENDING',
      ),
      'FAILED' => (
        AppColors.lossRed.withValues(alpha: 0.14),
        AppColors.lossRed,
        'FAILED',
      ),
      _ => (
        Colors.grey.withValues(alpha: 0.15),
        Colors.grey.shade700,
        Formatters.transactionStatusLabel(status).toUpperCase(),
      ),
    };

    return Semantics(
      label: 'Status $label',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
      ),
    );
  }
}
