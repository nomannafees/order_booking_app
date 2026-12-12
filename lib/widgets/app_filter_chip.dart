
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class AppFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,

      // Reduce internal spacing
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 2,
      ),
      labelPadding: const EdgeInsets.symmetric(
        horizontal: 4,
        vertical: 0,
      ),

      // Control chip height
      visualDensity: const VisualDensity(
        horizontal: -2,
        vertical: -2,
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,

      // Border
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      side: BorderSide(
        color: AppColors.primary.withValues(alpha: 0.12),
        width: selected ? 1.3 : 1,
      ),

      // Selected background
      selectedColor: AppColors.primary.withValues(alpha: 0.12),
      backgroundColor: Theme.of(context).cardColor,

      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.primaryDark : null,
      ),

      onSelected: (_) => onTap(),
    );
  }
}
