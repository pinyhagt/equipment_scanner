import 'package:equipment_scanner/services/gs1_udi_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final p = Gs1UdiParser();

  test('parenthesized GS1 with lot and serial', () {
    const raw =
        '(01)00887517567062(17)251024(10)BATCH-1(21)SER-99';
    final o = p.parse(raw);
    expect(o.gtin14, '00887517567062');
    expect(o.expiryYymmdd, '251024');
    expect(o.lot, 'BATCH-1');
    expect(o.serial, 'SER-99');
  });

  test('openFDA example GTIN normalizes to 14 digits', () {
    const raw = '(01)08751756706201'; // 14 digits inside parens
    final o = p.parse(raw);
    expect(o.lookupKey, isNotNull);
    expect(o.lookupKey!.length, 14);
  });
}
