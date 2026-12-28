import 'package:flutter/material.dart';
import 'app_shimmer.dart';

// A grey bar that takes the same height as one line of text
class _Bar extends StatelessWidget {
  final double width;
  final double bar; // height of the grey bar
  final double line; // height of the real text line

  const _Bar({required this.width, required this.bar, required this.line});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: line,
      child: Align(
        alignment: Alignment.centerLeft,
        child: ShimmerBox(width: width, height: bar),
      ),
    );
  }
}

// Same layout as the real customer dashboard (CustomerDetailScreen)
class CustomerDetailShimmer extends StatelessWidget {
  const CustomerDetailShimmer({super.key});

  bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  // Soft background of the cards (the grey bars inside it shimmer)
  Color _fill(BuildContext context) =>
      _isDark(context) ? const Color(0xFF1E1E1E) : const Color(0xFFF1F3F5);

  Color _border(BuildContext context) =>
      _isDark(context) ? const Color(0xFF2E2E2E) : const Color(0xFFE5E7EB);

  // Icon, then text: one line of the green header card
  Widget _headerLine(double textWidth) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        height: 21,
        child: Row(
          children: [
            const ShimmerBox(width: 18, height: 18, radius: 4),
            const SizedBox(width: 8),
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: ShimmerBox(width: textWidth, height: 13),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Green card at the top (_HeaderCard)
  Widget _header(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: _fill(context),
        borderRadius: BorderRadius.circular(24),
      ),
      child: AppShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                ShimmerBox(height: 56, isCircle: true),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Bar(width: 190, bar: 22, line: 29),
                      SizedBox(height: 4),
                      _Bar(width: 110, bar: 13, line: 19),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const ShimmerBox(width: double.infinity, height: 1, radius: 0),
            const SizedBox(height: 12),
            // address on the left, area on the other side
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: _headerLine(150)),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: _headerLine(80)),
              ],
            ),
            _headerLine(130), // phone
          ],
        ),
      ),
    );
  }

  // One small stat card (_StatTile)
  Widget _statTile(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border(context)),
      ),
      child: const AppShimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerBox(height: 34, isCircle: true),
            SizedBox(height: 10),
            _Bar(width: 90, bar: 12, line: 16.4),
            SizedBox(height: 2),
            _Bar(width: 80, bar: 22, line: 29.3),
          ],
        ),
      ),
    );
  }

  // One big button (_ActionButton). The Orders text wraps to 2 lines in
  // the real page, so the left button is taller, the same as the real one.
  Widget _button(
      BuildContext context, {
        required bool outlined,
        required int subtitleLines,
      }) {
    return Container(
      decoration: BoxDecoration(
        color: _fill(context),
        borderRadius: BorderRadius.circular(18),
        border: outlined ? Border.all(color: _border(context), width: 1.5) : null,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: AppShimmer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ShimmerBox(width: 28, height: 28, radius: 6),
              const SizedBox(height: 10),
              const _Bar(width: 90, bar: 15, line: 19.9),
              const SizedBox(height: 2),
              for (var i = 0; i < subtitleLines; i++)
                _Bar(
                  width: i == 0 ? double.infinity : 70,
                  bar: 10,
                  line: 14.1,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(context),
          const SizedBox(height: 20),

          // "Account summary" title
          const AppShimmer(child: _Bar(width: 150, bar: 16, line: 21.1)),
          const SizedBox(height: 12),

          // Opening Balance | Total Sales
          Row(
            children: [
              Expanded(child: _statTile(context)),
              const SizedBox(width: 12),
              Expanded(child: _statTile(context)),
            ],
          ),
          const SizedBox(height: 12),

          // Payments Received | Total remaining
          Row(
            children: [
              Expanded(child: _statTile(context)),
              const SizedBox(width: 12),
              Expanded(child: _statTile(context)),
            ],
          ),
          const SizedBox(height: 12),

          // Total Amount Due (full width)
          Row(children: [Expanded(child: _statTile(context))]),
          const SizedBox(height: 12),

          // Orders | Debit / Credit
          Row(
            children: [
              Expanded(
                child: _button(context, outlined: false, subtitleLines: 2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _button(context, outlined: true, subtitleLines: 1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}