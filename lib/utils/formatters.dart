import 'package:intl/intl.dart';

class AppFormatters {
  /// Formats a DateTime into 'Today', 'Yesterday', or 'MMMM d'.
  static String formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final msgDate = DateTime(date.year, date.month, date.day);

    if (msgDate == today) return 'Today';
    if (msgDate == yesterday) return 'Yesterday';
    return DateFormat('MMMM d').format(date);
  }

  /// Formats a Duration into 'mm:ss'.
  static String formatDuration(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  /// Formats a DateTime into 'hh:mm a'.
  static String formatTime(DateTime time) {
    return DateFormat('hh:mm a').format(time);
  }
}
