import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import '../models/user.dart';
import '../models/journey.dart';
import '../models/craving_log.dart';
import 'llm_prompts.dart';

/// Configuration for the local LLM
class LLMConfig {
  static const String modelName = 'qwen2.5-0.5b-instruct-q4_k_m.gguf';
  static const String modelUrl =
      'https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF/resolve/main/qwen2.5-0.5b-instruct-q4_k_m.gguf';
  static const int modelSizeBytes = 386 * 1024 * 1024; // ~386MB
  static const int contextSize = 1024;
  static const int defaultMaxTokens = 100;
  static const double defaultTemperature = 0.7;
}

/// Download progress callback
typedef DownloadProgressCallback = void Function(double progress, String status);

/// Local LLM Service for offline AI companion
///
/// Features:
/// - One-time model download (~350MB)
/// - On-device inference (no internet needed)
/// - Lazy loading (only loads model when needed)
/// - Memory management (unload when not in use)
class LLMService extends ChangeNotifier {
  // Singleton pattern for global access
  static final LLMService _instance = LLMService._internal();
  factory LLMService() => _instance;
  LLMService._internal();

  // State
  bool _modelDownloaded = false;
  bool _modelLoaded = false;
  bool _isDownloading = false;
  bool _isGenerating = false;
  double _downloadProgress = 0.0;
  String _downloadStatus = '';
  String? _error;

  // Native model handle (placeholder for actual llama.cpp binding)
  // ignore: unused_field
  dynamic _modelHandle;

  // Getters
  bool get isAvailable => _modelDownloaded;
  bool get isLoaded => _modelLoaded;
  bool get isDownloading => _isDownloading;
  bool get isGenerating => _isGenerating;
  double get downloadProgress => _downloadProgress;
  String get downloadStatus => _downloadStatus;
  String? get error => _error;
  String get modelSizeFormatted => '${(LLMConfig.modelSizeBytes / 1024 / 1024).round()}MB';

  /// Initialize service - check if model exists
  Future<void> init() async {
    final modelFile = await _getModelFile();
    _modelDownloaded = await modelFile.exists();
    notifyListeners();
  }

