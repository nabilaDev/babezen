import 'package:flutter/material.dart';

class AdminRecentActivity extends StatelessWidget {
  final bool isArabic;
  
  const AdminRecentActivity({
    super.key,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isArabic ? 'النشاط الأخير' : 'Activité Récente',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C2C2C),
              ),
            ),
            TextButton(
              onPressed: () {
                // TODO: Naviguer vers l'historique complet
              },
              child: Text(
                isArabic ? 'عرض الكل' : 'Voir tout',
                style: const TextStyle(
                  color: Color(0xFF4A4A4A),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              _buildActivityItem(
                icon: Icons.person_add,
                title: isArabic ? 'مستخدم جديد مسجل' : 'Nouvel utilisateur inscrit',
                subtitle: isArabic ? 'أم جديدة انضمت للنظام' : 'Une nouvelle maman a rejoint le système',
                time: isArabic ? 'منذ 5 دقائق' : 'Il y a 5 minutes',
                color: const Color(0xFF4A4A4A),
              ),
              const Divider(height: 24),
              _buildActivityItem(
                icon: Icons.payment,
                title: isArabic ? 'دفعة جديدة مستلمة' : 'Nouveau paiement reçu',
                subtitle: isArabic ? 'دفعة شهرية من أحد الآباء' : 'Paiement mensuel d\'un parent',
                time: isArabic ? 'منذ 15 دقيقة' : 'Il y a 15 minutes',
                color: const Color(0xFF66BB6A),
              ),
              const Divider(height: 24),
              _buildActivityItem(
                icon: Icons.medical_services,
                title: isArabic ? 'طبيب أطفال جديد' : 'Nouveau pédiatre',
                subtitle: isArabic ? 'طبيب أطفال انضم للفريق' : 'Un pédiatre a rejoint l\'équipe',
                time: isArabic ? 'منذ ساعة' : 'Il y a 1 heure',
                color: const Color(0xFF42A5F5),
              ),
              const Divider(height: 24),
              _buildActivityItem(
                icon: Icons.notifications,
                title: isArabic ? 'إشعار مرسل' : 'Notification envoyée',
                subtitle: isArabic ? 'إشعار عام لجميع المستخدمين' : 'Notification générale à tous les utilisateurs',
                time: isArabic ? 'منذ ساعتين' : 'Il y a 2 heures',
                color: const Color(0xFFEF5350),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivityItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C2C2C),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        Text(
          time,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[500],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
