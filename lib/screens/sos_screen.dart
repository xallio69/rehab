import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/journey.dart';
import '../services/storage_service.dart';
import '../services/journey_service.dart';
import '../services/llm_service.dart';
import '../widgets/ai_response_card.dart';
import 'journey_story_screen.dart';
import 'podcast_screen.dart';
import 'craving_success_screen.dart';

class SOSScreen extends StatefulWidget {
  final StorageService storage;
  final JourneyService journeyService;

  const SOSScreen({
    super.key,
    required this.storage,
    required this.journeyService,
  });

  @override
  State<SOSScreen> createState() => _SOSScreenState();
}

class _SOSScreenState extends State<SOSScreen> {
  final _llm = LLMService();

  String? _selectedSituation;
  Journey? _matchedJourney;
  String? _aiResponse;
  bool _aiLoading = false;
  String? _aiError;

  final _situations = [
    ('craving', 'Intense craving', Icons.warning_amber),
    ('relapsed', 'I just relapsed', Icons.sentiment_very_dissatisfied),
    ('hopeless', 'Feeling hopeless', Icons.cloud),
    ('angry', 'Angry at myself', Icons.sentiment_dissatisfied),
    ('desperate', "Can't do this anymore", Icons.sentiment_very_dissatisfied),
  ];

  void _onSituationSelected(String situation) async {
    final user = widget.storage.getUser();
    if (user == null) return;

    setState(() {
      _selectedSituation = situation;
      _aiResponse = null;
      _aiLoading = _llm.isAvailable;
      _aiError = null;
    });

    // 1. Rule-based journey match (instant)
    final journeys = widget.journeyService.getForUser(
      addiction: user.addictionType,
      dayCount: user.dayCount,
      limit: 10,
    );

    Journey? matched;
    switch (situation) {
      case 'craving':
        matched = journeys.firstWhere(
          (j) => j.arc == 'struggling' || j.arc == 'recovery',
          orElse: () => journeys.first,
        );
        break;
      case 'relapsed':
        matched = journeys.firstWhere(
          (j) => j.arc == 'relapse' || j.arc == 'recovery',
          orElse: () => journeys.first,
        );
        break;
      case 'hopeless':
      case 'desperate':
        matched = journeys.firstWhere(
          (j) => j.arc == 'rock_bottom' || j.arc == 'victory',
          orElse: () => journeys.first,
        );
        break;
      case 'angry':
        matched = journeys.firstWhere(
          (j) => j.arc == 'struggling' || j.arc == 'recovery',
          orElse: () => journeys.first,
        );
        break;
      default:
        matched = journeys.isNotEmpty ? journeys.first : null;
    }

    setState(() => _matchedJourney = matched);

    // 2. LLM response (if available, async)
    if (_llm.isAvailable) {
      try {
        final response = await _llm.crisisResponse(
          addiction: user.addictionType,
          dayCount: user.dayCount,
          situation: _getSituationText(situation),
        );
        if (mounted) {
          setState(() {
            _aiResponse = response;
            _aiLoading = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _aiError = 'Could not generate response';
            _aiLoading = false;
          });
        }
      }
    }
  }

  String _getSituationText(String id) {
    switch (id) {
      case 'craving':
        return 'intense craving';
      case 'relapsed':
        return 'just relapsed and feeling terrible';
      case 'hopeless':
        return 'hopeless, like nothing will ever change';
      case 'angry':
        return 'angry at myself for being weak';
      case 'desperate':
        return 'desperate, like I can\'t continue';
      default:
        return 'struggling';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.relapseRed.withOpacity(0.1),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning_amber,
              size: 48,
              color: AppTheme.relapseRed,
            ),
            const SizedBox(height: 16),
            const Text(
              "I'M STRUGGLING",
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              "What's happening right now?",
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 16),

            // Situation buttons
            ..._situations.map((s) => _buildSituationButton(
                  id: s.$1,
                  label: s.$2,
                  icon: s.$3,
                )),

            if (_selectedSituation != null) ...[
              const SizedBox(height: 24),

              // AI Response (if available)
              AIResponseCard(
                response: _aiResponse,
                isLoading: _aiLoading,
                error: _aiError,
              ),

              if (_matchedJourney != null) ...[
                const Divider(color: AppTheme.textSecondary),
                const SizedBox(height: 24),

                const Text(
                  'SOMEONE WHO FELT THIS',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),

                // Matched story card
                _buildMatchedStoryCard(),
              ],

              // "I Made It" button
              const SizedBox(height: 32),
              _buildMadeItButton(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMadeItButton() {
    // Get most recent craving log for intensity/trigger info
    final logs = widget.storage.getCravingLogs();
    final recentLog = logs.isNotEmpty ? logs.last : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          const Text(
            'When you feel ready...',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CravingSuccessScreen(
                      storage: widget.storage,
                      trigger: recentLog?.trigger ?? _getSituationText(_selectedSituation ?? 'craving'),
                      intensity: recentLog?.intensity ?? 3,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.recoveryGreen,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'I MADE IT THROUGH',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSituationButton({
    required String id,
    required String label,
    required IconData icon,
  }) {
    final selected = _selectedSituation == id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: selected
            ? AppTheme.relapseRed.withOpacity(0.2)
            : AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => _onSituationSelected(id),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: selected ? AppTheme.relapseRed : AppTheme.textSecondary,
                ),
                const SizedBox(width: 16),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
                    fontSize: 16,
                  ),
                ),
                const Spacer(),
                if (selected)
                  const Icon(Icons.check, color: AppTheme.relapseRed),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMatchedStoryCard() {
    final journey = _matchedJourney!;
    final firstEntry = journey.entries.isNotEmpty ? journey.entries.first : null;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          if (firstEntry != null) ...[
            Text(
              firstEntry.body.length > 200
                  ? '"${firstEntry.body.substring(0, 200)}..."'
                  : '"${firstEntry.body}"',
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 16,
                fontStyle: FontStyle.italic,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
          ],
          Text(
            '— ${journey.username} · Day ${journey.firstDay ?? "?"}',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.favorite, size: 14, color: AppTheme.meToo.withOpacity(0.7)),
              const SizedBox(width: 4),
              Text(
                '${journey.meTooCount} felt this',
                style: const TextStyle(
                  color: AppTheme.meToo,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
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
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Play Journey'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryAccent,
                    side: const BorderSide(color: AppTheme.primaryAccent),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PodcastScreen(journey: journey),
                      ),
                    );
                  },
                  icon: const Icon(Icons.headphones),
                  label: const Text('Listen'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              // Show another matched journey
              final user = widget.storage.getUser();
              if (user != null) {
                final journeys = widget.journeyService.getForUser(
                  addiction: user.addictionType,
                  dayCount: user.dayCount,
                  limit: 20,
                );
                if (journeys.length > 1) {
                  final other = journeys.firstWhere(
                    (j) => j.id != _matchedJourney!.id,
                    orElse: () => journeys.first,
                  );
                  setState(() => _matchedJourney = other);
                }
              }
            },
            child: const Text(
              'Show me another →',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
