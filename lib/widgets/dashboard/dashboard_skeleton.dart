import 'package:flutter/material.dart';
import '../app_shimmer.dart';

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key});

  Widget _statRow() {
    return const Row(
      children: [
        Expanded(child: ShimmerBox(height: 142, radius: 20)),
        SizedBox(width: 12),
        Expanded(child: ShimmerBox(height: 142, radius: 20)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const ShimmerBox(width: double.infinity, height: 200, radius: 24),
            const SizedBox(height: 16),
            _statRow(),
            const SizedBox(height: 12),
            _statRow(),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < 4; i++)
                  const Column(
                    children: [
                      ShimmerBox(width: 56, height: 56, radius: 18),
                      SizedBox(height: 8),
                      ShimmerBox(width: 50, height: 12),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 24),
            const ShimmerBox(width: double.infinity, height: 240, radius: 20),
          ],
        ),
      ),
    );
  }
}