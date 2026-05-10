import 'package:flutter/material.dart';

import '../../../auth/domain/models/user_model.dart';

class NotificationsPanelMaman extends StatelessWidget {
  final UserModel currentUser;
  final bool isArabic;

  const NotificationsPanelMaman({
    super.key,
    required this.currentUser,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.notifications,
                  color: Colors.white,
                  size: 28,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isArabic ? 'الإشعارات' : 'Notifications',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        isArabic ? '3 إشعارات جديدة' : '3 nouvelles notifications',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          
          // Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () {
                      // TODO: Implémenter "Marquer tout comme lu"
                    },
                    icon: const Icon(Icons.done_all, size: 16),
                    label: Text(
                      isArabic ? 'تحديد الكل كمقروء' : 'Marquer tout comme lu',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () {
                      // TODO: Implémenter "Supprimer tout"
                    },
                    icon: const Icon(Icons.delete_sweep, size: 16),
                    label: Text(
                      isArabic ? 'حذف الكل' : 'Supprimer tout',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Liste des notifications
          Expanded(
            child: ListView.builder(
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
        title: isArabic ? 'رسالة جديدة من الطبيب' : 'Nouveau message du pédiatre',
        subtitle: isArabic ? 'د. مارتن أرسل رسالة جديدة' : 'Dr. Martin a envoyé un nouveau message',
        time: isArabic ? 'منذ ساعتين' : 'Il y a 2h',
        icon: Icons.message,
        color: const Color(0xFF667eea),
        isUnread: true,
      ),
      NotificationItem(
        title: isArabic ? 'قائمة طعام جاهزة' : 'Menu généré',
        subtitle: isArabic ? 'قائمة طعام لوكاس جاهزة' : 'Le menu de Lucas est prêt',
        time: isArabic ? 'منذ 4 ساعات' : 'Il y a 4h',
        icon: Icons.restaurant_menu,
        color: const Color(0xFF4caf50),
        isUnread: true,
      ),
      NotificationItem(
        title: isArabic ? 'تذكير بالوجبة' : 'Rappel de repas',
        subtitle: isArabic ? 'حان وقت وجبة لوكاس' : 'Il est temps de nourrir Lucas',
        time: isArabic ? 'منذ 6 ساعات' : 'Il y a 6h',
        icon: Icons.schedule,
        color: const Color(0xFFff9800),
        isUnread: false,
      ),
      NotificationItem(
        title: isArabic ? 'تحديث التطبيق' : 'Mise à jour disponible',
        subtitle: isArabic ? 'إصدار جديد من التطبيق متاح' : 'Une nouvelle version est disponible',
        time: isArabic ? 'أمس' : 'Hier',
        icon: Icons.system_update,
        color: const Color(0xFF9c27b0),
        isUnread: false,
      ),
      NotificationItem(
        title: isArabic ? 'رسالة ترحيبية' : 'Message de bienvenue',
        subtitle: isArabic ? 'مرحباً بك في تطبيق التغذية' : 'Bienvenue dans l\'application',
        time: isArabic ? 'منذ 3 أيام' : 'Il y a 3 jours',
        icon: Icons.waving_hand,
        color: const Color(0xFF10B981),
        isUnread: false,
      ),
    ];
  }

  Widget _buildNotificationItem(NotificationItem notification) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      child: Row(
        children: [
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
                          fontWeight: notification.isUnread ? FontWeight.w600 : FontWeight.w500,
                          color: notification.isUnread ? const Color(0xFF1E293B) : Colors.grey[700],
                        ),
                      ),
                    ),
                    if (notification.isUnread)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Color(0xFF667eea),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  notification.subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  notification.time,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              // TODO: Implémenter les actions
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'mark_read',
                child: Row(
                  children: [
                    const Icon(Icons.done, size: 16),
                    const SizedBox(width: 8),
                    Text(isArabic ? 'تحديد كمقروء' : 'Marquer comme lu'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    const Icon(Icons.delete, size: 16, color: Color(0xFFEF4444)),
                    const SizedBox(width: 8),
                    Text(
                      isArabic ? 'حذف' : 'Supprimer',
                      style: const TextStyle(color: Color(0xFFEF4444)),
                    ),
                  ],
                ),
              ),
            ],
            child: const Icon(
              Icons.more_vert,
              color: Color(0xFF64748B),
              size: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationItem {
  final String title;
  final String subtitle;
  final String time;
  final IconData icon;
  final Color color;
  final bool isUnread;

  NotificationItem({
    required this.title,
    required this.subtitle,
    required this.time,
    required this.icon,
    required this.color,
    required this.isUnread,
  });
}
