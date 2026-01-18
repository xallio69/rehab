import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/journey.dart';
import '../services/storage_service.dart';
import '../services/journey_service.dart';
import '../widgets/journey_card.dart';
import 'journey_story_screen.dart';
import 'podcast_screen.dart';

class JourneysBrowserScreen extends StatefulWidget {
  final StorageService storage;
  final JourneyService journeyService;

  const JourneysBrowserScreen({
    super.key,
    required this.storage,
    required this.journeyService,
  });

  @override
  State<JourneysBrowserScreen> createState() => _JourneysBrowserScreenState();
}

class _JourneysBrowserScreenState extends State<JourneysBrowserScreen> {
  String _selectedFilter = 'all';

  List<Journey> _getFilteredJourneys() {
    var journeys = widget.journeyService.allJourneys;

    if (_selectedFilter != 'all') {
      journeys = journeys.where((j) => j.arc == _selectedFilter).toList();
    }

    // Sort by engagement
    journeys.sort((a, b) => b.totalScore.compareTo(a.totalScore));

    return journeys.take(50).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.storage.getUser();
    final userDay = user?.dayCount ?? 0;
    final journeys = _getFilteredJourneys();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journeys'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User day info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Your Day: $userDay',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 14,
              ),
            ),
          ),

          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildFilterChip('all', 'All'),
                _buildFilterChip('recovery', 'Recovery'),
                _buildFilterChip('relapse', 'Relapse'),
                _buildFilterChip('struggling', 'Struggling'),
                _buildFilterChip('victory', 'Victory'),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Section: Unlocked
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'UNLOCKED · Day 1-${userDay + 5} Stories',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                letterSpacing: 1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          // Journeys list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: journeys.length + 2, // +2 for locked section
              itemBuilder: (context, index) {
                if (index < journeys.length) {
                  final journey = journeys[index];
                  return JourneyCard(
                    journey: journey,
                    onPlay: () => _playJourney(journey),
                    onListen: () => _listenJourney(journey),
                  );
                } else if (index == journeys.length) {
                  // Locked section header
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(color: AppTheme.textSecondary),
                        const SizedBox(height: 16),
                        Text(
                          '🔒 LOCKED · Reach Day ${_getNextUnlockDay(userDay)}',
                          style: const TextStyle(
                            color: AppTheme.lockedGray,
                            fontSize: 12,
                            letterSpacing: 1,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  // Locked teaser card
                  return JourneyCard(
                    journey: Journey(
                      id: 'locked',
                      username: '???',
                      primaryAddiction: 'unknown',
                      arc: 'victory',
                      entryCount: 0,
                      totalScore: 0,
                      summary: 'Long-term success stories await...',
                      entries: [],
                    ),
                    onPlay: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Reach Day ${_getNextUnlockDay(userDay)} to unlock'),
                          backgroundColor: AppTheme.lockedGray,
                        ),
                      );
                    },
                    isLocked: true,
                    unlocksAtDay: _getNextUnlockDay(userDay),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String id, String label) {
    final selected = _selectedFilter == id;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _selectedFilter = id),
        backgroundColor: AppTheme.cardBackground,
        selectedColor: AppTheme.primaryAccent,
        labelStyle: TextStyle(
          color: selected ? Colors.white : AppTheme.textSecondary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        side: BorderSide.none,
      ),
    );
  }

  void _playJourney(Journey journey) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JourneyStoryScreen(
          journey: journey,
          journeyService: widget.journeyService,
        ),
      ),
    );
  }

  void _listenJourney(Journey journey) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PodcastScreen(journey: journey),
      ),
    );
  }

  int _getNextUnlockDay(int currentDay) {
    const unlockDays = [7, 14, 30, 60, 90, 180, 365];
    for (final d in unlockDays) {
      if (currentDay < d) return d;
    }
    return 365;
  }
}
