import 'package:equipment_scanner/models/parsed_udi.dart';
import 'package:equipment_scanner/models/udi_device_record.dart';

enum LookupSource {
  online,
  cache,
  parsedOnly,
}

class LookupOutcome {
  const LookupOutcome({
    required this.parsed,
    required this.source,
    this.record,
    this.message,
  });

  final ParsedUdi parsed;
  final LookupSource source;
  final UdiDeviceRecord? record;
  final String? message;
}
