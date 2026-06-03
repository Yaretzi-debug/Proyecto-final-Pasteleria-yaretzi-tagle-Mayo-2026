import 'package:flutter/material.dart';
import '../../core/theme.dart';

class TartsButton extends StatelessWidget {
  final String title;
  final VoidCallback onPress;
  final bool isPrimary;
  final bool isDisabled;

  const TartsButton({
    super.key,
    required this.title,
    required this.onPress,
    this.isPrimary = true,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isDisabled ? null : onPress,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 32),
        decoration: BoxDecoration(
          color: isDisabled
            ? AppColors.textDisabled
            : (isPrimary ? AppColors.accentPink : AppColors.surface),
          borderRadius: BorderRadius.circular(999),
          border: !isPrimary
            ? Border.all(color: AppColors.accentPink)
            : null,
        ),
        child: Center(
          child: Text(
            title,
            style: TextStyle(
              color: isPrimary ? AppColors.textOnPink : AppColors.textPrimary,
              fontWeight: FontWeight.bold,
              fontFamily: 'Playfair Display',
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
