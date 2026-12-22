import 'package:flutter/material.dart';
import '../../widgets/empty_state_view.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyStateView(
      icon: Icons.bar_chart_rounded,
      title: 'Reports coming soon',
      message: 'Your reports will appear here.',
    );
  }
}