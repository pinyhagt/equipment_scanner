import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import 'package:equipment_scanner/data/device_cache.dart';
import 'package:equipment_scanner/models/lookup_outcome.dart';
import 'package:equipment_scanner/services/gs1_udi_parser.dart';
import 'package:equipment_scanner/services/open_fda_client.dart';

class UdiRepository {
  UdiRepository({
    required DeviceCache cache,
    required OpenFdaClient openFda,
    required Connectivity connectivity,
    Gs1UdiParser? parser,
  })  : _cache = cache,
        _openFda = openFda,
        _connectivity = connectivity,
        _parser = parser ?? Gs1UdiParser();

  final DeviceCache _cache;
  final OpenFdaClient _openFda;
  final Connectivity _connectivity;
  final Gs1UdiParser _parser;

  Future<LookupOutcome> resolve(String rawBarcode) async {
    final parsed = _parser.parse(rawBarcode);
    final key = parsed.lookupKey;

    if (key == null || key.replaceAll('0', '').isEmpty) {
      return LookupOutcome(
        parsed: parsed,
        source: LookupSource.parsedOnly,
        message:
            'No GTIN (AI 01) found in scan. Showing raw data only. '
            'Try a GS1 Data Matrix or GS1-128 symbol.',
      );
    }

    final online = await _isOnline();
    if (online) {
      try {
        final live = await _openFda.findByGtin(key);
        if (live != null) {
          await _cache.upsert(live);
          return LookupOutcome(
            parsed: parsed,
            source: LookupSource.online,
            record: live,
          );
        }
        final cachedAfterMiss = await _cache.get(key);
        if (cachedAfterMiss != null) {
          return LookupOutcome(
            parsed: parsed,
            source: LookupSource.cache,
            record: cachedAfterMiss,
            message: 'No current GUDID match for this GTIN; using cached data.',
          );
        }
        return LookupOutcome(
          parsed: parsed,
          source: LookupSource.parsedOnly,
          message: 'No GUDID record for GTIN $key in openFDA.',
        );
      } on DioException catch (e) {
        final cached = await _cache.get(key);
        if (cached != null) {
          return LookupOutcome(
            parsed: parsed,
            source: LookupSource.cache,
            record: cached,
            message: 'Using cached GUDID data (network: ${e.message ?? 'error'}).',
          );
        }
        return LookupOutcome(
          parsed: parsed,
          source: LookupSource.parsedOnly,
          message:
              'Could not reach openFDA and no local record for this GTIN. '
              '(${e.message ?? 'network error'})',
        );
      } catch (e) {
        final cached = await _cache.get(key);
        if (cached != null) {
          return LookupOutcome(
            parsed: parsed,
            source: LookupSource.cache,
            record: cached,
            message: 'Using cached GUDID data (lookup error: $e).',
          );
        }
        return LookupOutcome(
          parsed: parsed,
          source: LookupSource.parsedOnly,
          message: 'Device not found in GUDID for GTIN $key. ($e)',
        );
      }
    }

    final cached = await _cache.get(key);
    if (cached != null) {
      return LookupOutcome(
        parsed: parsed,
        source: LookupSource.cache,
        record: cached,
        message: 'Offline — showing cached details.',
      );
    }

    return LookupOutcome(
      parsed: parsed,
      source: LookupSource.parsedOnly,
      message:
          'Offline with no cached record for GTIN $key. '
          'Connect once while online to fetch from openFDA.',
    );
  }

  Future<bool> _isOnline() async {
    final results = await _connectivity.checkConnectivity();
    return results.any(
      (r) =>
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.ethernet ||
          r == ConnectivityResult.vpn,
    );
  }
}
