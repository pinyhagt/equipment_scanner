import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:equipment_scanner/data/udi_repository.dart';
import 'package:equipment_scanner/models/lookup_outcome.dart';

/// Overridden in [main] after opening [DeviceCache].
final udiRepositoryProvider = Provider<UdiRepository>(
  (ref) => throw UnimplementedError('udiRepositoryProvider not initialized'),
);

final lookupProvider =
    FutureProvider.autoDispose.family<LookupOutcome, String>(
  (ref, rawBarcode) =>
      ref.watch(udiRepositoryProvider).resolve(rawBarcode),
);
