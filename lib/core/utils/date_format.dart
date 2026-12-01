/// Tiny date helpers (kept dependency-free on purpose).
class DateFmt {
  const DateFmt._();

  static const List<String> _months = [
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

  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static String month(DateTime d) => _months[d.month - 1];

  /// 22 November 2026
  static String long(DateTime d) => '${d.day} ${month(d)} ${d.year}';

  /// Nov 22
  static String short(DateTime d) => '${month(d).substring(0, 3)} ${d.day}';

  /// November 2026
  static String monthYear(DateTime d) => '${month(d)} ${d.year}';

  /// Sunday
  static String weekday(DateTime d) => _weekdays[d.weekday - 1];

  /// SUN
  static String weekdayShort(DateTime d) =>
      _weekdays[d.weekday - 1].substring(0, 3).toUpperCase();

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
