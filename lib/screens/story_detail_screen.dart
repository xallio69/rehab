import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../models/story.dart';

class StoryDetailScreen extends StatelessWidget {
  final Story story;

  const StoryDetailScreen({super.key, required this.story});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Subreddit and meta
            Text(
              'r/${story.subreddit}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.primaryAccent,
              ),
            ),
            if (story.dayCount != null)
              Text(
                'Day ${story.dayCount} of their journey',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            const SizedBox(height: 16),

            // Title
            Text(
              story.title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),

            // Body
            Text(
              story.body,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),

            // Stats
            const Divider(color: AppTheme.textSecondary),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.arrow_upward, color: AppTheme.primaryAccent, size: 20),
                const SizedBox(width: 4),
                Text('${story.score}'),
                const SizedBox(width: 16),
                const Icon(Icons.chat_bubble_outline, color: AppTheme.textSecondary, size: 20),
                const SizedBox(width: 4),
                Text('${story.numComments} comments'),
              ],
            ),
            const SizedBox(height: 24),

            // View on Reddit button
            if (story.url.isNotEmpty)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final uri = Uri.parse(story.url);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.textPrimary,
                    side: const BorderSide(color: AppTheme.textSecondary),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('View on Reddit'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
