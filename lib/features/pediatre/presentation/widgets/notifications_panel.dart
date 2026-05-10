import 'package:flutter/material.dart';

class NotificationsPanel extends StatelessWidget {
  final VoidCallback onClose;
  final bool isArabic;

  const NotificationsPanel({
    super.key,
    required this.onClose,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 400,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF42A5F5), Color(0xFF66BB6A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.notifications,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Text(
                  isArabic ? 'الإشعارات' : 'Notifications',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: onClose,
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
          ),
          
          // Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              border: Border(
                bottom: BorderSide(color: Colors.grey[200]!),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // TODO: Marquer tout comme lu
                    },
                    icon: const Icon(Icons.done_all, size: 16),
                    label: Text(isArabic ? 'تحديد الكل كمقروء' : 'Tout marquer comme lu'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF42A5F5),
                      side: const BorderSide(color: Color(0xFF42A5F5)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // TODO: Supprimer tout
                    },
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: Text(isArabic ? 'حذف الكل' : 'Supprimer tout'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFEF4444),
                      side: const BorderSide(color: Color(0xFFEF4444)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Liste des notifications
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _getNotifications().length,
              itemBuilder: (context, index) {
                final notification = _getNotifications()[index];
                return _buildNotificationItem(notification);
              },
            ),
          ),
        ],
      ),
    );
  }

  List<NotificationItem> _getNotifications() {
    return [
      NotificationItem(
        type: NotificationType.appointment,
        title: isArabic ? 'موعد جديد مطلوب' : 'Nouveau RDV demandé',
        message: isArabic 
          ? 'طلب من السيدة فاطمة موعد لابنها أحمد'
          : 'Mme. Fatima demande un RDV pour son fils Ahmed',
        time: 'Il y a 2 heures',
        isUnread: true,
        icon: Icons.calendar_today,
        color: const Color(0xFF3B82F6),
      ),
      NotificationItem(
        type: NotificationType.message,
        title: isArabic ? 'رسالة جديدة' : 'Nouveau message',
        message: isArabic 
          ? 'رسالة من السيد حسن حول ابنته زينب'
          : 'Message de M. Hassan concernant sa fille Zainab',
        time: 'Il y a 4 heures',
        isUnread: true,
        icon: Icons.message,
        color: const Color(0xFF8B5CF6),
      ),
      NotificationItem(
        type: NotificationType.payment,
        title: isArabic ? 'دفعة جديدة' : 'Nouveau paiement',
        message: isArabic 
          ? 'تم استلام دفعة بقيمة 150 دينار'
          : 'Paiement reçu de 150 TND',
        time: 'Il y a 6 heures',
        isUnread: false,
        icon: Icons.payment,
        color: const Color(0xFF10B981),
      ),
      NotificationItem(
        type: NotificationType.cancellation,
        title: isArabic ? 'إلغاء موعد' : 'RDV annulé',
        message: isArabic 
          ? 'ألغت السيدة عائشة موعدها لابنها عمر'
          : 'Mme. Aicha a annulé le RDV de son fils Omar',
        time: 'Il y a 1 jour',
        isUnread: false,
        icon: Icons.cancel,
        color: const Color(0xFFEF4444),
      ),
      NotificationItem(
        type: NotificationType.reminder,
        title: isArabic ? 'تذكير بالموعد' : 'Rappel de RDV',
        message: isArabic 
          ? 'موعد مع أحمد محمد خلال ساعة'
          : 'RDV avec Ahmed Mohamed dans 1 heure',
        time: 'Il y a 2 jours',
        isUnread: false,
        icon: Icons.schedule,
        color: const Color(0xFFF59E0B),
      ),
      NotificationItem(
        type: NotificationType.system,
        title: isArabic ? 'تحديث النظام' : 'Mise à jour système',
        message: isArabic 
          ? 'تم تحديث النظام بنجاح'
          : 'Mise à jour système réussie',
        time: 'Il y a 3 jours',
        isUnread: false,
        icon: Icons.system_update,
        color: const Color(0xFF64748B),
      ),
    ];
  }

  Widget _buildNotificationItem(NotificationItem notification) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: notification.isUnread 
          ? notification.color.withOpacity(0.05)
          : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: notification.isUnread 
            ? notification.color.withOpacity(0.2)
            : const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: notification.isUnread ? [
          BoxShadow(
            color: notification.color.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ] : null,
      ),
      child: Row(
        children: [
          // Icône
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: notification.color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              notification.icon,
              color: notification.color,
              size: 20,
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Contenu
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: notification.isUnread ? FontWeight.w700 : FontWeight.w600,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ),
                    if (notification.isUnread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: notification.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  notification.message,
                  style: TextStyle(
                    fontSize: 12,
                    color: notification.isUnread ? const Color(0xFF1E293B) : Colors.grey[600],
                    fontWeight: notification.isUnread ? FontWeight.w500 : FontWeight.w400,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      notification.time,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[500],
                      ),
                    ),
                    const Spacer(),
                    if (notification.isUnread)
                      TextButton(
                        onPressed: () {
                          // TODO: Marquer comme lu
                        },
                        child: Text(
                          isArabic ? 'مقروء' : 'Marquer lu',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF42A5F5),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationItem {
  final NotificationType type;
  final String title;
  final String message;
  final String time;
  final bool isUnread;
  final IconData icon;
  final Color color;

  NotificationItem({
    required this.type,
    required this.title,
    required this.message,
    required this.time,
    required this.isUnread,
    required this.icon,
    required this.color,
  });
}

enum NotificationType {
  appointment,
  message,
  payment,
  cancellation,
  reminder,
  system,
}
