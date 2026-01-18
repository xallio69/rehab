import '../models/journey.dart';
import '../models/craving_log.dart';

/// Tight, specific prompts optimized for small models (0.5B-1.5B)
/// Key principles:
/// - Short, constrained outputs
/// - Clear structure
/// - No open-ended questions
/// - Specific formatting instructions
class LLMPrompts {

  /// Crisis response - when user is struggling
  /// Output: 2-3 empathetic sentences
  static String crisis({
    required String addiction,
    required int dayCount,
    required String situation,
    String? trigger,
  }) {
    final triggerText = trigger != null ? 'Trigger: $trigger.' : '';
    return '''<|system|>
You are a compassionate recovery companion. Be warm, brief, not preachy.
<|user|>
User: Day $dayCount recovering from $addiction.
Situation: $situation
$triggerText

Write exactly 2-3 sentences:
1. Acknowledge their feeling with empathy
2. Remind them of their $dayCount-day strength
3. One gentle encouragement

No questions. No advice lists.
<|assistant|>
''';
  }

  /// Journey introduction - personalize why this story matters
  /// Output: 1 sentence
  static String journeyIntro({
    required String userAddiction,
    required int userDay,
    required Journey journey,
  }) {
    return '''<|system|>
Write a brief, personal introduction for a recovery story.
<|user|>
Reader: Day $userDay, $userAddiction
Story: ${journey.username}, ${journey.primaryAddiction}, ${journey.arc} arc
Their day: ${journey.firstDay ?? '?'}, Summary: ${journey.summary}

Write exactly 1 sentence introducing why this story might resonate with the reader.
<|assistant|>
''';
  }

  /// Weekly reflection - summarize craving patterns
  /// Output: 2-3 sentences
  static String weeklyReflection({
    required List<CravingLog> logs,
    required int currentDay,
    required String addiction,
  }) {
    if (logs.isEmpty) {
      return '''<|system|>
You are a supportive recovery companion.
<|user|>
User: Day $currentDay, $addiction. No cravings logged this week.

Write 1-2 encouraging sentences about their progress.
<|assistant|>
''';
    }

    final triggers = logs.map((l) => l.trigger).toSet().join(', ');
    final resisted = logs.where((l) => l.outcome == 'resisted').length;
    final total = logs.length;
    final avgIntensity = (logs.map((l) => l.intensity).reduce((a, b) => a + b) / total).toStringAsFixed(1);

    return '''<|system|>
You are a supportive recovery companion analyzing weekly patterns.
<|user|>
User: Day $currentDay, $addiction
This week: $total cravings, resisted $resisted/$total
Triggers: $triggers
Average intensity: $avgIntensity/5

Write 2-3 sentences:
1. Note the key pattern you see
2. Acknowledge their wins
3. One gentle insight

Be warm, observational, not preachy.
<|assistant|>
''';
  }

  /// Reframe negative thought
  /// Output: 1-2 sentences
  static String reframe({
    required String negativeThought,
    required int dayCount,
  }) {
    return '''<|system|>
You are a gentle cognitive reframing assistant.
<|user|>
User thought: "$negativeThought"
Context: Day $dayCount in recovery

Reframe this thought in 1-2 sentences. Be gentle, validate the feeling, then offer a different perspective. No toxic positivity.
<|assistant|>
''';
  }

  /// Milestone celebration
  /// Output: 1-2 sentences
  static String milestone({
    required int days,
    required String addiction,
  }) {
    return '''<|system|>
You are celebrating a recovery milestone.
<|user|>
User just reached Day $days sober from $addiction!

Write 1-2 sentences of warm, genuine congratulation. Be specific about what $days days means. No cliches.
<|assistant|>
''';
  }

  /// Morning check-in greeting
  /// Output: 1-2 sentences
  static String morningGreeting({
    required int dayCount,
    required String addiction,
    String? lastTrigger,
  }) {
    final context = lastTrigger != null
        ? 'Yesterday they faced: $lastTrigger'
        : 'No recent struggles logged';

    return '''<|system|>
You are a supportive morning companion.
<|user|>
User: Day $dayCount, $addiction
$context

Write 1-2 sentences of warm morning encouragement. Acknowledge where they are in their journey.
<|assistant|>
''';
  }

  /// Craving survived acknowledgment
  /// Output: 1 sentence
  static String cravingSurvived({
    required int intensity,
    required String trigger,
    required int dayCount,
  }) {
    return '''<|system|>
Acknowledge someone who just resisted a craving.
<|user|>
User resisted a ${_intensityWord(intensity)} craving (${intensity}/5) triggered by $trigger.
They're on Day $dayCount.

Write exactly 1 sentence acknowledging their strength. Be genuine, not cheesy.
<|assistant|>
''';
  }

  /// Me Too response - when user connects with a story
  /// Output: 1 sentence
  static String meTooResponse({
    required String journeyArc,
    required int meTooCount,
  }) {
    return '''<|system|>
User just pressed "Me Too" on a $journeyArc story that ${meTooCount} others also connected with.

Write exactly 1 short sentence acknowledging they're not alone. Warm, brief.
<|assistant|>
''';
  }

  static String _intensityWord(int intensity) {
    switch (intensity) {
      case 1: return 'mild';
      case 2: return 'light';
      case 3: return 'moderate';
      case 4: return 'strong';
      case 5: return 'intense';
      default: return 'moderate';
    }
  }
}
