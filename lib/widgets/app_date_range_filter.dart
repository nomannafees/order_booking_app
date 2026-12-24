
import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/formatters.dart';

class AppDateRangeFilter extends StatelessWidget {
  final DateTimeRange? selectedRange;
  final ValueChanged<DateTimeRange?> onChanged;
  final VoidCallback? onTap;

  const AppDateRangeFilter({
    super.key,
    required this.selectedRange,
    required this.onChanged,
    this.onTap,
  });
  static Future<DateTimeRange?> pickRange(
      BuildContext context,
      DateTimeRange? selectedRange,
      ) {
    return showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: selectedRange,
      helpText: 'Select date range',
      saveText: 'Apply',
    );
  }
  Future<void> _pickRange(BuildContext context) async {
    final now = DateTime.now();

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now,
      initialDateRange: selectedRange,
      helpText: 'Select date range',
      saveText: 'Apply',
    );

    if (picked != null) {
      onChanged(picked);
    }
  }

  String get _rangeText {
    if (selectedRange == null) return 'Date';

    final from = dateKey(selectedRange!.start);
    final to = dateKey(selectedRange!.end);

    return '${longDateText(from)} - ${longDateText(to)}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: selectedRange == null
            ? ActionChip(
          avatar: const Icon(
            Icons.calendar_month_outlined,
            size: 18,
            color: AppColors.primary,
          ),
          label: const Text('Date'),
          onPressed: () => _pickRange(context),
        )
            : InputChip(
          avatar: const Icon(
            Icons.calendar_month,
            size: 18,
            color: AppColors.primary,
          ),
          label: Text(_rangeText),
          onPressed: () => _pickRange(context),
          onDeleted: () => onChanged(null),
          deleteIconColor: AppColors.textGrey,
        ),
      ),
    );
  }
}
