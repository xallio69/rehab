import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/journey.dart';

class JourneyCard extends StatelessWidget {
  final Journey journey;
  final VoidCallback onPlay;
  final VoidCallback? onListen;
  final bool isLocked;
  final int? unlocksAtDay;

  const JourneyCard({
    super.key,
    required this.journey,
    required this.onPlay,
    this.onListen,
    this.isLocked = false,
    this.unlocksAtDay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLocked ? null : onPlay,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                Row(
                  children: [
                    // Arc indicator
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isLocked
                            ? AppTheme.lockedGray
                            : AppTheme.getArcColor(journey.arc),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: isLocked
                            ? const Icon(Icons.lock, size: 16, color: Colors.white)
                            : Text(
                                journey.arcEmoji,
                                style: const TextStyle(fontSize: 14),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Title and meta
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isLocked
                                ? '???'
                                : "${journey.username}'s ${_capitalizeArc(journey.arc)}",
                            style: TextStyle(
                              color: isLocked
                                  ? AppTheme.textSecondary
                                  : AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            isLocked
                                ? '??? · ?? entries'
                                : '${journey.primaryAddiction} · ${journey.entryCount} entries',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Entry count badge
                    if (!isLocked)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryAccent.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.play_arrow,
                              size: 14,
                              color: AppTheme.primaryAccent,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '${journey.entryCount}',
                              style: const TextStyle(
                                color: AppTheme.primaryAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                // Summary or locked message
                Text(
                  isLocked
                      ? 'Unlocks at Day ${unlocksAtDay ?? 30}'
                      : journey.summary.isNotEmpty
                          ? '"${journey.summary}"'
                          : 'Tap to view journey',
                  style: TextStyle(
                    color: isLocked
                        ? AppTheme.textSecondary
                        : AppTheme.textPrimary,
                    fontStyle: isLocked ? FontStyle.normal : FontStyle.italic,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                if (!isLocked) ...[
                  const SizedBox(height: 12),

                  // Bottom row
                  Row(
                    children: [
                      // Me too count
                      Icon(
                        Icons.favorite,
                        size: 14,
                        color: AppTheme.meToo.withOpacity(0.7),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatCount(journey.meTooCount),
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),

                      const Spacer(),

                      // Play button
                      TextButton(
                        onPressed: onPlay,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          '▶ Play',
                          style: TextStyle(
                            color: AppTheme.primaryAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      // Listen button
                      if (onListen != null)
                        TextButton.icon(
                          onPressed: onListen,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: const Icon(
                            Icons.headphones,
                            size: 16,
                            color: AppTheme.textSecondary,
                          ),
                          label: const Text(
                            'Listen',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _capitalizeArc(String arc) {
    if (arc.isEmpty) return arc;
    return '${arc[0].toUpperCase()}${arc.substring(1)}';
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}k';
    }
    return count.toString();
  }
}
