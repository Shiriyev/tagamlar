import 'package:intl/intl.dart';

/// Formats a money amount for display: whole numbers show no decimals,
/// otherwise two decimals (e.g. 35 -> "35", 12.5 -> "12.50").
String formatAmount(num value) {
  final d = value.toDouble();
  if (d == d.roundToDouble()) return d.toStringAsFixed(0);
  return d.toStringAsFixed(2);
}

/// Formats an order timestamp, e.g. "20.07.2026, 14:35".
String formatDateTime(DateTime dt) =>
    DateFormat('dd.MM.yyyy, HH:mm').format(dt);

/// Time only, e.g. "14:35" — used on today's order cards.
String formatTime(DateTime dt) => DateFormat('HH:mm').format(dt);
