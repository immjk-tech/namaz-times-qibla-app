const List<String> _weekdays = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String formatDate(DateTime d) =>
    '${_weekdays[d.weekday - 1]}, ${d.day} ${monthNames[d.month - 1]} ${d.year}';

String formatTime(DateTime t, {required bool use24Hour, bool suffix = true}) {
  final String minutes = t.minute.toString().padLeft(2, '0');
  if (use24Hour) return '${t.hour.toString().padLeft(2, '0')}:$minutes';
  final int hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final String end = suffix ? (t.hour < 12 ? ' AM' : ' PM') : '';
  return '$hour:$minutes$end';
}

String formatCountdown(Duration d) {
  final int total = d.isNegative ? 0 : d.inSeconds;
  String two(int v) => v.toString().padLeft(2, '0');
  return '${two(total ~/ 3600)}:${two(total ~/ 60 % 60)}:${two(total % 60)}';
}
