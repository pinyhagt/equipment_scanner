/// Values extracted from a scanned GS1 / UDI carrier (primarily Application Identifiers).
class ParsedUdi {
  const ParsedUdi({
    required this.rawInput,
    this.gtin14,
    this.expiryYymmdd,
    this.lot,
    this.serial,
  });

  final String rawInput;

  /// Normalized 14-digit GTIN when AI (01) is present.
  final String? gtin14;

  /// YYMMDD from AI (17) when present.
  final String? expiryYymmdd;

  /// Lot / batch from AI (10).
  final String? lot;

  /// Serial from AI (21).
  final String? serial;

  /// Key used for openFDA `identifiers.id` and local cache (GTIN-14).
  String? get lookupKey => gtin14;
}
