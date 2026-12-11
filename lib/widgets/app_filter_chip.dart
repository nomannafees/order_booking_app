import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

// A rounded chip used for filters (All, In stock, With balance...)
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
      selectedColor: AppColors.primary.withValues(alpha: 0.15),
      side: BorderSide(
        color: selected ? AppColors.primary : Theme.of(context).dividerColor,
      ),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w600,
        color: selected ? AppColors.primaryDark : null,
      ),
      onSelected: (_) => onTap(),
    );
  }
}