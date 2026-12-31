import 'package:intl/intl.dart';

final _rupees = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

String money(int paise) => _rupees.format(paise / 100);

String things(int count) => '$count ${count == 1 ? 'thing' : 'things'}';

String time(DateTime date) => DateFormat('h:mm a', 'en_US').format(date);

/// Today, Yesterday, the weekday within the last week, or the date.
String day(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final daysAgo = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
  if (daysAgo <= 0) return 'Today';
  if (daysAgo == 1) return 'Yesterday';
  if (daysAgo < 7) return DateFormat('EEEE', 'en_US').format(date);
  return DateFormat(date.year == today.year ? 'd MMMM' : 'd MMMM y', 'en_US').format(date);
}

/// The full date, as printed on a receipt.
String printedDate(DateTime date) => DateFormat('d MMM y, h:mm a', 'en_US').format(date);

String dayAndTime(DateTime date) => '${day(date)}, ${time(date)}';
