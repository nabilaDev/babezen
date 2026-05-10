import 'package:flutter/material.dart';

class DisclaimerWidget extends StatelessWidget {
  final String title;
  final String message;
  final IconData? icon;
  final Color? color;
  final bool isWarning;
  
  const DisclaimerWidget({
    super.key,
    required this.title,
    required this.message,
    this.icon,
    this.color,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isWarning 
            ? Colors.orange.withOpacity(0.1)
            : theme.colorScheme.secondary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isWarning 
              ? Colors.orange.withOpacity(0.3)
              : theme.colorScheme.secondary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon ?? (isWarning ? Icons.warning : Icons.info),
            color: isWarning ? Colors.orange : theme.colorScheme.secondary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isWarning ? Colors.orange : theme.colorScheme.secondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}