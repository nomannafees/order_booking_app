import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

// Shows a Cancel / Confirm dialog. Returns true only if the user confirms.
Future<bool> showConfirmDialog(
    BuildContext context, {
      required String title,
      required String message,
      required String confirmText,
      IconData icon = Icons.help_outline,
      bool isDanger = false, // red button for risky actions
      bool showCancel = true, // set to false for a message with only one button
    }) async {
  final color = isDanger ? AppColors.error : AppColors.primary;

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      surfaceTintColor: Colors.transparent,
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 28),
      ),
      title: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      ),
      content: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 15, height: 1.4),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      actions: [
        if (showCancel)
        ElevatedButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text(
            'Cancel',
            style: TextStyle(color: AppColors.textGrey, fontSize: 16, ) ,
          ),

        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: color,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(confirmText, style: TextStyle(fontSize: 16,
            color:  Colors.white,
         ),
        )
        )
      ],
    ),
  );

  // Tapping outside the dialog returns null, which counts as "no"
  return result ?? false;
}