import 'package:flutter/material.dart';

class StatusIndicator extends StatelessWidget {
  final String status;
  final Color? color;
  final IconData? icon;
  final double size;
  
  const StatusIndicator({
    super.key,
    required this.status,
    this.color,
    this.icon,
    this.size = 12.0,
  });

  @override
  Widget build(BuildContext context) {
    Color indicatorColor;
    IconData indicatorIcon;
    
    switch (status.toLowerCase()) {
      case 'active':
      case 'online':
      case 'connected':
        indicatorColor = Colors.green;
        indicatorIcon = Icons.circle;
        break;
      case 'inactive':
      case 'offline':
      case 'disconnected':
        indicatorColor = Colors.red;
        indicatorIcon = Icons.circle;
        break;
      case 'pending':
      case 'waiting':
        indicatorColor = Colors.orange;
        indicatorIcon = Icons.circle;
        break;
      case 'warning':
        indicatorColor = Colors.amber;
        indicatorIcon = Icons.warning;
        break;
      case 'error':
        indicatorColor = Colors.red;
        indicatorIcon = Icons.error;
        break;
      default:
        indicatorColor = Colors.grey;
        indicatorIcon = Icons.circle;
    }
    
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color ?? indicatorColor,
        shape: BoxShape.circle,
      ),
      child: icon != null
          ? Icon(
              icon,
              size: size * 0.6,
              color: Colors.white,
            )
          : Icon(
              indicatorIcon,
              size: size * 0.6,
              color: Colors.white,
            ),
    );
  }
}