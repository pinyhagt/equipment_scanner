import 'package:dio/dio.dart';
import 'package:equipment_scanner/models/udi_device_record.dart';

/// Queries openFDA [GUDID-derived UDI endpoint](https://open.fda.gov/apis/device/udi/).
class OpenFdaClient {
  OpenFdaClient(this._dio);

  final Dio _dio;
  static const _base = 'https://api.fda.gov/device/udi.json';

  /// Primary identifier search using nested `identifiers.id` (GTIN-14).
  Future<UdiDeviceRecord?> findByGtin(String gtin14) async {
    final key = _sanitizeKey(gtin14);
    if (key.isEmpty) return null;

    final response = await _dio.get<Map<String, dynamic>>(
      _base,
      queryParameters: <String, dynamic>{
        'search': 'identifiers.id:$key',
        'limit': 1,
      },
      options: Options(
        receiveTimeout: const Duration(seconds: 25),
        sendTimeout: const Duration(seconds: 15),
      ),
    );

    final data = response.data;
    if (data == null) return null;
    final results = data['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) return null;

    final row = results.first as Map<String, dynamic>;
    final record = UdiDeviceRecord.fromOpenFdaRow(row, key);
    return record;
  }

  String _sanitizeKey(String gtin) {
    final digits = gtin.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';
    final pad = digits.length >= 14
        ? digits.substring(digits.length - 14)
        : digits.padLeft(14, '0');
    return pad;
  }
}
