import 'package:flutter/material.dart';

class MealIcon extends StatelessWidget {
  final String mealType;
  final double size;
  final Color? color;
  
  const MealIcon({
    super.key,
    required this.mealType,
    this.size = 24.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    IconData iconData;
    Color iconColor = color ?? theme.colorScheme.primary;
    
    switch (mealType.toLowerCase()) {
      case 'petit-déjeuner':
      case 'petit_dejeuner':
      case 'breakfast':
        iconData = Icons.wb_sunny;
        iconColor = Colors.orange;
        break;
      case 'déjeuner':
      case 'dejeuner':
      case 'lunch':
        iconData = Icons.wb_sunny_outlined;
        iconColor = Colors.blue;
        break;
      case 'goûter':
      case 'gouter':
      case 'snack':
        iconData = Icons.cookie;
        iconColor = Colors.purple;
        break;
      case 'dîner':
      case 'diner':
      case 'dinner':
        iconData = Icons.nightlight_round;
        iconColor = Colors.indigo;
        break;
      default:
        iconData = Icons.restaurant;
        iconColor = theme.colorScheme.primary;
    }
    
    return Icon(
      iconData,
      size: size,
      color: iconColor,
    );
  }
}