  /// Get model file path
  Future<File> _getModelFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final modelsDir = Directory('${dir.path}/models');
    if (!await modelsDir.exists()) {
      await modelsDir.create(recursive: true);
    }
    return File('${modelsDir.path}/${LLMConfig.modelName}');
  }

  /// Download the model file
  Future<bool> downloadModel({DownloadProgressCallback? onProgress}) async {
    if (_isDownloading) return false;
    if (_modelDownloaded) return true;

    _isDownloading = true;
    _downloadProgress = 0.0;
    _downloadStatus = 'Starting download...';
    _error = null;
    notifyListeners();

    try {
      final modelFile = await _getModelFile();

      // Create HTTP client
      final client = HttpClient();
      final request = await client.getUrl(Uri.parse(LLMConfig.modelUrl));
      final response = await request.close();

      if (response.statusCode != 200) {
        throw Exception('Download failed: HTTP ${response.statusCode}');
      }

      final totalBytes = response.contentLength;
      int receivedBytes = 0;

      final sink = modelFile.openWrite();

      await for (final chunk in response) {
        sink.add(chunk);
        receivedBytes += chunk.length;

        _downloadProgress = totalBytes > 0
            ? receivedBytes / totalBytes
            : receivedBytes / LLMConfig.modelSizeBytes;
        _downloadStatus = '${(receivedBytes / 1024 / 1024).toStringAsFixed(1)}MB / ${(totalBytes / 1024 / 1024).toStringAsFixed(1)}MB';

        onProgress?.call(_downloadProgress, _downloadStatus);
        notifyListeners();
      }

      await sink.close();
      client.close();

      _modelDownloaded = true;
      _downloadStatus = 'Download complete!';
      _isDownloading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString();
      _downloadStatus = 'Download failed';
      _isDownloading = false;
      notifyListeners();
      return false;
    }
  }

  /// Load model into memory
  Future<bool> loadModel() async {
    if (_modelLoaded) return true;
    if (!_modelDownloaded) return false;

    try {
      final modelFile = await _getModelFile();

      // TODO: Replace with actual llama.cpp binding
      // Example with fllama or llama_cpp_dart:
      // _modelHandle = await Llama.load(
      //   modelFile.path,
      //   contextSize: LLMConfig.contextSize,
      //   gpuLayers: 0, // CPU only for compatibility
      // );

      // Placeholder: simulate loading - verify file exists
      if (!await modelFile.exists()) return false;
      await Future.delayed(const Duration(milliseconds: 500));
      _modelHandle = true; // Placeholder

      _modelLoaded = true;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to load model: $e';
      notifyListeners();
      return false;
    }
  }

  /// Unload model to free memory
  void unloadModel() {
    if (!_modelLoaded) return;

    // TODO: Dispose actual model
    // _modelHandle?.dispose();

    _modelHandle = null;
    _modelLoaded = false;
    notifyListeners();
  }

  /// Generate text from prompt
  Future<String> _generate(String prompt, {int? maxTokens, double? temperature}) async {
    if (!_modelLoaded) {
      final loaded = await loadModel();
      if (!loaded) return '';
    }

    _isGenerating = true;
    notifyListeners();

    try {
      // TODO: Replace with actual inference
      // final response = await _modelHandle.generate(
      //   prompt,
      //   maxTokens: maxTokens ?? LLMConfig.defaultMaxTokens,
      //   temperature: temperature ?? LLMConfig.defaultTemperature,
      //   stopTokens: ['\n\n', '<|user|>', '<|endoftext|>'],
      // );

      // Placeholder: return mock response
      await Future.delayed(const Duration(milliseconds: 300));
      final response = _mockGenerate(prompt);

      _isGenerating = false;
      notifyListeners();
      return response.trim();
    } catch (e) {
      _isGenerating = false;
      _error = 'Generation failed: $e';
      notifyListeners();
      return '';
    }
  }

  /// Mock generation for testing without model
  String _mockGenerate(String prompt) {
    // Simple keyword-based mock responses for testing UI
    if (prompt.contains('Crisis') || prompt.contains('Situation:')) {
      return "I hear you, and this moment is hard. But you've proven you can get through difficult times - that strength is real and it's yours. Take one breath, then another.";
    }
    if (prompt.contains('milestone') || prompt.contains('reached Day')) {
      return "This is huge. Every single one of those days was a choice you made. You're not just surviving - you're rebuilding.";
    }
    if (prompt.contains('Reframe')) {
      return "That thought makes sense given what you're feeling. And also - you're here, fighting, which means part of you knows there's more to your story.";
    }
    if (prompt.contains('weekly') || prompt.contains('This week:')) {
      return "You faced real challenges this week and you're still here. That pattern you're seeing? Now you know - you can plan for it.";
    }
    if (prompt.contains('morning')) {
      return "Good morning. Day by day, you're proving what you're capable of. Today is another chance.";
    }
    if (prompt.contains('resisted a') || prompt.contains('craving')) {
      return "That took real strength. The craving was real, the trigger was real, and you still chose yourself.";
    }
    if (prompt.contains('Me Too')) {
      return "You're not alone in this. Not even close.";
    }
    return "You're doing the work. That matters.";
  }

  // ==================== HIGH-LEVEL API ====================

  /// Generate crisis response
  Future<String> crisisResponse({
    required String addiction,
    required int dayCount,
    required String situation,
    String? trigger,
  }) async {
    final prompt = LLMPrompts.crisis(
      addiction: addiction,
      dayCount: dayCount,
      situation: situation,
      trigger: trigger,
    );
    return _generate(prompt, maxTokens: 80);
  }

  /// Generate journey introduction
  Future<String> journeyIntro({
    required User user,
    required Journey journey,
  }) async {
    final prompt = LLMPrompts.journeyIntro(
      userAddiction: user.addictionType,
      userDay: user.dayCount,
      journey: journey,
    );
    return _generate(prompt, maxTokens: 50);
  }

  /// Generate weekly reflection
  Future<String> weeklyReflection({
    required List<CravingLog> logs,
    required User user,
  }) async {
    final prompt = LLMPrompts.weeklyReflection(
      logs: logs,
      currentDay: user.dayCount,
      addiction: user.addictionType,
    );
    return _generate(prompt, maxTokens: 100);
  }

  /// Reframe negative thought
  Future<String> reframeThought({
    required String thought,
    required int dayCount,
  }) async {
    final prompt = LLMPrompts.reframe(
      negativeThought: thought,
      dayCount: dayCount,
    );
    return _generate(prompt, maxTokens: 60);
  }

  /// Generate milestone message
  Future<String> milestoneMessage({
    required int days,
    required String addiction,
  }) async {
    final prompt = LLMPrompts.milestone(
      days: days,
      addiction: addiction,
    );
    return _generate(prompt, maxTokens: 50);
  }

  /// Generate morning greeting
  Future<String> morningGreeting({
    required User user,
    String? lastTrigger,
  }) async {
    final prompt = LLMPrompts.morningGreeting(
      dayCount: user.dayCount,
      addiction: user.addictionType,
      lastTrigger: lastTrigger,
    );
    return _generate(prompt, maxTokens: 50);
  }

  /// Acknowledge craving survived
  Future<String> cravingSurvived({
    required int intensity,
    required String trigger,
    required int dayCount,
  }) async {
    final prompt = LLMPrompts.cravingSurvived(
      intensity: intensity,
      trigger: trigger,
      dayCount: dayCount,
    );
    return _generate(prompt, maxTokens: 40);
  }

  /// Me Too response
  Future<String> meTooResponse({
    required String journeyArc,
    required int meTooCount,
  }) async {
    final prompt = LLMPrompts.meTooResponse(
      journeyArc: journeyArc,
      meTooCount: meTooCount,
    );
    return _generate(prompt, maxTokens: 30);
  }

  /// Delete downloaded model
  Future<void> deleteModel() async {
    unloadModel();
    final modelFile = await _getModelFile();
    if (await modelFile.exists()) {
      await modelFile.delete();
    }
    _modelDownloaded = false;
    notifyListeners();
  }

  @override
  void dispose() {
    unloadModel();
    super.dispose();
  }
}
