import 'package:intl/intl.dart';

class DateFormatter {
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _monthYearFormat = DateFormat('MM/yyyy');
  static final DateFormat _yearFormat = DateFormat('yyyy');
  
  // Formater une date
  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }
  
  // Formater une heure
  static String formatTime(DateTime time) {
    return _timeFormat.format(time);
  }
  
  // Formater une date et heure
  static String formatDateTime(DateTime dateTime) {
    return _dateTimeFormat.format(dateTime);
  }
  
  // Formater un mois et année
  static String formatMonthYear(DateTime date) {
    return _monthYearFormat.format(date);
  }
  
  // Formater une année
  static String formatYear(DateTime date) {
    return _yearFormat.format(date);
  }
  
  // Formater une date relative (il y a X temps)
  static String formatRelativeDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 365) {
      final years = (difference.inDays / 365).floor().toInt();
      return 'Il y a $years an${years > 1 ? 's' : ''}';
    } else if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor().toInt();
      return 'Il y a $months mois';
    } else if (difference.inDays > 0) {
      return 'Il y a ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return 'Il y a ${difference.inHours} heure${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      return 'Il y a ${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
    } else {
      return 'Maintenant';
    }
  }
  
  // Formater une date pour l'affichage dans l'interface
  static String formatDisplayDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);
    
    if (dateOnly == today) {
      return 'Aujourd\'hui';
    } else if (dateOnly == yesterday) {
      return 'Hier';
    } else {
      return formatDate(date);
    }
  }
  
  // Formater une date pour l'affichage dans les messages
  static String formatMessageDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 7) {
      return formatDate(date);
    } else if (difference.inDays > 0) {
      return 'Il y a ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return 'Il y a ${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return 'Il y a ${difference.inMinutes}m';
    } else {
      return 'Maintenant';
    }
  }
  
  // Formater une date pour l'affichage dans les menus
  static String formatMenuDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);
    
    if (dateOnly == today) {
      return 'Aujourd\'hui';
    } else if (dateOnly == tomorrow) {
      return 'Demain';
    } else if (dateOnly == yesterday) {
      return 'Hier';
    } else {
      return formatDate(date);
    }
  }
  
  // Formater une date pour l'affichage dans l'historique
  static String formatHistoryDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 30) {
      return formatMonthYear(date);
    } else if (difference.inDays > 0) {
      return 'Il y a ${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    } else {
      return 'Aujourd\'hui';
    }
  }
  
  // Formater une date pour l'affichage dans les notifications
  static String formatNotificationDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return formatDate(date);
    } else if (difference.inHours > 0) {
      return 'Il y a ${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return 'Il y a ${difference.inMinutes}m';
    } else {
      return 'Maintenant';
    }
  }
  
  // Formater une date pour l'affichage dans les statistiques
  static String formatStatsDate(DateTime date) {
    return formatMonthYear(date);
  }
  
  // Formater une date pour l'affichage dans les rapports
  static String formatReportDate(DateTime date) {
    return formatDate(date);
  }
  
  // Formater une date pour l'affichage dans les exports
  static String formatExportDate(DateTime date) {
    return formatDateTime(date);
  }
  
  // Formater une date pour l'affichage dans les logs
  static String formatLogDate(DateTime date) {
    return formatDateTime(date);
  }
  
  // Formater une date pour l'affichage dans les erreurs
  static String formatErrorDate(DateTime date) {
    return formatDateTime(date);
  }
  
  // Formater une date pour l'affichage dans les débogages
  static String formatDebugDate(DateTime date) {
    return formatDateTime(date);
  }
  
  // Formater une date pour l'affichage dans les tests
  static String formatTestDate(DateTime date) {
    return formatDateTime(date);
  }
  
  // Formater une date pour l'affichage dans les performances
  static String formatPerformanceDate(DateTime date) {
    return formatDateTime(date);
  }
  
  // Formater une date pour l'affichage dans les métriques
  static String formatMetricsDate(DateTime date) {
    return formatDateTime(date);
  }
  
  // Formater une date pour l'affichage dans les analyses
  static String formatAnalysisDate(DateTime date) {
    return formatDateTime(date);
  }
  
  // Formater une date pour l'affichage dans les rapports de performance
  static String formatPerformanceReportDate(DateTime date) {
    return formatDateTime(date);
  }
  
  // Formater une date pour l'affichage dans les rapports de métriques
  static String formatMetricsReportDate(DateTime date) {
    return formatDateTime(date);
  }
  
  // Formater une date pour l'affichage dans les rapports d'analyse
  static String formatAnalysisReportDate(DateTime date) {
    return formatDateTime(date);
  }
}