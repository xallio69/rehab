import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/journey.dart';
import '../services/storage_service.dart';
import '../services/journey_service.dart';
import '../services/llm_service.dart';
import '../widgets/ai_download_card.dart';
import '../widgets/ai_response_card.dart';
import 'sos_screen.dart';
import 'log_craving_screen.dart';
import 'journey_story_screen.dart';
import 'podcast_screen.dart';

class HomeScreen extends StatefulWidget {
  final StorageService storage;
  final JourneyService journeyService;

  const HomeScreen({
    super.key,
    required this.storage,
    required this.journeyService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _llm = LLMService();

  List<Journey> _journeysForYou = [];
  String? _morningGreeting;
  bool _greetingLoading = false;

  @override
  void initState() {
    super.initState();
    _loadContent();
    _loadMorningGreeting();
  }

  void _loadContent() {
    final user = widget.storage.getUser();
    if (user == null) return;

    // Get journeys matched to user
    _journeysForYou = widget.journeyService.getForUser(
      addiction: user.addictionType,
      dayCount: user.dayCount,
      limit: 4,
    );

    setState(() {});
  }

  Future<void> _loadMorningGreeting() async {
    if (!_llm.isAvailable) return;

    final user = widget.storage.getUser();
    if (user == null) return;

    setState(() => _greetingLoading = true);

    // Get last trigger from recent craving logs
    final logs = widget.storage.getCravingLogs();
    String? lastTrigger;
    if (logs.isNotEmpty) {
      logs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      lastTrigger = logs.first.trigger;
    }

    try {
      final greeting = await _llm.morningGreeting(
        user: user,
        lastTrigger: lastTrigger,
      );
      if (mounted) {
        setState(() {
          _morningGreeting = greeting;
          _greetingLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _greetingLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.storage.getUser();
    final dayCount = user?.dayCount ?? 0;
    final nextMilestone = _getNextMilestone(dayCount);
    final progress = dayCount / nextMilestone;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            // TODO: Open drawer
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.headphones),
            onPressed: () {
              if (_journeysForYou.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PodcastScreen(journey: _journeysForYou.first),
                  ),
                );
              }
            },
            tooltip: 'Podcast Mode',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Day counter
                  Text(
                    'DAY $dayCount',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 16),

                  // Progress to next milestone
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress.clamp(0.0, 1.0),
                            backgroundColor: AppTheme.textSecondary.withOpacity(0.2),
                            valueColor: const AlwaysStoppedAnimation(AppTheme.recoveryGreen),
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$dayCount / $nextMilestone days to unlock next tier',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // AI Morning Greeting (if available)
            if (_morningGreeting != null || _greetingLoading)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AIResponseCard(
                  response: _morningGreeting,
                  isLoading: _greetingLoading,
                ),
              ),

            // AI Download Card (if not downloaded)
            AIDownloadCard(
              onDownloadComplete: () {
                _loadMorningGreeting();
              },
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const SizedBox(height: 8),

                  // SOS Button
                  _buildSOSButton(),
                  const SizedBox(height: 16),

                  // Action buttons row
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LogCravingScreen(
                                  storage: widget.storage,
                                  journeyService: widget.journeyService,
                                ),
                              ),
                            );
                          },
                          child: const Text('Log Moment'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('You\'re doing great!'),
                                backgroundColor: AppTheme.recoveryGreen,
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppTheme.recoveryGreen),
                            foregroundColor: AppTheme.recoveryGreen,
                          ),
                          child: const Text('I\'m Okay'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Today's wisdom
                  _buildWisdomSection(),
                  const SizedBox(height: 32),

                  // Journeys for you
                  _buildJourneysSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSOSButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SOSScreen(
                storage: widget.storage,
                journeyService: widget.journeyService,
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.relapseRed,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.warning_amber, size: 24),
            SizedBox(width: 12),
            Text(
              "I'M STRUGGLING",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWisdomSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.auto_stories, size: 20, color: AppTheme.textSecondary),
            SizedBox(width: 8),
            Text(
              "TODAY'S WISDOM",
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                letterSpacing: 1,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.primaryAccent.withOpacity(0.3),
            ),
          ),
          child: Column(
            children: [
              const Text(
                '"He who conquers himself is the mightiest warrior."',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontStyle: FontStyle.italic,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                '— Confucius',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite, size: 14, color: AppTheme.meToo.withOpacity(0.7)),
                  const SizedBox(width: 4),
                  const Text(
                    '2,847 felt this',
                    style: TextStyle(
                      color: AppTheme.meToo,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildJourneysSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.people, size: 20, color: AppTheme.textSecondary),
            const SizedBox(width: 8),
            const Text(
              "JOURNEYS FOR YOU",
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                letterSpacing: 1,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {
                // Navigate handled by bottom nav
              },
              child: const Text(
                'See All →',
                style: TextStyle(color: AppTheme.primaryAccent),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Horizontal scroll of journey cards
        SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _journeysForYou.length + 1,
            itemBuilder: (context, index) {
              if (index < _journeysForYou.length) {
                final journey = _journeysForYou[index];
                return _buildJourneyTile(journey);
              } else {
                return _buildLockedTile();
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildJourneyTile(Journey journey) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => JourneyStoryScreen(
              journey: journey,
              journeyService: widget.journeyService,
            ),
          ),
        );
      },
      child: Container(
        width: 100,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: AppTheme.cardBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.getArcColor(journey.arc),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(journey.arcEmoji, style: const TextStyle(fontSize: 20)),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${journey.entryCount}',
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              journey.username.length > 10
                  ? '${journey.username.substring(0, 10)}...'
                  : journey.username,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
              ),
            ),
            Text(
              'Day ${journey.firstDay ?? "?"}',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLockedTile() {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.lockedGray.withOpacity(0.5)),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.lock, color: AppTheme.lockedGray, size: 32),
          SizedBox(height: 8),
          Text(
            '???',
            style: TextStyle(
              color: AppTheme.lockedGray,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Day 30',
            style: TextStyle(
              color: AppTheme.lockedGray,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  int _getNextMilestone(int currentDay) {
    const milestones = [7, 14, 30, 60, 90, 180, 365];
    for (final m in milestones) {
      if (currentDay < m) return m;
    }
    return 365;
  }
}
