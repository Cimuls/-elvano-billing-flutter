import 'package:intl/intl.dart';
String formatRupiah(int amount, {bool showSign = false}) {
  final abs = NumberFormat.decimalPattern('id_ID').format(amount.abs());
  if (amount < 0) return '-Rp$abs';
  if (showSign && amount > 0) return '+Rp$abs';
  return 'Rp$abs';
}
String formatDateIndo(int epochMs) => DateFormat('EEE, dd MMM yyyy', 'id_ID').format(DateTime.fromMillisecondsSinceEpoch(epochMs));
String formatDateShort(int epochMs) => DateFormat('dd MMM yyyy', 'id_ID').format(DateTime.fromMillisecondsSinceEpoch(epochMs));
String formatTimeHm(int epochMs) => DateFormat('HH:mm').format(DateTime.fromMillisecondsSinceEpoch(epochMs));
int startOfLocalDayMs(DateTime date) => DateTime(date.year, date.month, date.day).millisecondsSinceEpoch;
int endOfLocalDayMs(DateTime date) => DateTime(date.year, date.month, date.day, 23, 59, 59, 999).millisecondsSinceEpoch;
