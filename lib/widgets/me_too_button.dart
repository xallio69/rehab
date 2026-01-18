import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MeTooButton extends StatefulWidget {
  final VoidCallback onTap;

  const MeTooButton({super.key, required this.onTap});

  @override
  State<MeTooButton> createState() => _MeTooButtonState();
}

class _MeTooButtonState extends State<MeTooButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _tapped = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!_tapped) {
      setState(() => _tapped = true);
      _controller.forward().then((_) => _controller.reverse());
      widget.onTap();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              decoration: BoxDecoration(
                color: _tapped ? AppTheme.meToo : AppTheme.cardBackground,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: AppTheme.meToo,
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _tapped ? Icons.favorite : Icons.favorite_border,
                    color: _tapped ? Colors.white : AppTheme.meToo,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _tapped ? 'Me Too ♡' : 'Me Too',
                    style: TextStyle(
                      color: _tapped ? Colors.white : AppTheme.meToo,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
