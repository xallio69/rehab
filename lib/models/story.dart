class Story {
  final String id;
  final String subreddit;
  final String addictionType;
  final String title;
  final String body;
  final int score;
  final int numComments;
  final String url;
  final int? dayCount;
  final List<String> emotionalState;
  final int intensity;

  Story({
    required this.id,
    required this.subreddit,
    required this.addictionType,
    required this.title,
    required this.body,
    required this.score,
    required this.numComments,
    required this.url,
    this.dayCount,
    this.emotionalState = const [],
    this.intensity = 3,
  });

  factory Story.fromJson(Map<String, dynamic> json) => Story(
    id: json['id'] ?? '',
    subreddit: json['subreddit'] ?? '',
    addictionType: json['addiction_type'] ?? 'general',
    title: json['title'] ?? '',
    body: json['body'] ?? '',
    score: json['score'] ?? 0,
    numComments: json['num_comments'] ?? 0,
    url: json['url'] ?? '',
    dayCount: json['day_count'],
    emotionalState: List<String>.from(json['emotional_state'] ?? []),
    intensity: json['intensity'] ?? 3,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'subreddit': subreddit,
    'addiction_type': addictionType,
    'title': title,
    'body': body,
    'score': score,
    'num_comments': numComments,
    'url': url,
    'day_count': dayCount,
    'emotional_state': emotionalState,
    'intensity': intensity,
  };
}
