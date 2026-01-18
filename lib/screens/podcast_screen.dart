import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/journey.dart';
import '../services/audio_service.dart';
import '../widgets/me_too_button.dart';

class PodcastScreen extends StatefulWidget {
  final Journey journey;
  final int startIndex;

  const PodcastScreen({
    super.key,
    required this.journey,
    this.startIndex = 0,
  });

  @override
  State<PodcastScreen> createState() => _PodcastScreenState();
}

class _PodcastScreenState extends State<PodcastScreen> {
  late AudioService _audioService;

  @override
  void initState() {
    super.initState();
    _audioService = context.read<AudioService>();
    // Start playing
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _audioService.playJourney(widget.journey, startIndex: widget.startIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Consumer<AudioService>(
          builder: (context, audio, _) {
            final entry = audio.currentEntry;
            final entryIndex = audio.currentEntryIndex;
            final totalEntries = widget.journey.entries.length;

            return GestureDetector(
              onTap: () {
                // Tap anywhere for "Me too"
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('♡ Me too'),
                    backgroundColor: AppTheme.meToo,
                    duration: Duration(milliseconds: 500),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Spacer(),

                    // Headphones icon
                    const Icon(
                      Icons.headphones,
                      size: 64,
                      color: AppTheme.primaryAccent,
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'PODCAST MODE',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 48),

                    // Journey info card
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.cardBackground,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Text(
                            "${widget.journey.username}'s Journey",
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${widget.journey.primaryAddiction} · ${widget.journey.arc}',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Progress bar
                          LinearProgressIndicator(
                            value: (entryIndex + 1) / totalEntries,
                            backgroundColor: AppTheme.textSecondary.withOpacity(0.2),
                            valueColor: const AlwaysStoppedAnimation(AppTheme.primaryAccent),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Entry ${entryIndex + 1} of $totalEntries',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Playback controls
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.skip_previous, size: 40),
                          color: AppTheme.textPrimary,
                          onPressed: () => audio.previousEntry(),
                        ),
                        const SizedBox(width: 24),
                        IconButton(
                          icon: Icon(
                            audio.state == AudioState.playing
                                ? Icons.pause_circle_filled
                                : Icons.play_circle_filled,
                            size: 64,
                          ),
                          color: AppTheme.primaryAccent,
                          onPressed: () {
                            if (audio.state == AudioState.playing) {
                              audio.pause();
                            } else {
                              audio.resume();
                            }
                          },
                        ),
                        const SizedBox(width: 24),
                        IconButton(
                          icon: const Icon(Icons.skip_next, size: 40),
                          color: AppTheme.textPrimary,
                          onPressed: () => audio.nextEntry(),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Me too button
                    MeTooButton(onTap: () {}),

                    const Spacer(),

                    // Current text preview
                    if (entry != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.cardBackground,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.notes, size: 16, color: AppTheme.textSecondary),
                                SizedBox(width: 8),
                                Text(
                                  'Now playing:',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              entry.body.length > 150
                                  ? '"${entry.body.substring(0, 150)}..."'
                                  : '"${entry.body}"',
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 24),

                    // Exit button
                    TextButton(
                      onPressed: () {
                        audio.stop();
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'Exit Podcast Mode',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
