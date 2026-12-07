import 'package:intl/intl.dart';

abstract final class Formatters {
  static String bytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    const units = ['KB', 'MB', 'GB'];
    var value = bytes / 1024;
    var unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit++;
    }
    return '${value.toStringAsFixed(value >= 100 ? 0 : 1)} ${units[unit]}';
  }

  static final _dateTime = DateFormat('d MMM yyyy, h:mm a');
  static final _time = DateFormat('h:mm a');
  static final _shortDate = DateFormat('d MMM');

  static String dateTime(DateTime d) => _dateTime.format(d);

  /// "Just now", "12 min ago", "Today, 4:12 PM", "Yesterday", "3 Dec".
  static String relative(DateTime d, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final diff = n.difference(d);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    final today = DateTime(n.year, n.month, n.day);
    final day = DateTime(d.year, d.month, d.day);
    if (day == today) return 'Today, ${_time.format(d)}';
    if (day == today.subtract(const Duration(days: 1))) return 'Yesterday';
    return _shortDate.format(d);
  }
}
