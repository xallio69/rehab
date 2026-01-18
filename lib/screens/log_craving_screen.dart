import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_theme.dart';
import '../widgets/intensity_picker.dart';
import '../widgets/trigger_chips.dart';
import '../services/storage_service.dart';
import '../services/journey_service.dart';
import '../models/craving_log.dart';
import 'sos_screen.dart';

class LogCravingScreen extends StatefulWidget {
  final StorageService storage;
  final JourneyService journeyService;

  const LogCravingScreen({
    super.key,
    required this.storage,
    required this.journeyService,
  });

  @override
  State<LogCravingScreen> createState() => _LogCravingScreenState();
}

class _LogCravingScreenState extends State<LogCravingScreen> {
  int _intensity = 3;
  String? _trigger;
  String? _location;

  final _triggers = ['Stress', 'Lonely', 'Bored', 'Saw it', 'Social', 'Tired'];
  final _locations = ['Home', 'Work', 'Out'];

  void _save() async {
    if (_trigger == null || _location == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select trigger and location')),
      );
      return;
    }

    final log = CravingLog(
      id: const Uuid().v4(),
      timestamp: DateTime.now(),
      intensity: _intensity,
      trigger: _trigger!,
      location: _location!,
      outcome: 'resisted', // Will be updated if they relapse
    );

    await widget.storage.addCravingLog(log);

    if (mounted) {
      // Navigate to SOS screen with matching content
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SOSScreen(
            storage: widget.storage,
            journeyService: widget.journeyService,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log Craving'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Intensity
            Text(
              'How intense is it?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            IntensityPicker(
              value: _intensity,
              onChanged: (v) => setState(() => _intensity = v),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('mild', style: Theme.of(context).textTheme.bodyMedium),
                Text('moderate', style: Theme.of(context).textTheme.bodyMedium),
                Text('severe', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),

            const SizedBox(height: 32),
            const Divider(color: AppTheme.textSecondary),
            const SizedBox(height: 16),

            // Trigger
            Text(
              'What triggered it?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TriggerChips(
              options: _triggers,
              selected: _trigger,
              onSelected: (v) => setState(() => _trigger = v),
            ),

            const SizedBox(height: 32),
            const Divider(color: AppTheme.textSecondary),
            const SizedBox(height: 16),

            // Location
            Text(
              'Where are you?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TriggerChips(
              options: _locations,
              selected: _location,
              onSelected: (v) => setState(() => _location = v),
            ),

            const SizedBox(height: 48),

            // Save button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Save & Show Me Strength'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
