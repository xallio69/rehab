import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/journey.dart';
import '../services/journey_service.dart';
import '../widgets/me_too_button.dart';
import 'podcast_screen.dart';

class JourneyStoryScreen extends StatefulWidget {
  final Journey journey;
  final JourneyService journeyService;

  const JourneyStoryScreen({
    super.key,
    required this.journey,
    required this.journeyService,
  });

  @override
  State<JourneyStoryScreen> createState() => _JourneyStoryScreenState();
}

class _JourneyStoryScreenState extends State<JourneyStoryScreen> {
  int _currentIndex = 0;

  void _next() {
    if (_currentIndex < widget.journey.entries.length - 1) {
      setState(() => _currentIndex++);
    }
  }

  void _previous() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.journey.entries[_currentIndex];
    final progress = (_currentIndex + 1) / widget.journey.entries.length;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: GestureDetector(
          onTapUp: (details) {
            final screenWidth = MediaQuery.of(context).size.width;
            if (details.globalPosition.dx < screenWidth / 2) {
              _previous();
            } else {
              _next();
            }
          },
          onVerticalDragEnd: (details) {
            if (details.primaryVelocity! > 300) {
              Navigator.pop(context);
            }
          },
          child: Container(
            color: AppTheme.background,
            child: Column(
              children: [
                // Progress bar
                _buildProgressBar(progress),

                // Header
                _buildHeader(),

                // Content
                Expanded(
                  child: _buildEntryCard(entry),
                ),

                // Me Too + Listen buttons
                _buildBottomActions(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar(double progress) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: List.generate(widget.journey.entries.length, (index) {
          final isActive = index == _currentIndex;
          final isPast = index < _currentIndex;
          return Expanded(
            child: Container(
              height: 3,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: isPast || isActive
                    ? AppTheme.textPrimary
                    : AppTheme.textSecondary.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.getArcColor(widget.journey.arc),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${widget.journey.username}'s Journey",
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${widget.journey.primaryAddiction} · ${widget.journey.arc}',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${_currentIndex + 1}/${widget.journey.entries.length}',
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.close, color: AppTheme.textPrimary),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryCard(JourneyEntry entry) {
    // Extract day from entry if possible
    String? dayText;
    final text = '${entry.title ?? ''} ${entry.body}'.toLowerCase();
    final dayMatch = RegExp(r'day\s*(\d+)').firstMatch(text);
    if (dayMatch != null) {
      dayText = 'DAY ${dayMatch.group(1)}';
    }

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.cardBackground,
          borderRadius: BorderRadius.circular(20),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (dayText != null) ...[
                Text(
                  dayText,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (entry.title != null && entry.title!.isNotEmpty) ...[
                Text(
                  entry.title!,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
              ],
              Text(
                entry.body.length > 500
                    ? '${entry.body.substring(0, 500)}...'
                    : entry.body,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  height: 1.6,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Text(
                'r/${entry.subreddit}',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Me too count
          Text(
            '♡ ${widget.journey.meTooCount} felt this',
            style: const TextStyle(
              color: AppTheme.meToo,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),

          // Me Too button
          MeTooButton(
            onTap: () {
              widget.journeyService.incrementMeToo(widget.journey.id);
              setState(() {});
            },
          ),

          const SizedBox(height: 12),

          // Navigation hint
          const Text(
            '← TAP TO NAVIGATE →',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
              letterSpacing: 1,
            ),
          ),

          const SizedBox(height: 16),

          // Listen button
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PodcastScreen(
                    journey: widget.journey,
                    startIndex: _currentIndex,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.headphones, color: AppTheme.primaryAccent),
            label: const Text(
              'Listen to this journey',
              style: TextStyle(color: AppTheme.primaryAccent),
            ),
          ),
        ],
      ),
    );
  }
}
