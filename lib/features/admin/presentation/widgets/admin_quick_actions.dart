import 'package:flutter/material.dart';

class AdminQuickActions extends StatelessWidget {
  final bool isArabic;
  
  const AdminQuickActions({
    super.key,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isArabic ? 'الإجراءات السريعة' : 'Actions Rapides',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF2C2C2C),
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.5,
          children: [
            _buildActionCard(
              title: isArabic ? 'إضافة مستخدم' : 'Ajouter Utilisateur',
              subtitle: isArabic ? 'إنشاء حساب جديد' : 'Créer un nouveau compte',
              icon: Icons.person_add,
              color: const Color(0xFF4A4A4A),
              onTap: () {
                // TODO: Naviguer vers l'ajout d'utilisateur
              },
            ),
            _buildActionCard(
              title: isArabic ? 'إرسال إشعار' : 'Envoyer Notification',
              subtitle: isArabic ? 'إشعار عام للمستخدمين' : 'Notification générale',
              icon: Icons.notifications_active,
              color: const Color(0xFF42A5F5),
              onTap: () {
                // TODO: Ouvrir l'interface d'envoi de notification
              },
            ),
            _buildActionCard(
              title: isArabic ? 'إدارة القوائم' : 'Gérer Menus',
              subtitle: isArabic ? 'تعديل القوائم النموذجية' : 'Modifier les menus types',
              icon: Icons.restaurant_menu,
              color: const Color(0xFF66BB6A),
              onTap: () {
                // TODO: Naviguer vers la gestion des menus
              },
            ),
            _buildActionCard(
              title: isArabic ? 'عرض التقارير' : 'Voir Rapports',
              subtitle: isArabic ? 'إحصائيات مفصلة' : 'Statistiques détaillées',
              icon: Icons.analytics,
              color: const Color(0xFFEF5350),
              onTap: () {
                // TODO: Naviguer vers les rapports
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: color.withOpacity(0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
              BoxShadow(
                color: Colors.white,
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withOpacity(0.15),
                      color.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 28,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(
                    Icons.arrow_forward,
                    color: color,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isArabic ? 'ابدأ الآن' : 'Commencer',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
