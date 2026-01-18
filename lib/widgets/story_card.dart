import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/story.dart';

class StoryCard extends StatelessWidget {
  final Story story;
  final VoidCallback? onTap;

  const StoryCard({
    super.key,
    required this.story,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.cardBackground,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Text(
                    'r/${story.subreddit}',
                    style: TextStyle(
                      color: AppTheme.primaryAccent,
                      fontSize: 12,
                    ),
                  ),
                  if (story.dayCount != null) ...[
                    const Text(' · ', style: TextStyle(color: AppTheme.textSecondary)),
                    Text(
                      'Day ${story.dayCount}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),

              // Title
              Text(
                story.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),

              // Preview
              if (story.body.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  story.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],

              const SizedBox(height: 12),

              // Footer
              Row(
                children: [
                  const Icon(Icons.arrow_upward, color: AppTheme.primaryAccent, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    '${story.score}',
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  if (story.numComments > 0) ...[
                    const SizedBox(width: 16),
                    const Icon(Icons.chat_bubble_outline, color: AppTheme.textSecondary, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${story.numComments}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
