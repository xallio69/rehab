class Quote {
  final String quote;
  final String? source;
  final String? workTitle;
  final int charCount;

  Quote({
    required this.quote,
    this.source,
    this.workTitle,
    required this.charCount,
  });

  factory Quote.fromJson(Map<String, dynamic> json) => Quote(
    quote: json['quote'] ?? '',
    source: json['source'],
    workTitle: json['work_title'],
    charCount: json['char_count'] ?? json['quote']?.length ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'quote': quote,
    'source': source,
    'work_title': workTitle,
    'char_count': charCount,
  };
}
