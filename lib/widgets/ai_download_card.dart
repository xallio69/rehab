import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/llm_service.dart';

/// Card prompting user to download AI companion
class AIDownloadCard extends StatefulWidget {
  final VoidCallback? onDownloadComplete;

  const AIDownloadCard({super.key, this.onDownloadComplete});

  @override
  State<AIDownloadCard> createState() => _AIDownloadCardState();
}

class _AIDownloadCardState extends State<AIDownloadCard> {
  final _llm = LLMService();
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _llm,
      builder: (context, _) {
        // Don't show if already downloaded
        if (_llm.isAvailable) return const SizedBox.shrink();

        // Downloading state
        if (_llm.isDownloading) {
          return _buildDownloadingCard();
        }

        // Prompt to download
        return _buildPromptCard();
      },
    );
  }

  Widget _buildPromptCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryAccent.withOpacity(0.15),
            AppTheme.meToo.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryAccent.withOpacity(0.3),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryAccent.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.psychology,
                        color: AppTheme.primaryAccent,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Companion',
                            style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Personalized support during tough moments',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      color: AppTheme.textSecondary,
                    ),
                  ],
                ),
                if (_expanded) ...[
                  const SizedBox(height: 16),
                  const Divider(color: AppTheme.textSecondary, height: 1),
                  const SizedBox(height: 16),
                  _buildFeatureRow(Icons.wifi_off, '100% offline - no internet needed'),
                  _buildFeatureRow(Icons.lock, 'Private - never leaves your device'),
                  _buildFeatureRow(Icons.favorite, 'Empathetic responses in crisis moments'),
                  _buildFeatureRow(Icons.insights, 'Personalized weekly reflections'),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.download,
                        color: AppTheme.textSecondary,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'One-time download: ${_llm.modelSizeFormatted}',
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _startDownload,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryAccent,
                      ),
                      child: const Text('Download AI Companion'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      'App works fully without this',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDownloadingCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(AppTheme.primaryAccent),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Downloading AI Companion...',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      _llm.downloadStatus,
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: _llm.downloadProgress,
              backgroundColor: AppTheme.textSecondary.withOpacity(0.2),
              valueColor: const AlwaysStoppedAnimation(AppTheme.primaryAccent),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(_llm.downloadProgress * 100).toStringAsFixed(0)}%',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.recoveryGreen, size: 18),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _startDownload() async {
    final success = await _llm.downloadModel();
    if (success && mounted) {
      widget.onDownloadComplete?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('AI Companion ready!'),
          backgroundColor: AppTheme.recoveryGreen,
        ),
      );
    }
  }
}
