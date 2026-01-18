import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class IntensityPicker extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const IntensityPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(5, (index) {
        final level = index + 1;
        final selected = level == value;

        return GestureDetector(
          onTap: () => onChanged(level),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: selected
                  ? _getColorForLevel(level)
                  : AppTheme.cardBackground,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected
                    ? _getColorForLevel(level)
                    : AppTheme.textSecondary.withOpacity(0.3),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                '$level',
                style: TextStyle(
                  color: selected ? Colors.white : AppTheme.textSecondary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Color _getColorForLevel(int level) {
    switch (level) {
      case 1:
        return AppTheme.recoveryGreen;
      case 2:
        return Colors.lightGreen;
      case 3:
        return AppTheme.strugglingAmber;
      case 4:
        return Colors.orange;
      case 5:
        return AppTheme.relapseRed;
      default:
        return AppTheme.primaryAccent;
    }
  }
}
