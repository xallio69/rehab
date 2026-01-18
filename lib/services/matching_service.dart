import 'dart:math';
import '../models/story.dart';
import '../models/quote.dart';
import 'data_service.dart';

class MatchingService {
  final DataService _dataService;
  final _random = Random();

  MatchingService(this._dataService);

  // Situation to quote theme mapping
  static const Map<String, List<String>> situationQuoteThemes = {
    'craving': ['discipline', 'endurance', 'strength', 'resistance', 'control'],
    'relapsed': ['forgiveness', 'rising', 'beginning', 'hope', 'continue'],
    'struggling': ['perseverance', 'suffering', 'endure', 'strength', 'battle'],
    'hopeless': ['purpose', 'meaning', 'fate', 'death', 'life'],
    'lonely': ['connection', 'universal', 'human', 'soul', 'together'],
    'angry': ['control', 'patience', 'peace', 'wisdom', 'calm'],
    'scared': ['courage', 'fear', 'brave', 'face', 'conquer'],
    'celebrating': ['victory', 'glory', 'pride', 'honor', 'triumph'],
    'rock_bottom': ['rise', 'fall', 'death', 'rebirth', 'phoenix'],
    'determined': ['warrior', 'fight', 'battle', 'conquer', 'master'],
  };

  // Emotional state compatibility
  static const Map<String, List<String>> emotionalCompatibility = {
    'craving': ['craving', 'struggling', 'determined'],
    'relapsed': ['relapsed', 'rock_bottom', 'hopeful'],
    'struggling': ['struggling', 'craving', 'determined', 'hopeful'],
    'hopeless': ['hopeless', 'rock_bottom', 'hopeful', 'grateful'],
    'lonely': ['lonely', 'struggling', 'venting'],
    'celebrating': ['celebrating', 'grateful', 'hopeful'],
    'rock_bottom': ['rock_bottom', 'relapsed', 'hopeful'],
    'determined': ['determined', 'hopeful', 'celebrating'],
    'grateful': ['grateful', 'celebrating', 'hopeful'],
  };

  double _scoreStory(Story story, String addiction, int dayCount, List<String> emotions) {
    double score = 0;

    // Addiction type match
    if (story.addictionType == addiction) {
      score += 50;
    } else if (story.addictionType == 'general') {
      score += 20;
    }

    // Day count similarity
    if (story.dayCount != null) {
      final diff = (dayCount - story.dayCount!).abs();
      if (diff <= 3) score += 30;
      else if (diff <= 7) score += 20;
      else if (diff <= 14) score += 10;
      else if (diff <= 30) score += 5;
    }

    // Emotional state match
    for (final emotion in emotions) {
      final compatible = emotionalCompatibility[emotion] ?? [emotion];
      for (final storyEmotion in story.emotionalState) {
        if (compatible.contains(storyEmotion)) {
          score += 15;
        }
      }
    }

    // Boost high-engagement
    if (story.score > 1000) score += 15;
    else if (story.score > 500) score += 10;
    else if (story.score > 100) score += 5;

    return score;
  }

  double _scoreQuote(Quote quote, List<String> emotions) {
    double score = 0;
    final text = quote.quote.toLowerCase();

    for (final emotion in emotions) {
      final themes = situationQuoteThemes[emotion] ?? [];
      for (final theme in themes) {
        if (text.contains(theme)) {
          score += 10;
        }
      }
    }

    // Prefer shorter quotes
    if (quote.charCount >= 50 && quote.charCount <= 80) {
      score += 10;
    } else if (quote.charCount >= 80 && quote.charCount <= 100) {
      score += 5;
    }

    return score;
  }

  MatchResult match({
    required String addiction,
    required int dayCount,
    required List<String> emotionalState,
    int numStories = 3,
  }) {
    // Score stories
    final scoredStories = _dataService.stories
        .map((s) => MapEntry(s, _scoreStory(s, addiction, dayCount, emotionalState)))
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Pick top stories with weighted randomization
    final topStories = scoredStories.take(20).toList();
    final selectedStories = <Story>[];

    while (selectedStories.length < numStories && topStories.isNotEmpty) {
      final totalWeight = topStories.fold(0.0, (sum, e) => sum + e.value);
      var r = _random.nextDouble() * totalWeight;

      for (var i = 0; i < topStories.length; i++) {
        r -= topStories[i].value;
        if (r <= 0) {
          selectedStories.add(topStories[i].key);
          topStories.removeAt(i);
          break;
        }
      }
    }

    // Score and pick quote
    final scoredQuotes = _dataService.quotes
        .map((q) => MapEntry(q, _scoreQuote(q, emotionalState)))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topQuotes = scoredQuotes.take(10).toList();
    final selectedQuote = topQuotes.isNotEmpty
        ? topQuotes[_random.nextInt(topQuotes.length)].key
        : (_dataService.quotes.isNotEmpty
            ? _dataService.quotes[_random.nextInt(_dataService.quotes.length)]
            : null);

    return MatchResult(
      quote: selectedQuote,
      stories: selectedStories,
    );
  }
}

class MatchResult {
  final Quote? quote;
  final List<Story> stories;

  MatchResult({this.quote, required this.stories});
}
