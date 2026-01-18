import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/story_card.dart';
import '../services/storage_service.dart';
import '../services/data_service.dart';
import '../models/story.dart';
import 'story_detail_screen.dart';

class StoriesScreen extends StatefulWidget {
  final StorageService storage;
  final DataService dataService;

  const StoriesScreen({
    super.key,
    required this.storage,
    required this.dataService,
  });

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  String _filter = 'all';
  List<Story> _filteredStories = [];

  @override
  void initState() {
    super.initState();
    _applyFilter();
  }

  void _applyFilter() {
    final user = widget.storage.getUser();
    var stories = widget.dataService.stories
        .where((s) => s.addictionType == user?.addictionType)
        .toList();

    switch (_filter) {
      case 'struggling':
        stories = stories.where((s) =>
            s.emotionalState.any((e) => ['struggling', 'craving', 'hopeless'].contains(e))
        ).toList();
        break;
      case 'victory':
        stories = stories.where((s) =>
            s.emotionalState.any((e) => ['celebrating', 'grateful', 'hopeful'].contains(e))
        ).toList();
        break;
    }

    // Sort by score
    stories.sort((a, b) => b.score.compareTo(a.score));

    setState(() {
      _filteredStories = stories.take(50).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stories'),
      ),
      body: Column(
        children: [
          // Filter chips
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All',
                  selected: _filter == 'all',
                  onTap: () {
                    setState(() => _filter = 'all');
                    _applyFilter();
                  },
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Struggling',
                  selected: _filter == 'struggling',
                  onTap: () {
                    setState(() => _filter = 'struggling');
                    _applyFilter();
                  },
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Victory',
                  selected: _filter == 'victory',
                  onTap: () {
                    setState(() => _filter = 'victory');
                    _applyFilter();
                  },
                ),
              ],
            ),
          ),

          // Stories list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filteredStories.length,
              itemBuilder: (context, index) {
                final story = _filteredStories[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: StoryCard(
                    story: story,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StoryDetailScreen(story: story),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryAccent : AppTheme.cardBackground,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppTheme.background : AppTheme.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
