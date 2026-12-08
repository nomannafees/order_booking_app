import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class AppNetworkImage extends StatelessWidget {
  final String? url;
  final double size;
  final IconData icon;

  const AppNetworkImage({
    super.key,
    required this.url,
    required this.size,
    this.icon = Icons.image_outlined,
  });

  Widget _placeholder() {
    return Container(
      width: size,
      height: size,
      color: AppColors.primary.withValues(alpha: 0.12),
      child: Icon(icon, color: AppColors.primary, size: size / 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: url == null
          ? _placeholder()
          : Image.network(
        url!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      ),
    );
  }
}