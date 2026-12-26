const weekdayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

// 48250 -> "48,250"
String formatAmount(num value) {
  final text = value.round().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < text.length; i++) {
    if (i > 0 && (text.length - i) % 3 == 0) buffer.write(',');
    buffer.write(text[i]);
  }
  return buffer.toString();
}

// 32000 -> "32k", 1500 -> "1.5k", 800 -> "800"
String formatCompact(double value) {
  if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
  if (value >= 1000) {
    final k = value / 1000;
    return '${k.toStringAsFixed(k >= 10 ? 0 : 1)}k';
  }
  return value.round().toString();
}

// "Good morning", "Good afternoon" or "Good evening"
String greeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

// "Wed, 9 Dec"
String todayText() {
  final now = DateTime.now();
  return '${weekdayLabels[now.weekday - 1]}, ${now.day} ${_months[now.month - 1]}';
}

// "Just now", "5 min ago", "2 h ago" or "9 Dec"
String timeAgo(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} h ago';
  return '${time.day} ${_months[time.month - 1]}';
}
const _fullMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

// DateTime -> "2026-12-12" (the date format your API uses)
String dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

// "2026-12" -> "December 2026"
String monthYearText(String yearMonth) {
  final parts = yearMonth.split('-');
  final month = parts.length > 1 ? int.tryParse(parts[1]) : null;
  if (month == null || month < 1 || month > 12) return yearMonth;
  return '${_fullMonths[month - 1]} ${parts[0]}';
}

// "2026-12-12" -> "12 Dec"
String shortDateText(String date) {
  final parts = date.split('-');
  final month = parts.length > 2 ? int.tryParse(parts[1]) : null;
  if (month == null || month < 1 || month > 12) return date;
  return '${int.tryParse(parts[2]) ?? parts[2]} ${_months[month - 1]}';
}
// "2026-03" -> "Mar"
String shortMonthLabel(String yearMonth) {
  final parts = yearMonth.split('-');
  final month = parts.length > 1 ? int.tryParse(parts[1]) : null;
  if (month == null || month < 1 || month > 12) return yearMonth;
  return _months[month - 1];
}
String dateTimeText(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.hour >= 12 ? 'PM' : 'AM';
  return '${time.day} ${_months[time.month - 1]} ${time.year} • $hour:$minute $period';
}
// "2026-12-16" -> "16 Dec 2026"
String longDateText(String date) {
  final parts = date.split(RegExp(r'[T ]')).first.split('-');
  final month = parts.length > 2 ? int.tryParse(parts[1]) : null;
  if (month == null || month < 1 || month > 12) return date;
  return '${int.tryParse(parts[2]) ?? parts[2]} ${_months[month - 1]} ${parts[0]}';
}

// "2026-12-22T11:35:50.000000Z", "2026-12-22 16:35:00" or "16:35:00" -> "4:35 PM"
// Returns '' when the value has no time in it (for example "2026-12-22")
String apiTimeText(dynamic value) {
  final text = value?.toString().trim() ?? '';
  if (text.isEmpty) return '';

  DateTime? time;
  final onlyTime = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(text);

  if (onlyTime != null && !text.contains('-')) {
    time = DateTime(2000, 1, 1, int.parse(onlyTime.group(1)!),
        int.parse(onlyTime.group(2)!));
  } else if (text.length > 10) {
    final parsed = DateTime.tryParse(text);
    // a "Z" time is UTC, so show it in the phone's own time zone
    time = parsed == null ? null : (parsed.isUtc ? parsed.toLocal() : parsed);
  }
  if (time == null) return '';

  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${time.hour >= 12 ? 'PM' : 'AM'}';
}