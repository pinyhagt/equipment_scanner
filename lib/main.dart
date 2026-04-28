import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:equipment_scanner/data/device_cache.dart';
import 'package:equipment_scanner/data/udi_repository.dart';
import 'package:equipment_scanner/providers.dart';
import 'package:equipment_scanner/services/open_fda_client.dart';
import 'package:equipment_scanner/udi_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final cache = await DeviceCache.open();
  final repository = UdiRepository(
    cache: cache,
    openFda: OpenFdaClient(Dio()),
    connectivity: Connectivity(),
  );

  runApp(
    ProviderScope(
      overrides: [
        udiRepositoryProvider.overrideWithValue(repository),
      ],
      child: const UdiApp(),
    ),
  );
}
