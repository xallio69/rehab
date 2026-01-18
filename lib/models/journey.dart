class Journey {
  final String id;
  final String username;
  final String primaryAddiction;
  final String arc; // recovery, relapse, struggling, victory, etc.
  final int entryCount;
  final int totalScore;
  final String summary;
  final List<JourneyEntry> entries;
  int meTooCount;

  Journey({
    required this.id,
    required this.username,
    required this.primaryAddiction,
    required this.arc,
    required this.entryCount,
    required this.totalScore,
    required this.summary,
    required this.entries,
    this.meTooCount = 0,
  });

  factory Journey.fromJson(Map<String, dynamic> json) {
    final entriesJson = json['entries'] as List<dynamic>? ?? [];
    return Journey(
      id: json['username'] ?? '',
      username: json['username'] ?? 'Anonymous',
      primaryAddiction: json['addiction'] ?? json['primary_addiction'] ?? 'unknown',
      arc: json['arc'] ?? 'unknown',
      entryCount: json['entry_count'] ?? entriesJson.length,
      totalScore: json['total_score'] ?? 0,
      summary: json['summary'] ?? '',
      entries: entriesJson.map((e) => JourneyEntry.fromJson(e)).toList(),
      meTooCount: json['total_score'] ?? 0, // Use Reddit score as initial "me too"
    );
  }

  // Get the arc color
  String get arcEmoji {
    switch (arc) {
      case 'recovery':
        return '🟢';
      case 'relapse':
        return '🔴';
      case 'struggling':
        return '🟡';
      case 'victory':
        return '🏆';
      case 'rock_bottom':
        return '⬛';
      case 'support_giver':
        return '💜';
      default:
        return '⚪';
    }
  }

  // Get day range
  int? get firstDay => entries.isNotEmpty ? _extractDay(entries.first) : null;
  int? get lastDay => entries.isNotEmpty ? _extractDay(entries.last) : null;

  int? _extractDay(JourneyEntry entry) {
    // Try to extract day from title or body
    final text = '${entry.title ?? ''} ${entry.body}'.toLowerCase();
    final dayMatch = RegExp(r'day\s*(\d+)').firstMatch(text);
    if (dayMatch != null) {
      return int.tryParse(dayMatch.group(1) ?? '');
    }
    return null;
  }
}

class JourneyEntry {
  final String type; // 'post' or 'comment'
  final String subreddit;
  final String? title;
  final String body;
  final int score;
  final int timestamp;

  JourneyEntry({
    required this.type,
    required this.subreddit,
    this.title,
    required this.body,
    required this.score,
    required this.timestamp,
  });

  factory JourneyEntry.fromJson(Map<String, dynamic> json) => JourneyEntry(
    type: json['type'] ?? 'post',
    subreddit: json['subreddit'] ?? '',
    title: json['title'],
    body: json['body'] ?? '',
    score: json['score'] ?? 0,
    timestamp: (json['timestamp'] ?? 0).toInt(),
  );

  DateTime get date => DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
}
