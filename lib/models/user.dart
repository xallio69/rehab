class User {
  final String id;
  final String addictionType;
  final DateTime startDate;
  final List<String> triggers;
  int currentStreak;
  int longestStreak;

  User({
    required this.id,
    required this.addictionType,
    required this.startDate,
    this.triggers = const [],
    this.currentStreak = 0,
    this.longestStreak = 0,
  });

  int get dayCount => DateTime.now().difference(startDate).inDays;

  Map<String, dynamic> toJson() => {
    'id': id,
    'addiction_type': addictionType,
    'start_date': startDate.toIso8601String(),
    'triggers': triggers,
    'current_streak': currentStreak,
    'longest_streak': longestStreak,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    addictionType: json['addiction_type'],
    startDate: DateTime.parse(json['start_date']),
    triggers: List<String>.from(json['triggers'] ?? []),
    currentStreak: json['current_streak'] ?? 0,
    longestStreak: json['longest_streak'] ?? 0,
  );
}
