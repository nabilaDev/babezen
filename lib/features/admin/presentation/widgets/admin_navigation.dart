import 'package:flutter/material.dart';

class AdminNavigation extends StatelessWidget {
  final bool isArabic;
  final int selectedIndex;
  final Function(int) onTap;
  
  const AdminNavigation({
    super.key,
    required this.isArabic,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildNavItem(
            icon: Icons.dashboard,
            label: isArabic ? 'الرئيسية' : 'Accueil',
            index: 0,
          ),
          _buildNavItem(
            icon: Icons.people,
            label: isArabic ? 'المستخدمين' : 'Utilisateurs',
            index: 1,
          ),
          _buildNavItem(
            icon: Icons.restaurant_menu,
            label: isArabic ? 'القوائم' : 'Menus',
            index: 2,
          ),
          _buildNavItem(
            icon: Icons.payment,
            label: isArabic ? 'المدفوعات' : 'Paiements',
            index: 3,
          ),
          _buildNavItem(
            icon: Icons.notifications,
            label: isArabic ? 'الإشعارات' : 'Notifications',
            index: 4,
          ),
          _buildNavItem(
            icon: Icons.person,
            label: isArabic ? 'الملف الشخصي' : 'Profil',
            index: 5,
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isSelected = selectedIndex == index;
    
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onTap(index),
          child: Container(
            height: 60,
            decoration: BoxDecoration(
              color: isSelected 
                ? const Color(0xFF4A4A4A).withOpacity(0.1)
                : Colors.transparent,
              border: isSelected 
                ? const Border(
                    bottom: BorderSide(
                      color: Color(0xFF4A4A4A),
                      width: 2,
                    ),
                  )
                : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isSelected 
                    ? const Color(0xFF4A4A4A)
                    : Colors.grey[600],
                  size: 20,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isSelected 
                      ? FontWeight.w600 
                      : FontWeight.w400,
                    color: isSelected 
                      ? const Color(0xFF4A4A4A)
                      : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
