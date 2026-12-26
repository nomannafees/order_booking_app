import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class AppTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final bool isPassword;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;
  final bool readOnly;
  final IconData? prefixIcon;

  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.prefixIcon,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = widget.isPassword;
  }

  @override
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Colors that follow light / dark mode
    final fillColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final borderColor = isDark ? const Color(0xFF3A3A3A) : const Color(0xFFE0E0E0);
    final mutedColor = isDark ? const Color(0xFFB0B7C3) : AppColors.textGrey;
    final focusColor = isDark ? AppColors.primary : AppColors.primaryDark;
    final errorColor = isDark ? const Color(0xFFFF6B6B) : Colors.red;

    OutlineInputBorder border(Color color, {double width = 1}) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return TextFormField(
      controller: widget.controller,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      obscureText: _obscure,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      style: TextStyle(
        fontSize: 16,
        color: Theme.of(context).colorScheme.onSurface,
      ),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        labelStyle: TextStyle(color: mutedColor),
        hintStyle: TextStyle(color: mutedColor.withValues(alpha: 0.7)),

        // LEFT SIDE ICON
        prefixIcon: widget.prefixIcon == null
            ? null
            : Icon(widget.prefixIcon, color: mutedColor, size: 21),

        // RIGHT SIDE EYE ICON
        suffixIcon: widget.isPassword
            ? IconButton(
          splashRadius: 15,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 30, minHeight: 30),
          icon: Icon(
            size: 21,
            _obscure
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: mutedColor,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        )
            : null,

        // INPUT BACKGROUND
        filled: true,
        fillColor: fillColor,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 18, vertical: 18),

        border: border(borderColor),
        enabledBorder: border(borderColor),
        disabledBorder: border(borderColor), // while the login is loading
        focusedBorder: border(focusColor, width: 1.5),
        errorBorder: border(errorColor, width: 0.7),
        focusedErrorBorder: border(errorColor, width: 0.7),
        errorStyle: TextStyle(color: errorColor),
        errorMaxLines: 3,
      ),
    );
  }
}
