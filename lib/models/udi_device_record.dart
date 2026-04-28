import 'dart:convert';

/// Device-level fields from GUDID / openFDA or from local cache.
class UdiDeviceRecord {
  const UdiDeviceRecord({
    required this.lookupKey,
    required this.companyName,
    required this.brandName,
    this.deviceDescription,
    this.versionOrModelNumber,
    required this.rawJson,
    required this.updatedAt,
  });

  final String lookupKey;
  final String companyName;
  final String brandName;
  final String? deviceDescription;
  final String? versionOrModelNumber;
  final String rawJson;
  final DateTime updatedAt;

  factory UdiDeviceRecord.fromOpenFdaRow(
    Map<String, dynamic> row,
    String lookupKey,
  ) {
    final raw = jsonEncode(row);
    return UdiDeviceRecord(
      lookupKey: lookupKey,
      companyName: row['company_name'] as String? ?? '',
      brandName: row['brand_name'] as String? ?? '',
      deviceDescription: row['device_description'] as String?,
      versionOrModelNumber: row['version_or_model_number'] as String?,
      rawJson: raw,
      updatedAt: DateTime.now(),
    );
  }

  factory UdiDeviceRecord.fromCacheRow(Map<String, dynamic> row) {
    return UdiDeviceRecord(
      lookupKey: row['lookup_key'] as String,
      companyName: row['company_name'] as String? ?? '',
      brandName: row['brand_name'] as String? ?? '',
      deviceDescription: row['device_description'] as String?,
      versionOrModelNumber: row['version_or_model_number'] as String?,
      rawJson: row['raw_json'] as String? ?? '{}',
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        row['updated_at'] as int,
        isUtc: true,
      ),
    );
  }
}
