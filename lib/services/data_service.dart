import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/story.dart';
import '../models/quote.dart';

class DataService {
  List<Story> _stories = [];
  List<Quote> _quotes = [];
  bool _loaded = false;

  Future<void> loadData() async {
    if (_loaded) return;

    // Load stories for each addiction type
    final addictionTypes = [
      'alcohol', 'porn', 'drugs', 'gaming', 'gambling', 'other'
    ];

    for (final type in addictionTypes) {
      try {
        final data = await rootBundle.loadString('assets/data/stories_$type.json');
        final List<dynamic> list = jsonDecode(data);
        _stories.addAll(list.map((e) => Story.fromJson(e)));
      } catch (e) {
        // File might not exist yet
      }
    }

    // Load quotes
    try {
      final alphaData = await rootBundle.loadString('assets/data/quotes_alpha.json');
      final List<dynamic> alphaList = jsonDecode(alphaData);
      _quotes.addAll(alphaList.map((e) => Quote.fromJson(e)));
    } catch (e) {}

    try {
      final loveData = await rootBundle.loadString('assets/data/quotes_love.json');
      final List<dynamic> loveList = jsonDecode(loveData);
      _quotes.addAll(loveList.map((e) => Quote.fromJson(e)));
    } catch (e) {}

    _loaded = true;
  }

  List<Story> get stories => _stories;
  List<Quote> get quotes => _quotes;

  List<Story> getStoriesByType(String addictionType) =>
      _stories.where((s) => s.addictionType == addictionType).toList();
}
