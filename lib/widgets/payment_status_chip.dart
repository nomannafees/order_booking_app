import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

// Small tag: Paid (green), Partial (orange) or Unpaid (red)
class PaymentStatusChip extends StatelessWidget {
  final String status;

  const PaymentStatusChip({super.key, required this.status});

  Color get _color => switch (status) {
    'Paid' => AppColors.primary,
    'Partial' => const Color(0xFFF59E0B),
    _ => AppColors.error,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: _color),
      ),
    );
  }
}