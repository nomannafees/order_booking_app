import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/dashboard_model.dart';

enum ChartPeriod { week, month, year }

String _periodLabel(ChartPeriod period) => switch (period) {
  ChartPeriod.week => 'This week',
  ChartPeriod.month => 'This month',
  ChartPeriod.year => 'This year',
};

class SalesChart extends StatefulWidget {
  final DashboardData data;

  const SalesChart({super.key, required this.data});

  @override
  State<SalesChart> createState() => _SalesChartState();
}

class _SalesChartState extends State<SalesChart> {
  ChartPeriod _period = ChartPeriod.week;

  List<ChartPoint> get _points => switch (_period) {
    ChartPeriod.week => widget.data.weekPoints,
    ChartPeriod.month => widget.data.monthPoints,
    ChartPeriod.year => widget.data.yearPoints,
  };

  String get _caption => switch (_period) {
    ChartPeriod.week => 'Monday to Sunday',
    ChartPeriod.month => widget.data.monthLabel,
    ChartPeriod.year => '${DateTime.now().year}',
  };

  String get _emptyMessage => _period == ChartPeriod.year
      ? 'The yearly report is not available yet'
      : 'No sales data';

  // The month view has too many bars for a label under each one
  bool _showLabel(int index) {
    if (_period != ChartPeriod.month) return true;
    final day = index + 1;
    return day == 1 || day % 5 == 0;
  }

  String _tooltip(ChartPoint point) {
    final name = _period == ChartPeriod.month ? 'Day ${point.label}' : point.label;
    return '$name: ${formatAmount(point.value)}';
  }

  @override
  Widget build(BuildContext context) {
    final points = _points;
    final total = points.fold<double>(0, (sum, p) => sum + p.value);

    // The tallest bar decides the scale
    var maxValue = 0.0;
    for (final point in points) {
      if (point.value > maxValue) maxValue = point.value;
    }
    if (maxValue == 0) maxValue = 1; // avoid dividing by zero

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        // border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Sales',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatAmount(total),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    Text(
                      _caption,
                      style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
                    ),
                  ],
                ),
              ),
              _PeriodDropdown(
                value: _period,
                onChanged: (period) => setState(() => _period = period),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: points.isEmpty
                ? _EmptyChart(message: _emptyMessage)
                : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < points.length; i++)
                  Expanded(
                    child: _Bar(
                      // a new key makes the bars grow again when the period changes
                      key: ValueKey('${_period.name}-$i'),
                      point: points[i],
                      fraction: points[i].value / maxValue,
                      showValue: _period != ChartPeriod.month,
                      showLabel: _showLabel(i),
                      tooltip: _tooltip(points[i]),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// The "This week / This month / This year" dropdown
class _PeriodDropdown extends StatelessWidget {
  final ChartPeriod value;
  final ValueChanged<ChartPeriod> onChanged;

  const _PeriodDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ChartPeriod>(
          value: value,
          isDense: true,
          borderRadius: BorderRadius.circular(14),
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primaryDark),
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryDark,
          ),
          items: [
            for (final period in ChartPeriod.values)
              DropdownMenuItem(value: period, child: Text(_periodLabel(period))),
          ],
          onChanged: (period) {
            if (period != null) onChanged(period);
          },
        ),
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  final String message;

  const _EmptyChart({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bar_chart, size: 36, color: AppColors.textGrey),
          const SizedBox(height: 8),
          Text(message, style: const TextStyle(color: AppColors.textGrey)),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final ChartPoint point;
  final double fraction; // 0 to 1, compared with the tallest bar
  final bool showValue;
  final bool showLabel;
  final String tooltip;

  const _Bar({
    super.key,
    required this.point,
    required this.fraction,
    required this.showValue,
    required this.showLabel,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final isCurrent = point.isCurrent;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Thin bars when there are many of them
        final barWidth = (constraints.maxWidth * 0.6).clamp(4.0, 22.0);

        return Tooltip(
          message: tooltip,
          triggerMode: TooltipTriggerMode.tap, // tap a bar to see its amount
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (showValue) ...[
                SizedBox(
                  height: 14,
                  child: OverflowBox(
                    maxWidth: 40,
                    child: Text(
                      formatCompact(point.value),
                      softWrap: false,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                        color: isCurrent ? AppColors.primaryDark : AppColors.textGrey,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
              ],
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: fraction),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, t, _) => Container(
                  width: barWidth,
                  height: (100 * t).clamp(4.0, 100.0),
                  decoration: BoxDecoration(
                    gradient: isCurrent
                        ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.primaryLight, AppColors.primaryDark],
                    )
                        : null,
                    color: isCurrent ? null : AppColors.primary.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(barWidth > 10 ? 8 : 3),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 16,
                child: showLabel
                    ? OverflowBox(
                  maxWidth: 32,
                  child: Text(
                    point.label,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
                      color: isCurrent ? null : AppColors.textGrey,
                    ),
                  ),
                )
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }
}