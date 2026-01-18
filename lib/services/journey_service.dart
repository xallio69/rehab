import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/journey.dart';

class JourneyService {
  List<Journey> _journeys = [];
  bool _loaded = false;

  Future<void> loadJourneys() async {
    if (_loaded) return;

    // Try loading sample journeys first (for development/testing)
    try {
      final data = await rootBundle.loadString('assets/data/sample_journeys.json');
      final List<dynamic> list = jsonDecode(data);
      _journeys.addAll(list.map((e) => Journey.fromJson(e)));
    } catch (e) {
      // Sample file might not exist
    }

    // Also try loading per-addiction files (production data)
    final addictionTypes = [
      'alcohol', 'drugs', 'porn', 'gambling',
      'gaming', 'food', 'nicotine', 'other'
    ];

    for (final type in addictionTypes) {
      try {
        final data = await rootBundle.loadString('assets/data/journeys_$type.json');
        final List<dynamic> list = jsonDecode(data);
        _journeys.addAll(list.map((e) => Journey.fromJson(e)));
      } catch (e) {
        // File might not exist yet
      }
    }

    _loaded = true;
  }

  List<Journey> get allJourneys => _journeys;

  // Get journeys by arc type
  List<Journey> getByArc(String arc) =>
      _journeys.where((j) => j.arc == arc).toList();

  // Get journeys by addiction type
  List<Journey> getByAddiction(String addiction) =>
      _journeys.where((j) => j.primaryAddiction == addiction).toList();

  // Get journeys for user's current situation
  List<Journey> getForUser({
    required String addiction,
    required int dayCount,
    int limit = 10,
  }) {
    // Filter by addiction and sort by relevance
    var filtered = _journeys.where((j) {
      // Match addiction type (fuzzy)
      final addictionMatch = j.primaryAddiction.toLowerCase().contains(addiction.toLowerCase()) ||
          addiction.toLowerCase().contains(j.primaryAddiction.toLowerCase()) ||
          j.primaryAddiction == 'unknown';
      return addictionMatch;
    }).toList();

    // Sort by engagement
    filtered.sort((a, b) => b.totalScore.compareTo(a.totalScore));

    return filtered.take(limit).toList();
  }

  // Get unlocked journeys based on day count
  List<Journey> getUnlocked(int userDayCount) {
    // Time-lock logic: can only see journeys with entries up to userDayCount + buffer
    final maxDay = userDayCount + 5;
    return _journeys.where((j) {
      final firstDay = j.firstDay ?? 0;
      return firstDay <= maxDay;
    }).toList();
  }

  // Get locked journeys (teasers)
  List<Journey> getLocked(int userDayCount) {
    final maxDay = userDayCount + 5;
    return _journeys.where((j) {
      final firstDay = j.firstDay ?? 0;
      return firstDay > maxDay;
    }).take(5).toList();
  }

  // Increment "me too" count locally
  void incrementMeToo(String journeyId) {
    final journey = _journeys.firstWhere(
      (j) => j.id == journeyId,
      orElse: () => throw Exception('Journey not found'),
    );
    journey.meTooCount++;
  }
}
