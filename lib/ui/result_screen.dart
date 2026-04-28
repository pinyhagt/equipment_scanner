import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:equipment_scanner/models/lookup_outcome.dart';
import 'package:equipment_scanner/providers.dart';
import 'package:equipment_scanner/ui/format_expiry.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key, required this.rawBarcode});

  final String rawBarcode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(lookupProvider(rawBarcode));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Device details'),
      ),
      body: async.when(
        data: (outcome) => _OutcomeBody(outcome: outcome),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Error: $e'),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: () => context.go('/'),
            child: const Text('Scan another'),
          ),
        ),
      ),
    );
  }
}

class _OutcomeBody extends StatelessWidget {
  const _OutcomeBody({required this.outcome});

  final LookupOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final r = outcome.record;
    final p = outcome.parsed;
    final theme = Theme.of(context);

    final sourceLabel = switch (outcome.source) {
      LookupSource.online => 'Live openFDA (GUDID)',
      LookupSource.cache => 'Local cache (offline or fallback)',
      LookupSource.parsedOnly => 'Parsed from barcode only',
    };

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _SectionTitle(theme: theme, title: 'Data source'),
        Text(
          sourceLabel,
          style: theme.textTheme.bodyLarge,
        ),
        if (outcome.message != null) ...[
          const SizedBox(height: 8),
          Text(
            outcome.message!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (r != null) ...[
          const SizedBox(height: 8),
          Text(
            'Cached / fetched: ${_fmt(r.updatedAt)}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 24),
        _SectionTitle(theme: theme, title: 'Regulatory / product'),
        _KV(
          label: 'Manufacturer',
          value: (r != null && r.companyName.isNotEmpty)
              ? r.companyName
              : '—',
        ),
        _KV(
          label: 'Brand / trade name',
          value: (r != null && r.brandName.isNotEmpty) ? r.brandName : '—',
        ),
        _KV(
          label: 'Device description',
          value: r?.deviceDescription,
        ),
        _KV(
          label: 'Version / model',
          value: r?.versionOrModelNumber,
        ),
        const SizedBox(height: 24),
        _SectionTitle(theme: theme, title: 'Production identifiers (from scan)'),
        _KV(label: 'GTIN (UDI-DI lookup key)', value: p.gtin14),
        _KV(
          label: 'Expiry',
          value: formatExpiryYymmdd(p.expiryYymmdd),
        ),
        _KV(label: 'Lot / batch', value: p.lot),
        _KV(label: 'Serial', value: p.serial),
        const SizedBox(height: 24),
        _SectionTitle(theme: theme, title: 'Raw scan'),
        SelectableText(
          p.rawInput,
          style: theme.textTheme.bodySmall?.copyWith(
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  String _fmt(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')} '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')} UTC';
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.theme, required this.title});

  final ThemeData theme;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _KV extends StatelessWidget {
  const _KV({required this.label, this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = value;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            v != null && v.isNotEmpty ? v : '—',
            style: theme.textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}
