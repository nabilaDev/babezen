import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/language_provider.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../widgets/admin_navigation.dart';
import '../widgets/admin_stats_cards.dart';
import '../widgets/admin_quick_actions.dart';
import '../widgets/admin_recent_activity.dart';
import '../widgets/admin_status_indicators.dart';

class AdminDashboardPage extends ConsumerStatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  ConsumerState<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends ConsumerState<AdminDashboardPage>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.admin_panel_settings,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              isArabic ? 'لوحة التحكم الإدارية' : 'Tableau de Bord Admin',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontSize: 20,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF1E293B),
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF1E293B),
                Color(0xFF334155),
              ],
            ),
          ),
        ),
        actions: [
          // Sélecteur de langue
          IconButton(
            onPressed: () => ref.read(languageProvider.notifier).toggleLanguage(),
            icon: const Icon(Icons.language, color: Colors.white),
            tooltip: isArabic ? 'تغيير اللغة' : 'Changer la langue',
          ),
          // Menu profil
          PopupMenuButton<String>(
            icon: const Icon(Icons.account_circle, color: Colors.white),
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  _tabController.animateTo(5); // Profil tab
                  break;
                case 'logout':
                  _handleLogout();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(Icons.person),
                    const SizedBox(width: 8),
                    Text(isArabic ? 'الملف الشخصي' : 'Profil'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(
                      isArabic ? 'تسجيل الخروج' : 'Déconnexion',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              indicator: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              indicatorPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              labelColor: const Color(0xFF3B82F6),
              unselectedLabelColor: const Color(0xFF64748B),
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              unselectedLabelStyle: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
              tabs: [
                Tab(
                  icon: const Icon(Icons.dashboard_outlined, size: 20),
                  text: isArabic ? 'الرئيسية' : 'Accueil',
                ),
                Tab(
                  icon: const Icon(Icons.people_outline, size: 20),
                  text: isArabic ? 'المستخدمين' : 'Utilisateurs',
                ),
                Tab(
                  icon: const Icon(Icons.restaurant_menu_outlined, size: 20),
                  text: isArabic ? 'القوائم' : 'Menus',
                ),
                Tab(
                  icon: const Icon(Icons.payment_outlined, size: 20),
                  text: isArabic ? 'المدفوعات' : 'Paiements',
                ),
                Tab(
                  icon: const Icon(Icons.notifications_outlined, size: 20),
                  text: isArabic ? 'الإشعارات' : 'Notifications',
                ),
                Tab(
                  icon: const Icon(Icons.person_outline, size: 20),
                  text: isArabic ? 'الملف الشخصي' : 'Profil',
                ),
              ],
            ),
          ),
        ),
      ),
      body: _buildBody(isArabic),
    );
  }

  Widget _buildBody(bool isArabic) {
    return IndexedStack(
      index: _tabController.index,
      children: [
        // Accueil - Statistiques et activité récente
        _buildDashboardHome(isArabic),
        
        // Gestion des utilisateurs
        _buildUsersManagement(isArabic),
        
        // Gestion des menus
        _buildMenusManagement(isArabic),
        
        // Supervision des paiements
        _buildPaymentsManagement(isArabic),
        
        // Notifications globales
        _buildNotificationsManagement(isArabic),
        
        // Profil admin
        _buildAdminProfile(isArabic),
      ],
    );
  }

  Widget _buildDashboardHome(bool isArabic) {
    return ResponsiveLayout(
      mobile: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cartes de statistiques
            AdminStatsCards(isArabic: isArabic),
            
            const SizedBox(height: 24),
            
            // Actions rapides
            AdminQuickActions(isArabic: isArabic),
            
            const SizedBox(height: 24),
            
            // Indicateurs de statut
            AdminStatusIndicators(isArabic: isArabic),
            
            const SizedBox(height: 24),
            
            // Activité récente
            AdminRecentActivity(isArabic: isArabic),
            
            const SizedBox(height: 24),
            
            // Section supplémentaire pour tester le scroll
            _buildTestScrollSection(isArabic),
          ],
        ),
      ),
      tablet: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cartes de statistiques
            AdminStatsCards(isArabic: isArabic),
            
            const SizedBox(height: 32),
            
            // Actions rapides
            AdminQuickActions(isArabic: isArabic),
            
            const SizedBox(height: 32),
            
            // Indicateurs de statut
            AdminStatusIndicators(isArabic: isArabic),
            
            const SizedBox(height: 32),
            
            // Activité récente
            AdminRecentActivity(isArabic: isArabic),
          ],
        ),
      ),
      desktop: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cartes de statistiques
            AdminStatsCards(isArabic: isArabic),
            
            const SizedBox(height: 40),
            
            // Actions rapides
            AdminQuickActions(isArabic: isArabic),
            
            const SizedBox(height: 40),
            
            // Indicateurs de statut
            AdminStatusIndicators(isArabic: isArabic),
            
            const SizedBox(height: 40),
            
            // Activité récente
            AdminRecentActivity(isArabic: isArabic),
          ],
        ),
      ),
    );
  }

  Widget _buildUsersManagement(bool isArabic) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header avec bouton d'ajout
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isArabic ? 'إدارة المستخدمين' : 'Gestion des Utilisateurs',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  // TODO: Naviguer vers la page d'ajout d'utilisateur
                },
                icon: const Icon(Icons.add),
                label: Text(isArabic ? 'إضافة مستخدم' : 'Ajouter Utilisateur'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A4A4A),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Liste des utilisateurs (placeholder)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.people_outline,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  isArabic 
                    ? 'قائمة المستخدمين ستظهر هنا'
                    : 'La liste des utilisateurs apparaîtra ici',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenusManagement(bool isArabic) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'إدارة القوائم' : 'Gestion des Menus',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.restaurant_menu,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  isArabic 
                    ? 'إدارة القوائم ستظهر هنا'
                    : 'La gestion des menus apparaîtra ici',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentsManagement(bool isArabic) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'إدارة المدفوعات' : 'Gestion des Paiements',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.payment,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  isArabic 
                    ? 'إدارة المدفوعات ستظهر هنا'
                    : 'La gestion des paiements apparaîtra ici',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsManagement(bool isArabic) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'الإشعارات العامة' : 'Notifications Globales',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.notifications,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  isArabic 
                    ? 'إدارة الإشعارات ستظهر هنا'
                    : 'La gestion des notifications apparaîtra ici',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdminProfile(bool isArabic) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'الملف الشخصي' : 'Profil Administrateur',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.admin_panel_settings,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  isArabic 
                    ? 'معلومات الملف الشخصي ستظهر هنا'
                    : 'Les informations du profil apparaîtront ici',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestScrollSection(bool isArabic) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.swap_vert,
                  color: Color(0xFF3B82F6),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                isArabic ? 'اختبار التمرير' : 'Test de Scroll',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Contenu pour forcer le scroll
          ...List.generate(10, (index) => 
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFE2E8F0),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B82F6).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Color(0xFF3B82F6),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isArabic 
                            ? 'عنصر التمرير ${index + 1}'
                            : 'Élément de scroll ${index + 1}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isArabic 
                            ? 'هذا المحتوى يساعد على اختبار التمرير العمودي في الواجهة'
                            : 'Ce contenu aide à tester le scroll vertical dans l\'interface',
                          style: TextStyle(
                            fontSize: 14,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Message de test
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF3B82F6).withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info,
                  color: Color(0xFF3B82F6),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isArabic 
                      ? 'إذا كنت ترى هذا النص، فإن التمرير يعمل بشكل صحيح!'
                      : 'Si vous voyez ce texte, le scroll fonctionne correctement !',
                    style: const TextStyle(
                      color: Color(0xFF3B82F6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          ref.read(languageProvider) == 'ar' 
            ? 'تأكيد تسجيل الخروج' 
            : 'Confirmer la déconnexion',
        ),
        content: Text(
          ref.read(languageProvider) == 'ar' 
            ? 'هل أنت متأكد من تسجيل الخروج؟' 
            : 'Êtes-vous sûr de vouloir vous déconnecter ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              ref.read(languageProvider) == 'ar' ? 'إلغاء' : 'Annuler',
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.go('/role-selection');
            },
            child: Text(
              ref.read(languageProvider) == 'ar' ? 'تسجيل الخروج' : 'Déconnexion',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
