import 'package:flutter/material.dart';

class AgeBadge extends StatelessWidget {
  final int ageInMonths;
  final Color? backgroundColor;
  final Color? textColor;
  final double? fontSize;
  
  const AgeBadge({
    super.key,
    required this.ageInMonths,
    this.backgroundColor,
    this.textColor,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: backgroundColor ?? theme.colorScheme.primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Text(
        _formatAge(ageInMonths),
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: fontSize ?? 12,
          fontWeight: FontWeight.w600,
          color: textColor ?? theme.colorScheme.primary,
        ),
      ),
    );
  }

  String _formatAge(int ageInMonths) {
    if (ageInMonths < 12) {
      return '$ageInMonths mois';
    } else {
      final years = ageInMonths ~/ 12;
      final months = ageInMonths % 12;
      if (months == 0) {
        return '$years an${years > 1 ? 's' : ''}';
      } else {
        return '$years an${years > 1 ? 's' : ''} $months mois';
      }
    }
  }
}