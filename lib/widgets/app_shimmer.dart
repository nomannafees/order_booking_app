import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

// Wrap a skeleton with this to make it shimmer. Colors follow light/dark theme.
class AppShimmer extends StatelessWidget {
  final Widget child;

  const AppShimmer({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFE5E7EB),
      highlightColor: isDark ? const Color(0xFF3F3F3F) : const Color(0xFFF7F8FA),
      child: child,
    );
  }
}

// A grey block (rectangle or circle) used to build skeletons
class ShimmerBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;
  final bool isCircle;

  const ShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 8,
    this.isCircle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? (isCircle ? height : null),
      height: height,
      decoration: BoxDecoration(
        color: Colors.white, // the shimmer paints over this color
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: isCircle ? null : BorderRadius.circular(radius),
      ),
    );
  }
}