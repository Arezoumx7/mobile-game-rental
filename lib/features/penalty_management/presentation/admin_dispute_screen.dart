import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/services/mock_data_service.dart';

class AdminDisputeScreen extends ConsumerStatefulWidget {
  const AdminDisputeScreen({super.key});

  @override
  ConsumerState<AdminDisputeScreen> createState() => _AdminDisputeScreenState();
}

class _AdminDisputeScreenState extends ConsumerState<AdminDisputeScreen> {
  final Map<String, String> _resolutions = {};

  @override
  Widget build(BuildContext context) {
    final penalties = ref.watch(mockPenaltiesProvider);
    final currency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Resolusi Sengketa (Dispute)')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: penalties.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final p = penalties[index];
          final resolution = _resolutions[p.id];

          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sengketa Denda #${p.id}',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text('Nominal: ${currency.format(p.totalPenalty)}'),
                  Text('Alasan: ${p.description ?? p.type.name}'),
                  if (resolution != null) ...[
                    const SizedBox(height: 8),
                    Chip(
                      label: Text('Keputusan: $resolution'),
                      backgroundColor: Colors.green.shade50,
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(
                            () => _resolutions[p.id] = 'Denda Dibatalkan',
                          ),
                          child: const Text('Batalkan Denda'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          onPressed: () => setState(
                            () => _resolutions[p.id] = 'Denda Disetujui',
                          ),
                          child: const Text('Setujui Denda'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
