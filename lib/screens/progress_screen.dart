import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../services/storage_service.dart';
import '../models/craving_log.dart';

class ProgressScreen extends StatelessWidget {
  final StorageService storage;

  const ProgressScreen({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    final user = storage.getUser();
    final dayCount = user?.dayCount ?? 0;
    final logs = storage.getCravingLogs()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Day counter
            Text(
              'DAY $dayCount',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 32),

            // Milestones
            _buildMilestonesSection(dayCount),
            const SizedBox(height: 32),

            // Unlocked content
            _buildUnlockedSection(dayCount),
            const SizedBox(height: 32),

            // Stats
            _buildStatsSection(),
            const SizedBox(height: 32),

            // Journal
            _buildJournalSection(logs),
          ],
        ),
      ),
    );
  }

  Widget _buildMilestonesSection(int dayCount) {
    final milestones = [
      (1, 'First step'),
      (3, '72 hours'),
      (7, 'One week warrior'),
      (14, 'Two weeks'),
      (30, 'Monthly milestone'),
      (60, 'Two months'),
      (90, 'Quarter year'),
      (180, 'Half year'),
      (365, 'One year legend'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'MILESTONES',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
            letterSpacing: 1,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        ...milestones.map((m) {
          final achieved = dayCount >= m.$1;
          final isNext = !achieved && (milestones.indexWhere((x) => x.$1 > dayCount) == milestones.indexOf(m));
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(
                  achieved ? Icons.check_circle : Icons.circle_outlined,
                  color: achieved
                      ? AppTheme.recoveryGreen
                      : isNext
                          ? AppTheme.primaryAccent
                          : AppTheme.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  'Day ${m.$1}',
                  style: TextStyle(
                    color: achieved ? AppTheme.textPrimary : AppTheme.textSecondary,
                    fontWeight: isNext ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  m.$2,
                  style: TextStyle(
                    color: achieved ? AppTheme.textSecondary : AppTheme.textSecondary.withOpacity(0.5),
                  ),
                ),
                if (isNext) ...[
                  const Spacer(),
                  const Text(
                    '← next',
                    style: TextStyle(
                      color: AppTheme.primaryAccent,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildUnlockedSection(int dayCount) {
    final unlocks = [
      (0, 'Early Days (Day 1-7)'),
      (7, 'Second Week (Day 8-14)'),
      (14, 'Third Week (Day 15-21)'),
      (30, 'Monthly Stories'),
      (90, 'Long-term Victories'),
      (365, 'Year Journeys'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'UNLOCKED CONTENT',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
            letterSpacing: 1,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        ...unlocks.map((u) {
          final unlocked = dayCount >= u.$1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                Icon(
                  unlocked ? Icons.check : Icons.lock,
                  color: unlocked ? AppTheme.recoveryGreen : AppTheme.lockedGray,
                  size: 18,
                ),
                const SizedBox(width: 12),
                Text(
                  u.$2,
                  style: TextStyle(
                    color: unlocked ? AppTheme.textPrimary : AppTheme.lockedGray,
                  ),
                ),
                if (!unlocked) ...[
                  const Spacer(),
                  Text(
                    'Day ${u.$1}',
                    style: const TextStyle(
                      color: AppTheme.lockedGray,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStatsSection() {
    final total = storage.totalCravings;
    final resisted = storage.cravingsResisted;
    final rate = storage.resistRate;
    final user = storage.getUser();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'YOUR STATS',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
            letterSpacing: 1,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              _buildStatRow('Current streak', '${user?.dayCount ?? 0} days'),
              _buildStatRow('Longest streak', '${user?.longestStreak ?? 0} days'),
              _buildStatRow('Cravings logged', '$total'),
              _buildStatRow('Cravings survived', '$resisted (${(rate * 100).toStringAsFixed(0)}%)'),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
          Text(value, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildJournalSection(List<CravingLog> logs) {
    final dateFormat = DateFormat('MMM d, h:mm a');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'JOURNAL',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
            letterSpacing: 1,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        if (logs.isEmpty)
          const Text(
            'No cravings logged yet',
            style: TextStyle(color: AppTheme.textSecondary),
          )
        else
          ...logs.take(5).map((log) {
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
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text('Intensity: ${log.intensity}/5'),
                      const SizedBox(width: 16),
                      Text('Trigger: ${log.trigger}'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        resisted ? Icons.check_circle : Icons.cancel,
                        size: 16,
                        color: resisted ? AppTheme.recoveryGreen : AppTheme.relapseRed,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        resisted ? 'Survived' : 'Relapsed',
                        style: TextStyle(
                          color: resisted ? AppTheme.recoveryGreen : AppTheme.relapseRed,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
