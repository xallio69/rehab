import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Displays AI-generated response with typing animation
class AIResponseCard extends StatefulWidget {
  final String? response;
  final bool isLoading;
  final String? error;

  const AIResponseCard({
    super.key,
    this.response,
    this.isLoading = false,
    this.error,
  });

  @override
  State<AIResponseCard> createState() => _AIResponseCardState();
}

class _AIResponseCardState extends State<AIResponseCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
  }

  @override
  void didUpdateWidget(AIResponseCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.response != null && oldWidget.response != widget.response) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Don't show if no content
    if (!widget.isLoading && widget.response == null && widget.error == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryAccent.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.primaryAccent.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.psychology,
                  color: AppTheme.primaryAccent,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'AI Companion',
                style: TextStyle(
                  color: AppTheme.primaryAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (widget.isLoading)
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(AppTheme.primaryAccent),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // Content
          if (widget.isLoading)
            _buildLoadingState()
          else if (widget.error != null)
            _buildErrorState()
          else if (widget.response != null)
            FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                widget.response!,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 15,
                  height: 1.5,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Row(
      children: [
        _buildTypingDot(0),
        const SizedBox(width: 4),
        _buildTypingDot(1),
        const SizedBox(width: 4),
        _buildTypingDot(2),
      ],
    );
  }

  Widget _buildTypingDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 600 + (index * 200)),
      builder: (context, value, child) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: AppTheme.textSecondary.withOpacity(0.3 + (value * 0.4)),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  Widget _buildErrorState() {
    return Row(
      children: [
        const Icon(
          Icons.error_outline,
          color: AppTheme.relapseRed,
          size: 16,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            widget.error ?? 'Something went wrong',
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}

/// Simple inline AI response (for smaller contexts)
class AIResponseInline extends StatelessWidget {
  final String response;

  const AIResponseInline({super.key, required this.response});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.psychology,
          color: AppTheme.primaryAccent,
          size: 16,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            response,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }
}
