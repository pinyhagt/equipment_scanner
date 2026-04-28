import 'package:intl/intl.dart';

/// Formats AI (17) YYMMDD when valid digits.
String? formatExpiryYymmdd(String? yymmdd) {
  if (yymmdd == null || yymmdd.length != 6) return yymmdd;
  if (!RegExp(r'^\d{6}$').hasMatch(yymmdd)) return yymmdd;
  final yy = int.tryParse(yymmdd.substring(0, 2));
  final mm = int.tryParse(yymmdd.substring(2, 4));
  final dd = int.tryParse(yymmdd.substring(4, 6));
  if (yy == null || mm == null || dd == null) return yymmdd;
  final year = yy >= 70 ? 1900 + yy : 2000 + yy;
  try {
    final dt = DateTime.utc(year, mm, dd);
    return DateFormat.yMMMd().format(dt);
  } catch (_) {
    return yymmdd;
  }
}
