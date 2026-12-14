const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  final p = d.hour >= 12 ? 'PM' : 'AM';
  return '${h.toString().padLeft(2, '0')}:$m $p';
}

String formatDate(DateTime d) =>
    '${d.month.toString().padLeft(2, '0')} / ${d.day.toString().padLeft(2, '0')} / ${d.year}';

/// "Today, 4:00 PM" / "Tomorrow, 9:00 AM" / "Dec 5, 10:00 AM"
String formatNeeded(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = day.difference(today).inDays;
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final t = '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'PM' : 'AM'}';
  if (diff == 0) return 'Today, $t';
  if (diff == 1) return 'Tomorrow, $t';
  return '${_months[d.month - 1]} ${d.day}, $t';
}
