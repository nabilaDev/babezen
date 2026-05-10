import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/baby_provider.dart';
import '../../../auth/domain/models/user_model.dart';
import '../widgets/dashboard_overview_maman.dart';
import '../widgets/mes_enfants_widget.dart';
import '../widgets/nutrition_widget.dart';
import '../widgets/messagerie_maman_widget.dart';
import '../widgets/mon_pediatre_widget.dart';
import '../widgets/abonnement_widget.dart';
import '../widgets/profil_maman_widget.dart';
import '../widgets/parametres_maman_widget.dart';
import '../widgets/notifications_panel_maman.dart';
import '../../../menu/presentation/pages/mes_menus_page.dart';

class MamanDashboardPage extends ConsumerStatefulWidget {
  const MamanDashboardPage({super.key});

  @override
  ConsumerState<MamanDashboardPage> createState() => _MamanDashboardPageState();
}

class _MamanDashboardPageState extends ConsumerState<MamanDashboardPage> {
  int _selectedIndex = 0;
  bool _isDrawerOpen = false;
  bool _isNotificationsOpen = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<DashboardItem> _getDashboardItems(UserModel currentUser) {
    return [
      DashboardItem(
        title: 'Tableau de bord',
        titleAr: 'لوحة التحكم',
        icon: Icons.dashboard,
        page: DashboardOverviewMaman(currentUser: currentUser),
      ),
      DashboardItem(
        title: 'Mes enfants',
        titleAr: 'أطفالي',
        icon: Icons.child_care,
        page: MesEnfantsWidget(),
      ),
          DashboardItem(
            title: 'Mes menus',
            titleAr: 'قوائمي',
            icon: Icons.restaurant_menu,
            page: const MesMenusPage(),
          ),
      DashboardItem(
        title: 'Messagerie',
        titleAr: 'الرسائل',
        icon: Icons.message,
        page: MessagerieMamanWidget(),
      ),
      DashboardItem(
        title: 'Mon pédiatre',
        titleAr: 'طبيبي',
        icon: Icons.medical_services,
        page: MonPediatreWidget(),
      ),
      DashboardItem(
        title: 'Abonnement',
        titleAr: 'الاشتراك',
        icon: Icons.card_membership,
        page: AbonnementWidget(),
      ),
      DashboardItem(
        title: 'Mon Profil',
        titleAr: 'ملفي الشخصي',
        icon: Icons.person,
        page: ProfilMamanWidget(currentUser: currentUser),
      ),
      DashboardItem(
        title: 'Paramètres',
        titleAr: 'الإعدادات',
        icon: Icons.settings,
        page: ParametresMamanWidget(),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    final currentUser = ref.watch(currentUserProvider);
    final dashboardItems = _getDashboardItems(currentUser!);
    final currentItem = dashboardItems[_selectedIndex];
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    final isTablet = screenWidth >= 768 && screenWidth < 1024;

    // Vérifier si l'utilisateur est connecté et est un parent
    if (currentUser == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (currentUser.role != UserRole.maman) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/role-selection');
      });
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: const Color(0xFFF8FAFC),
      body: Row(
        children: [
          // Sidebar pour desktop et tablette
          if (!isMobile) ...[
            _buildSidebar(currentUser, dashboardItems, isArabic, isTablet),
          ],
          
          // Contenu principal
          Expanded(
            child: Column(
              children: [
                // Header
                _buildHeader(currentUser, isArabic),
                
                // Contenu de la page sélectionnée
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: currentItem.page,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      
      // Drawer pour mobile
      drawer: isMobile ? _buildMobileDrawer(currentUser, dashboardItems, isArabic) : null,
      
      // Notifications panel
      endDrawer: _buildNotificationsPanel(currentUser, isArabic),
    );
  }

  Widget _buildHeader(UserModel currentUser, bool isArabic) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          // Logo et titre
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Icon(
                  Icons.child_care,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic ? 'أهلاً وسهلاً' : 'Bonjour ${currentUser.name.split(' ').first} ! 👋',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    isArabic ? 'أم محبة' : 'Maman attentionnée',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          const Spacer(),
          
          // Actions du header
          Row(
            children: [
              // Notifications
              Stack(
                children: [
                  IconButton(
                    onPressed: () => _scaffoldKey.currentState?.openEndDrawer(),
                    icon: const Icon(
                      Icons.notifications_outlined,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                        color: Color(0xFFff4757),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          '3',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(width: 8),
              
              // Profil
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedIndex = 6; // Index du profil
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.white.withOpacity(0.3),
                        child: Text(
                          currentUser.name.isNotEmpty ? currentUser.name[0].toUpperCase() : 'M',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentUser.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            isArabic ? 'أم' : 'Maman',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(UserModel currentUser, List<DashboardItem> dashboardItems, bool isArabic, bool isTablet) {
    return Container(
      width: isTablet ? 200 : 260,
      decoration: const BoxDecoration(
        color: Color(0xFFF8FAFC),
        border: Border(
          right: BorderSide(color: Color(0xFFE2E8F0), width: 1),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          
          // Navigation items
          Expanded(
            child: ListView.builder(
              itemCount: dashboardItems.length,
              itemBuilder: (context, index) {
                final item = dashboardItems[index];
                final isSelected = _selectedIndex == index;
                
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedIndex = index;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFF667eea) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item.icon,
                              color: isSelected ? Colors.white : const Color(0xFF64748B),
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                isArabic ? item.titleAr : item.title,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : const Color(0xFF1E293B),
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Logout button
          Container(
            margin: const EdgeInsets.all(12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () async {
                  // Afficher un dialogue de confirmation
                  final shouldLogout = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(isArabic ? 'تأكيد تسجيل الخروج' : 'Confirmer la déconnexion'),
                      content: Text(isArabic 
                        ? 'هل أنت متأكد من أنك تريد تسجيل الخروج؟' 
                        : 'Êtes-vous sûr de vouloir vous déconnecter ?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text(isArabic ? 'إلغاء' : 'Annuler'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFFEF4444),
                          ),
                          child: Text(isArabic ? 'تسجيل الخروج' : 'Déconnexion'),
                        ),
                      ],
                    ),
                  );
                  
                  if (shouldLogout == true) {
                    // Effectuer la déconnexion
                    await ref.read(authServiceProvider).signOut();
                    if (mounted) {
                      context.go('/role-selection');
                    }
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.logout,
                        color: Color(0xFFEF4444),
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        isArabic ? 'تسجيل الخروج' : 'Déconnexion',
                        style: const TextStyle(
                          color: Color(0xFFEF4444),
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileDrawer(UserModel currentUser, List<DashboardItem> dashboardItems, bool isArabic) {
    return Drawer(
      child: Column(
        children: [
          // Header du drawer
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
                CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  child: Text(
                    currentUser.name.isNotEmpty ? currentUser.name[0].toUpperCase() : 'M',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentUser.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        isArabic ? 'أم محبة' : 'Maman attentionnée',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          // Navigation items
          Expanded(
            child: ListView.builder(
              itemCount: dashboardItems.length,
              itemBuilder: (context, index) {
                final item = dashboardItems[index];
                final isSelected = _selectedIndex == index;
                
                return ListTile(
                  leading: Icon(
                    item.icon,
                    color: isSelected ? const Color(0xFF667eea) : const Color(0xFF64748B),
                  ),
                  title: Text(
                    isArabic ? item.titleAr : item.title,
                    style: TextStyle(
                      color: isSelected ? const Color(0xFF667eea) : const Color(0xFF1E293B),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  selected: isSelected,
                  onTap: () {
                    setState(() {
                      _selectedIndex = index;
                    });
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
          
          // Logout
          ListTile(
            leading: const Icon(Icons.logout, color: Color(0xFFEF4444)),
            title: Text(
              isArabic ? 'تسجيل الخروج' : 'Déconnexion',
              style: const TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w600),
            ),
            onTap: () async {
              Navigator.pop(context);
              
              // Afficher un dialogue de confirmation
              final shouldLogout = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text(isArabic ? 'تأكيد تسجيل الخروج' : 'Confirmer la déconnexion'),
                  content: Text(isArabic 
                    ? 'هل أنت متأكد من أنك تريد تسجيل الخروج؟' 
                    : 'Êtes-vous sûr de vouloir vous déconnecter ?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(isArabic ? 'إلغاء' : 'Annuler'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFEF4444),
                      ),
                      child: Text(isArabic ? 'تسجيل الخروج' : 'Déconnexion'),
                    ),
                  ],
                ),
              );
              
              if (shouldLogout == true) {
                // Effectuer la déconnexion
                await ref.read(authServiceProvider).signOut();
                if (mounted) {
                  context.go('/role-selection');
                }
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsPanel(UserModel currentUser, bool isArabic) {
    return Drawer(
      child: NotificationsPanelMaman(currentUser: currentUser, isArabic: isArabic),
    );
  }
}

class DashboardItem {
  final String title;
  final String titleAr;
  final IconData icon;
  final Widget page;

  DashboardItem({
    required this.title,
    required this.titleAr,
    required this.icon,
    required this.page,
  });
}
