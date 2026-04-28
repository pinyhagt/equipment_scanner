import 'package:equipment_scanner/models/parsed_udi.dart';

/// Parses GS1 element strings commonly used on medical device UDI labels.
///
/// Supports parenthesized AIs, GS/FNC1 separators (ASCII 29), and simple
/// concatenated fixed-width prefixes `01` + 14 digits, `17` + 6 digits.
class Gs1UdiParser {
  static const int _gs = 0x1d;

  ParsedUdi parse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return ParsedUdi(rawInput: input);
    }

    var gtin14 = _parseGtin(trimmed);
    var expiry = _parseAi(trimmed, '17', fixedLen: 6);
    var lot = _parseVariableAi(
      trimmed,
      '10',
      followingAis: const ['21', '17'],
    );
    var serial = _parseVariableAi(trimmed, '21', followingAis: const []);

    if (gtin14 == null || expiry == null) {
      final fromParen = _parseParenStyle(trimmed);
      gtin14 ??= fromParen.$1;
      expiry ??= fromParen.$2;
    }

    if (gtin14 != null && (lot == null || serial == null)) {
      final extra = _parseConcatenatedLotSerial(trimmed);
      lot ??= extra.$1;
      serial ??= extra.$2;
    }

    return ParsedUdi(
      rawInput: input,
      gtin14: gtin14 != null ? normalizeGtin14(gtin14) : null,
      expiryYymmdd: expiry,
      lot: lot ?? _parseParenOnly(trimmed, '10'),
      serial: serial ?? _parseParenOnly(trimmed, '21'),
    );
  }

  /// Normalizes to 14 digits (leading zeros).
  static String normalizeGtin14(String digits) {
    final only = digits.replaceAll(RegExp(r'\D'), '');
    if (only.isEmpty) return digits;
    return only.length >= 14
        ? only.substring(only.length - 14)
        : only.padLeft(14, '0');
  }

  String? _parseGtin(String s) {
    final m = RegExp(r'\(01\)(\d{14})').firstMatch(s);
    if (m != null) return m.group(1);

    final m2 = RegExp(r'(?<!\d)01(\d{14})').firstMatch(_stripParenNoise(s));
    return m2?.group(1);
  }

  String? _parseAi(String s, String ai, {required int fixedLen}) {
    final esc = RegExp.escape(ai);
    final m = RegExp(r'\(' + esc + r'\)(\d{' + '$fixedLen' + '})').firstMatch(s);
    if (m != null) return m.group(1);

    final flat = _stripParenNoise(s);
    final idx = flat.indexOf(ai);
    if (idx >= 0 && idx + 2 + fixedLen <= flat.length) {
      final sub = flat.substring(idx + 2, idx + 2 + fixedLen);
      if (RegExp('^\\d{$fixedLen}\$').hasMatch(sub)) {
        return sub;
      }
    }
    return null;
  }

  String _stripParenNoise(String s) =>
      s.replaceAll(RegExp(r'[\(\)]'), '').replaceAll(String.fromCharCode(_gs), '');

  /// Variable-length AIs (10, 21): prefer GS-terminated segments; else best-effort.
  String? _parseVariableAi(
    String input,
    String ai, {
    required List<String> followingAis,
  }) {
    final gs = String.fromCharCode(_gs);
    if (input.contains(gs)) {
      for (final segment in input.split(gs)) {
        final t = segment.trim();
        if (t.startsWith('($ai)')) {
          return t.substring('($ai)'.length);
        }
        if (t.startsWith(ai) && t.length > 2 && RegExp(r'^\d{2}').hasMatch(ai)) {
          return t.substring(2);
        }
      }
    }

    final paren = RegExp(
      r'\(' + RegExp.escape(ai) + r'\)([^()]+)',
    ).firstMatch(input);
    if (paren != null) {
      return paren.group(1)?.trim();
    }

    final flat = input.replaceAll(RegExp(r'[\(\)]'), '');
    final i = flat.indexOf(ai);
    if (i < 0) return null;
    var rest = flat.substring(i + 2);

    for (final next in followingAis) {
      final j = rest.indexOf(next);
      if (j > 0) {
        return rest.substring(0, j);
      }
    }

    if (ai == '10') {
      final j21 = rest.indexOf('21');
      if (j21 >= 0) {
        return rest.substring(0, j21);
      }
    }
    return rest.isEmpty ? null : rest;
  }

  String? _parseParenOnly(String input, String ai) {
    final m = RegExp(
      r'\(' + RegExp.escape(ai) + r'\)([^()]+)',
    ).firstMatch(input);
    return m?.group(1)?.trim();
  }

  (String?, String?) _parseParenStyle(String s) {
    String? gtin;
    String? exp;
    final g = RegExp(r'\(01\)(\d{14})').firstMatch(s);
    if (g != null) gtin = g.group(1);
    final e = RegExp(r'\(17\)(\d{6})').firstMatch(s);
    if (e != null) exp = e.group(1);
    return (gtin, exp);
  }

  /// After fixed-width `01` + `17`, split `10` (lot) + `21` (serial) without GS.
  (String?, String?) _parseConcatenatedLotSerial(String input) {
    final flat = input
        .replaceAll(RegExp(r'[\(\)]'), '')
        .replaceAll(String.fromCharCode(_gs), '');
    final i01 = flat.indexOf('01');
    if (i01 < 0 || flat.length < i01 + 16) return (null, null);
    var pos = i01 + 2 + 14;
    if (flat.startsWith('17', pos) && flat.length >= pos + 8) {
      pos += 8;
    }
    if (!flat.startsWith('10', pos)) return (null, null);
    pos += 2;
    final j21 = flat.indexOf('21', pos);
    if (j21 < 0) {
      final lotOnly = flat.substring(pos);
      return (lotOnly.isEmpty ? null : lotOnly, null);
    }
    final lot = flat.substring(pos, j21);
    final serial = flat.length >= j21 + 2 ? flat.substring(j21 + 2) : null;
    return (
      lot.isEmpty ? null : lot,
      (serial == null || serial.isEmpty) ? null : serial,
    );
  }
}
