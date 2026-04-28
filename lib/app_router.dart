import 'package:go_router/go_router.dart';

import 'package:equipment_scanner/ui/result_screen.dart';
import 'package:equipment_scanner/ui/scan_screen.dart';

final GoRouter appRouter = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const ScanScreen(),
    ),
    GoRoute(
      path: '/result',
      builder: (context, state) {
        final raw = state.extra as String? ?? '';
        return ResultScreen(rawBarcode: raw);
      },
    ),
  ],
);
