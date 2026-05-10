import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationHelper {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  
  static bool _initialized = false;
  
  // Initialiser les notifications
  static Future<void> initialize() async {
    if (_initialized) return;
    
    // Demander les permissions
    await _requestPermissions();
    
    // Configuration Android
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // Configuration iOS
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    // Configuration d'initialisation
    const InitializationSettings initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    
    // Initialiser le plugin
    await _notificationsPlugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
    
    _initialized = true;
  }
  
  // Demander les permissions
  static Future<void> _requestPermissions() async {
    await Permission.notification.request();
  }
  
  // Gérer le tap sur une notification
  static void _onNotificationTapped(NotificationResponse response) {
    // TODO: Implémenter la navigation selon le type de notification
    print('Notification tapped: ${response.payload}');
  }
  
  // Programmer une notification
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    if (!_initialized) await initialize();
    
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'baby_nutrition',
      'Baby Nutrition',
      channelDescription: 'Notifications pour Baby Nutrition',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );
    
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _notificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      details,
      payload: payload,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
  
  // Envoyer une notification immédiate
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!_initialized) await initialize();
    
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'baby_nutrition',
      'Baby Nutrition',
      channelDescription: 'Notifications pour Baby Nutrition',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );
    
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    await _notificationsPlugin.show(id, title, body, details, payload: payload);
  }
  
  // Programmer une notification de repas
  static Future<void> scheduleMealNotification({
    required String mealName,
    required DateTime scheduledTime,
    required String babyName,
  }) async {
    await scheduleNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: '🍽️ $mealName',
      body: 'Il est temps de nourrir $babyName !',
      scheduledDate: scheduledTime,
      payload: 'meal_reminder',
    );
  }
  
  // Programmer une notification de menu
  static Future<void> scheduleMenuNotification({
    required String babyName,
    required DateTime scheduledTime,
  }) async {
    await scheduleNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: '📋 Menu du jour',
      body: 'Votre menu personnalisé pour $babyName est prêt !',
      scheduledDate: scheduledTime,
      payload: 'menu_ready',
    );
  }
  
  // Programmer une notification de rappel
  static Future<void> scheduleReminderNotification({
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    await scheduleNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      scheduledDate: scheduledTime,
      payload: 'reminder',
    );
  }
  
  // Programmer une notification de pédiatre
  static Future<void> schedulePediatreNotification({
    required String pediatreName,
    required String message,
    required DateTime scheduledTime,
  }) async {
    await scheduleNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: '👨‍⚕️ Message de $pediatreName',
      body: message,
      scheduledDate: scheduledTime,
      payload: 'pediatre_message',
    );
  }
  
  // Programmer une notification d'abonnement
  static Future<void> scheduleSubscriptionNotification({
    required String title,
    required String body,
    required DateTime scheduledTime,
  }) async {
    await scheduleNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: body,
      scheduledDate: scheduledTime,
      payload: 'subscription',
    );
  }
  
  // Annuler une notification
  static Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }
  
  // Annuler toutes les notifications
  static Future<void> cancelAllNotifications() async {
    await _notificationsPlugin.cancelAll();
  }
  
  // Obtenir les notifications en attente
  static Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _notificationsPlugin.pendingNotificationRequests();
  }
  
  // Vérifier si les notifications sont activées
  static Future<bool> areNotificationsEnabled() async {
    return await Permission.notification.isGranted;
  }
  
  // Ouvrir les paramètres de notification
  static Future<void> openNotificationSettings() async {
    await openAppSettings();
  }
  
  // Programmer des notifications récurrentes
  static Future<void> scheduleRecurringNotification({
    required int id,
    required String title,
    required String body,
    required TimeOfDay time,
    required List<int> days, // 1 = lundi, 7 = dimanche
    String? payload,
  }) async {
    if (!_initialized) await initialize();
    
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'baby_nutrition_recurring',
      'Baby Nutrition - Récurrent',
      channelDescription: 'Notifications récurrentes pour Baby Nutrition',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
    );
    
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    
    const NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    
    // Programmer pour chaque jour spécifié
    for (final day in days) {
      final now = DateTime.now();
      final targetDate = DateTime(now.year, now.month, now.day, time.hour, time.minute);
      
      // Calculer le prochain jour de la semaine
      final daysUntilTarget = (day - targetDate.weekday) % 7;
      final scheduledDate = targetDate.add(Duration(days: daysUntilTarget));
      
      await _notificationsPlugin.zonedSchedule(
        id + day,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        details,
        payload: payload,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }
}