import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/services/app_state_provider.dart';

class AdminLogConsoleScreen extends ConsumerStatefulWidget {
  const AdminLogConsoleScreen({super.key});

  @override
  ConsumerState<AdminLogConsoleScreen> createState() =>
      _AdminLogConsoleScreenState();
}

class _AdminLogConsoleScreenState extends ConsumerState<AdminLogConsoleScreen> {
  LogLevel? _filterLevel;

  Color _levelColor(LogLevel level) {
    switch (level) {
      case LogLevel.info:
        return Colors.lightBlueAccent;
      case LogLevel.api:
        return Colors.greenAccent;
      case LogLevel.action:
        return Colors.amberAccent;
      case LogLevel.warn:
        return Colors.redAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final logs = ref.watch(activityLogProvider);
    final filtered = _filterLevel == null
        ? logs
        : logs.where((l) => l.level == _filterLevel).toList();
    final timeFormat = DateFormat('HH:mm:ss');

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        foregroundColor: Colors.white,
        title: const Text('Log Console Aktivitas'),
        actions: [
          IconButton(
            tooltip: 'Bersihkan Log',
            onPressed: () => ref.read(activityLogProvider.notifier).clear(),
            icon: const Icon(Icons.delete_sweep),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFF161B22),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _ConsoleFilterChip(
                    label: 'ALL (${logs.length})',
                    selected: _filterLevel == null,
                    onTap: () => setState(() => _filterLevel = null),
                  ),
                  const SizedBox(width: 8),
                  ...LogLevel.values.map(
                    (lvl) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _ConsoleFilterChip(
                        label: lvl.name.toUpperCase(),
                        selected: _filterLevel == lvl,
                        color: _levelColor(lvl),
                        onTap: () => setState(() => _filterLevel = lvl),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                      '> Belum ada log aktivitas...',
                      style: TextStyle(
                        color: Colors.white54,
                        fontFamily: 'monospace',
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final entry = filtered[index];
                      final color = _levelColor(entry.level);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF161B22),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: color.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '[${timeFormat.format(entry.timestamp)}]',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    entry.level.name.toUpperCase(),
                                    style: TextStyle(
                                      color: color,
                                      fontFamily: 'monospace',
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  entry.actor,
                                  style: const TextStyle(
                                    color: Colors.cyanAccent,
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              entry.message,
                              style: const TextStyle(
                                color: Colors.white,
                                fontFamily: 'monospace',
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ConsoleFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _ConsoleFilterChip({
    required this.label,
    required this.selected,
    this.color = Colors.white,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? color : Colors.white24,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? color : Colors.white70,
            fontFamily: 'monospace',
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
