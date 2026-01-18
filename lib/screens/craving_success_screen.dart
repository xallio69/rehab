import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/storage_service.dart';
import '../services/llm_service.dart';
import '../widgets/ai_response_card.dart';

/// Screen shown when user successfully resists a craving
class CravingSuccessScreen extends StatefulWidget {
  final StorageService storage;
  final String trigger;
  final int intensity;

  const CravingSuccessScreen({
    super.key,
    required this.storage,
    required this.trigger,
    required this.intensity,
  });

  @override
  State<CravingSuccessScreen> createState() => _CravingSuccessScreenState();
}

class _CravingSuccessScreenState extends State<CravingSuccessScreen>
    with SingleTickerProviderStateMixin {
  final _llm = LLMService();

  String? _aiResponse;
  bool _aiLoading = false;
  late AnimationController _celebrationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _celebrationController, curve: Curves.elasticOut),
    );
    _celebrationController.forward();
    _loadAIResponse();
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    super.dispose();
  }

  Future<void> _loadAIResponse() async {
    if (!_llm.isAvailable) return;

    final user = widget.storage.getUser();
    if (user == null) return;

    setState(() => _aiLoading = true);

    try {
      final response = await _llm.cravingSurvived(
        dayCount: user.dayCount,
        trigger: widget.trigger,
        intensity: widget.intensity,
      );
      if (mounted) {
        setState(() {
          _aiResponse = response;
          _aiLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _aiLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.storage.getUser();
    final dayCount = user?.dayCount ?? 0;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.recoveryGreen.withOpacity(0.1),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 24),

            // Celebration icon
            ScaleTransition(
              scale: _scaleAnimation,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.recoveryGreen.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  size: 60,
                  color: AppTheme.recoveryGreen,
                ),
              ),
            ),
            const SizedBox(height: 24),

            const Text(
              'YOU DID IT',
              style: TextStyle(
                color: AppTheme.recoveryGreen,
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Day $dayCount keeps going',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 32),

            // Stats card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.cardBackground,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStat(
                        icon: Icons.local_fire_department,
                        value: '${widget.intensity}/5',
                        label: 'Intensity',
                        color: _getIntensityColor(widget.intensity),
                      ),
                      _buildStat(
                        icon: Icons.psychology,
                        value: widget.trigger,
                        label: 'Trigger',
                        color: AppTheme.primaryAccent,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppTheme.textSecondary),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.star,
                        color: AppTheme.milestoneGold,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Craving resisted +1',
                        style: TextStyle(
                          color: AppTheme.milestoneGold.withOpacity(0.9),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // AI Response
            if (_aiResponse != null || _aiLoading)
              AIResponseCard(
                response: _aiResponse,
                isLoading: _aiLoading,
              ),

            // Fallback message if no AI
            if (!_llm.isAvailable) _buildFallbackMessage(),

            const SizedBox(height: 32),

            // Continue button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.recoveryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Continue My Day'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Color _getIntensityColor(int intensity) {
    if (intensity <= 2) return AppTheme.recoveryGreen;
    if (intensity <= 3) return AppTheme.milestoneGold;
    return AppTheme.relapseRed;
  }

  Widget _buildFallbackMessage() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Column(
        children: [
          Text(
            'Every craving you resist makes you stronger.',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 16,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'You just proved you can do this.',
            style: TextStyle(
              color: AppTheme.recoveryGreen,
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
