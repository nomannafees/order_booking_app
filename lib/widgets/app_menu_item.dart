import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

PopupMenuItem<String> appMenuItem(
    String value,
    IconData icon,
    String text, {
      Color? color,
    }) {
  final itemColor = color ?? AppColors.primary;

  return PopupMenuItem<String>(
    value: value,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: itemColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: itemColor),
        ),
        const SizedBox(width: 12),
        Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );
}