class CravingLog {
  final String id;
  final DateTime timestamp;
  final int intensity;
  final String trigger;
  final String location;
  final String outcome; // 'resisted' or 'relapsed'

  CravingLog({
    required this.id,
    required this.timestamp,
    required this.intensity,
    required this.trigger,
    required this.location,
    required this.outcome,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'timestamp': timestamp.toIso8601String(),
    'intensity': intensity,
    'trigger': trigger,
    'location': location,
    'outcome': outcome,
  };

  factory CravingLog.fromJson(Map<String, dynamic> json) => CravingLog(
    id: json['id'],
    timestamp: DateTime.parse(json['timestamp']),
    intensity: json['intensity'],
    trigger: json['trigger'],
    location: json['location'],
    outcome: json['outcome'],
  );
}
