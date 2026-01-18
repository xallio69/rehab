import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_theme.dart';
import '../services/storage_service.dart';
import '../services/journey_service.dart';
import '../models/user.dart';
import '../main.dart';

class OnboardingScreen extends StatefulWidget {
  final StorageService storage;
  final JourneyService journeyService;
  final VoidCallback onComplete;

  const OnboardingScreen({
    super.key,
    required this.storage,
    required this.journeyService,
    required this.onComplete,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;
  String? _addictionType;
  int _dayCount = 0;

  final _addictionTypes = [
    ('Alcohol', 'alcohol'),
    ('Drugs', 'drugs'),
    ('Porn', 'porn'),
    ('Gaming', 'gaming'),
    ('Gambling', 'gambling'),
    ('Food', 'food'),
    ('Nicotine', 'nicotine'),
    ('Other', 'other'),
  ];

  final _dayOptions = [
    ('Just starting (Day 0)', 0),
    ('A few days', 3),
    ('About a week', 7),
    ('A few weeks', 21),
    ('A month+', 30),
    ('Months', 90),
  ];

  void _finish() async {
    if (_addictionType == null) return;

    final user = User(
      id: const Uuid().v4(),
      addictionType: _addictionType!,
      startDate: DateTime.now().subtract(Duration(days: _dayCount)),
      currentStreak: _dayCount,
      longestStreak: _dayCount,
    );

    await widget.storage.saveUser(user);

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MainScreen(
            storage: widget.storage,
            journeyService: widget.journeyService,
          ),
        ),
      );
    }
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),

              // Logo / Title
              Text(
                'Recovery Mirror',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                "You're not alone.",
                style: Theme.of(context).textTheme.bodyMedium,
              ),

              const SizedBox(height: 48),

              // Step content
              if (_step == 0) ...[
                Text(
                  'What are you working on?',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: _addictionTypes.map((type) => _OptionChip(
                    label: type.$1,
                    selected: _addictionType == type.$2,
                    onTap: () => setState(() => _addictionType = type.$2),
                  )).toList(),
                ),
              ] else ...[
                Text(
                  'How long have you been fighting?',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 24),
                ...(_dayOptions.map((opt) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _OptionButton(
                    label: opt.$1,
                    selected: _dayCount == opt.$2,
                    onTap: () => setState(() => _dayCount = opt.$2),
                  ),
                ))),
              ],

              const Spacer(),

              // Continue button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_step == 0 && _addictionType != null) {
                      setState(() => _step = 1);
                    } else if (_step == 1) {
                      _finish();
                    }
                  },
                  child: Text(_step == 0 ? 'Continue' : 'Start My Journey'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: (MediaQuery.of(context).size.width - 60) / 2,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryAccent : AppTheme.cardBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? AppTheme.background : AppTheme.textPrimary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _OptionButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primaryAccent : AppTheme.cardBackground,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppTheme.background : AppTheme.textPrimary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
