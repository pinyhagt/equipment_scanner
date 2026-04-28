import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'package:equipment_scanner/models/udi_device_record.dart';

class DeviceCache {
  DeviceCache._(this._db);

  final Database _db;

  static Future<DeviceCache> open() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'udi_cache.db');
    final db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
CREATE TABLE devices (
  lookup_key TEXT PRIMARY KEY,
  company_name TEXT NOT NULL,
  brand_name TEXT NOT NULL,
  device_description TEXT,
  version_or_model_number TEXT,
  raw_json TEXT NOT NULL,
  updated_at INTEGER NOT NULL
);
''');
      },
    );
    return DeviceCache._(db);
  }

  Future<UdiDeviceRecord?> get(String lookupKey) async {
    final rows = await _db.query(
      'devices',
      where: 'lookup_key = ?',
      whereArgs: [lookupKey],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UdiDeviceRecord.fromCacheRow(rows.first);
  }

  Future<void> upsert(UdiDeviceRecord record) async {
    await _db.insert(
      'devices',
      <String, Object?>{
        'lookup_key': record.lookupKey,
        'company_name': record.companyName,
        'brand_name': record.brandName,
        'device_description': record.deviceDescription,
        'version_or_model_number': record.versionOrModelNumber,
        'raw_json': record.rawJson,
        'updated_at': record.updatedAt.toUtc().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> close() => _db.close();
}
