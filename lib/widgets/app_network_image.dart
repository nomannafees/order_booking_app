import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import 'app_shimmer.dart';
import 'package:flutter/foundation.dart';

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
      child: Icon(icon, color: AppColors.textGrey, size: size / 2),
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
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child; // finished loading
          return AppShimmer(child: ShimmerBox(width: size, height: size, radius: 0));
        },
        errorBuilder: (_, error, __) {
          debugPrint('IMAGE FAILED: $url -> $error');
          return _placeholder();
        },
      ),
    );
  }
}