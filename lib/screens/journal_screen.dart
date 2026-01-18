import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../services/storage_service.dart';
import '../models/craving_log.dart';

class JournalScreen extends StatelessWidget {
  final StorageService storage;

  const JournalScreen({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    final user = storage.getUser();
    final logs = storage.getCravingLogs()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final resistRate = storage.resistRate;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats header
            Text(
              'Your Journey',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),

            // Stats grid
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Current Streak',
                    value: '${user?.dayCount ?? 0} days',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Longest Streak',
                    value: '${user?.longestStreak ?? 0} days',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Total Cravings',
                    value: '${storage.totalCravings}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    label: 'Resisted',
                    value: '${(resistRate * 100).toStringAsFixed(0)}%',
                    valueColor: AppTheme.recoveryGreen,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
            const Divider(color: AppTheme.textSecondary),
            const SizedBox(height: 16),

            // Recent logs
            Text(
              'Recent Logs',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            if (logs.isEmpty)
              Text(
                'No cravings logged yet',
                style: Theme.of(context).textTheme.bodyMedium,
              )
            else
              ...logs.take(20).map((log) => _LogCard(log: log)),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _StatCard({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: valueColor ?? AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LogCard extends StatelessWidget {
  final CravingLog log;

  const _LogCard({required this.log});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, h:mm a');
    final resisted = log.outcome == 'resisted';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dateFormat.format(log.timestamp),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Text('Intensity: '),
              ...List.generate(5, (i) => Container(
                width: 16,
                height: 8,
                margin: const EdgeInsets.only(right: 2),
                decoration: BoxDecoration(
                  color: i < log.intensity
                      ? AppTheme.primaryAccent
                      : AppTheme.textSecondary.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              )),
              Text(' (${log.intensity}/5)'),
            ],
          ),
          const SizedBox(height: 4),
          Text('Trigger: ${log.trigger}'),
          Text('Location: ${log.location}'),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                resisted ? Icons.check_circle : Icons.cancel,
                color: resisted ? AppTheme.recoveryGreen : AppTheme.relapseRed,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                resisted ? 'Resisted' : 'Relapsed',
                style: TextStyle(
                  color: resisted ? AppTheme.recoveryGreen : AppTheme.relapseRed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
