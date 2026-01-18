import 'package:flutter/foundation.dart';
import '../models/journey.dart';

enum AudioState { stopped, playing, paused }

/// Audio service for TTS playback
/// Note: TTS functionality is disabled in this build
class AudioService extends ChangeNotifier {
  AudioState _state = AudioState.stopped;
  Journey? _currentJourney;
  int _currentEntryIndex = 0;

  AudioState get state => _state;
  Journey? get currentJourney => _currentJourney;
  int get currentEntryIndex => _currentEntryIndex;
  JourneyEntry? get currentEntry =>
      _currentJourney?.entries.isNotEmpty == true
          ? _currentJourney!.entries[_currentEntryIndex]
          : null;

  Future<void> playJourney(Journey journey, {int startIndex = 0}) async {
    _currentJourney = journey;
    _currentEntryIndex = startIndex;
    _state = AudioState.playing;
    notifyListeners();
    // TTS disabled - just simulate playing
  }

  Future<void> pause() async {
    _state = AudioState.paused;
    notifyListeners();
  }

  Future<void> resume() async {
    _state = AudioState.playing;
    notifyListeners();
  }

  Future<void> stop() async {
    _state = AudioState.stopped;
    _currentJourney = null;
    _currentEntryIndex = 0;
    notifyListeners();
  }

  Future<void> nextEntry() async {
    if (_currentJourney == null) return;
    if (_currentEntryIndex < _currentJourney!.entries.length - 1) {
      _currentEntryIndex++;
      notifyListeners();
    }
  }

  Future<void> previousEntry() async {
    if (_currentJourney == null) return;
    if (_currentEntryIndex > 0) {
      _currentEntryIndex--;
      notifyListeners();
    }
  }
}
