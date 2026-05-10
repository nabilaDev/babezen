import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../auth/data/repositories/pediatre_repository_impl.dart';
import '../../../attribution/presentation/widgets/pediatre_attribution_page.dart';
import '../../../attribution/presentation/providers/attribution_provider.dart';
import '../../../messages/presentation/providers/message_provider.dart';
import '../widgets/dashboard_overview.dart';
import '../widgets/agenda_widget.dart';
import '../widgets/messagerie_widget.dart';
import '../widgets/patients_widget.dart';
import '../widgets/profil_widget.dart';
import '../widgets/parametres_widget.dart';
import '../widgets/finances_widget.dart';
import '../widgets/notifications_panel.dart';

class MedecinDashboardPage extends ConsumerStatefulWidget {
  const MedecinDashboardPage({super.key});

  @override
  ConsumerState<MedecinDashboardPage> createState() => _MedecinDashboardPageState();
}

class _MedecinDashboardPageState extends ConsumerState<MedecinDashboardPage> {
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
        page: DashboardOverview(currentUser: currentUser),
      ),
      DashboardItem(
        title: 'Agenda',
        titleAr: 'الأجندة',
        icon: Icons.calendar_today,
        page: AgendaWidget(),
      ),
      DashboardItem(
        title: 'Messagerie',
        titleAr: 'الرسائل',
        icon: Icons.message,
        page: MessagerieWidget(),
      ),
      DashboardItem(
        title: 'Attributions',
        titleAr: 'الطلبات',
        icon: Icons.pending_actions,
        page: PediatreAttributionPage(),
      ),
      DashboardItem(
        title: 'Patients',
        titleAr: 'المرضى',
        icon: Icons.people,
        page: PatientsWidget(),
      ),
      DashboardItem(
        title: 'Mon Profil',
        titleAr: 'ملفي الشخصي',
        icon: Icons.person,
        page: ProfilWidget(currentUser: currentUser),
      ),
      DashboardItem(
        title: 'Paramètres',
        titleAr: 'الإعدادات',
        icon: Icons.settings,
        page: ParametresWidget(),
      ),
      DashboardItem(
        title: 'Finances',
        titleAr: 'المالية',
        icon: Icons.account_balance_wallet,
        page: FinancesWidget(),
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

    // Vérifier si l'utilisateur est connecté et est un pédiatre
    if (currentUser == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (currentUser.role != UserRole.pediatre) {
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
      body: isMobile ? _buildMobileLayout(isArabic, currentItem, currentUser!, dashboardItems) : 
             isTablet ? _buildTabletLayout(isArabic, currentItem, currentUser!, dashboardItems) : 
             _buildDesktopLayout(isArabic, currentItem, currentUser!, dashboardItems),
      
      // Drawer pour mobile
      drawer: isMobile ? _buildMobileDrawer(isArabic, currentUser!, dashboardItems) : null,
      
      // Notifications Panel - seulement si pas de drawer mobile
      endDrawer: !isMobile && _isNotificationsOpen ? NotificationsPanel(
        onClose: () => setState(() => _isNotificationsOpen = false),
        isArabic: isArabic,
      ) : null,
    );
  }

  Widget _buildMobileLayout(bool isArabic, DashboardItem currentItem, UserModel currentUser, List<DashboardItem> dashboardItems) {
    return Column(
      children: [
        // Header mobile
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Menu burger
              IconButton(
                onPressed: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
                icon: const Icon(Icons.menu, color: Color(0xFF1E293B)),
              ),
              const SizedBox(width: 12),
              
              // Titre
              Expanded(
                child: Text(
                  isArabic ? currentItem.titleAr : currentItem.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ),
              
              // Notifications
              Stack(
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _isNotificationsOpen = !_isNotificationsOpen;
                      });
                    },
                    icon: const Icon(Icons.notifications_outlined, size: 24),
                    color: const Color(0xFF42A5F5),
                  ),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        // Content
        Expanded(
          child: currentItem.page,
        ),
      ],
    );
  }

  Widget _buildTabletLayout(bool isArabic, DashboardItem currentItem, UserModel currentUser, List<DashboardItem> dashboardItems) {
    return Row(
      children: [
        // Sidebar compacte pour tablette
        _buildTabletSidebar(isArabic, dashboardItems, currentUser),
        
        // Main Content
        Expanded(
          child: Column(
            children: [
              // Header
              _buildHeader(isArabic, dashboardItems),
              
              // Content
              Expanded(
                child: currentItem.page,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTabletSidebar(bool isArabic, List<DashboardItem> dashboardItems, UserModel currentUser) {
    return Container(
      width: 200, // Plus étroit que desktop
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Logo et Doctor Info compact
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF42A5F5), Color(0xFF66BB6A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                // Logo
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Icon(
                    Icons.medical_services,
                    color: Colors.white,
                    size: 25,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Doctor Name
                Text(
                  'Dr. ${currentUser.name}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isArabic ? 'طبيب أطفال' : 'Pédiatre',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          
          // Navigation Items compactes
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: dashboardItems.length,
              itemBuilder: (context, index) {
                final item = dashboardItems[index];
                final isSelected = _selectedIndex == index;
                
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: ListTile(
                    leading: Icon(
                      item.icon,
                      color: isSelected ? const Color(0xFF42A5F5) : Colors.grey[600],
                      size: 20,
                    ),
                    title: Text(
                      isArabic ? item.titleAr : item.title,
                      style: TextStyle(
                        color: isSelected ? const Color(0xFF42A5F5) : const Color(0xFF1E293B),
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                    selected: isSelected,
                    selectedTileColor: const Color(0xFF42A5F5).withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    onTap: () {
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                  ),
                );
              },
            ),
          ),
          
          // Logout Button compact
          Container(
            padding: const EdgeInsets.all(12),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Color(0xFFEF4444), size: 20),
              title: Text(
                isArabic ? 'تسجيل الخروج' : 'Déconnexion',
                style: const TextStyle(
                  color: Color(0xFFEF4444),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              onTap: () {
                _showLogoutDialog(isArabic);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(bool isArabic, DashboardItem currentItem, UserModel currentUser, List<DashboardItem> dashboardItems) {
    return Row(
      children: [
        // Sidebar Navigation
        _buildSidebar(isArabic, dashboardItems, currentUser),
        
        // Main Content
        Expanded(
          child: Column(
            children: [
              // Header
              _buildHeader(isArabic, dashboardItems),
              
              // Content
              Expanded(
                child: currentItem.page,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileDrawer(bool isArabic, UserModel currentUser, List<DashboardItem> dashboardItems) {
    return Drawer(
      child: Column(
        children: [
          // Header du drawer
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF42A5F5), Color(0xFF66BB6A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                // Logo
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Icon(
                    Icons.medical_services,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Doctor Name
                Text(
                  'Dr. ${currentUser.name}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isArabic ? 'طبيب أطفال' : 'Pédiatre',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          
          // Navigation Items
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: dashboardItems.length,
              itemBuilder: (context, index) {
                final item = dashboardItems[index];
                final isSelected = _selectedIndex == index;
                
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    leading: Icon(
                      item.icon,
                      color: isSelected ? const Color(0xFF42A5F5) : Colors.grey[600],
                      size: 24,
                    ),
                    title: Text(
                      isArabic ? item.titleAr : item.title,
                      style: TextStyle(
                        color: isSelected ? const Color(0xFF42A5F5) : const Color(0xFF1E293B),
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                    selected: isSelected,
                    selectedTileColor: const Color(0xFF42A5F5).withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onTap: () {
                      setState(() {
                        _selectedIndex = index;
                      });
                      Navigator.pop(context); // Fermer le drawer
                    },
                  ),
                );
              },
            ),
          ),
          
          // Logout Button
          Container(
            padding: const EdgeInsets.all(16),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Color(0xFFEF4444)),
              title: Text(
                isArabic ? 'تسجيل الخروج' : 'Déconnexion',
                style: const TextStyle(
                  color: Color(0xFFEF4444),
                  fontWeight: FontWeight.w600,
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () {
                Navigator.pop(context);
                _showLogoutDialog(isArabic);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(bool isArabic, List<DashboardItem> dashboardItems, UserModel currentUser) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth >= 768 && screenWidth < 1024;
    
    return Container(
      width: isTablet ? 200 : 280,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Logo and Doctor Info
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF42A5F5), Color(0xFF66BB6A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                // Logo
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Icon(
                    Icons.medical_services,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Doctor Name
                Text(
                  'Dr. ${currentUser.name}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isArabic ? 'طبيب أطفال' : 'Pédiatre',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          
          // Navigation Items
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: dashboardItems.length,
              itemBuilder: (context, index) {
                final item = dashboardItems[index];
                final isSelected = _selectedIndex == index;
                
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  child: ListTile(
                    leading: Icon(
                      item.icon,
                      color: isSelected ? const Color(0xFF42A5F5) : Colors.grey[600],
                      size: 24,
                    ),
                    title: Text(
                      isArabic ? item.titleAr : item.title,
                      style: TextStyle(
                        color: isSelected ? const Color(0xFF42A5F5) : const Color(0xFF1E293B),
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        fontSize: 16,
                      ),
                    ),
                    selected: isSelected,
                    selectedTileColor: const Color(0xFF42A5F5).withOpacity(0.1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onTap: () {
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                  ),
                );
              },
            ),
          ),
          
          // Logout Button
          Container(
            padding: const EdgeInsets.all(16),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Color(0xFFEF4444)),
              title: Text(
                isArabic ? 'تسجيل الخروج' : 'Déconnexion',
                style: const TextStyle(
                  color: Color(0xFFEF4444),
                  fontWeight: FontWeight.w600,
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              onTap: () {
                _showLogoutDialog(isArabic);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isArabic, List<DashboardItem> dashboardItems) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    final isTablet = screenWidth >= 768 && screenWidth < 1024;
    
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : isTablet ? 20 : 24, 
        vertical: isMobile ? 12 : 16
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: isMobile ? _buildMobileHeader(isArabic, dashboardItems) : _buildDesktopHeader(isArabic, dashboardItems),
    );
  }

  Widget _buildMobileHeader(bool isArabic, List<DashboardItem> dashboardItems) {
    return Column(
      children: [
        Row(
          children: [
            // Page Title
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isArabic ? dashboardItems[_selectedIndex].titleAr : dashboardItems[_selectedIndex].title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isArabic ? 'مرحباً دكتور' : 'Bonjour docteur',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            
            // Notifications
            Stack(
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _isNotificationsOpen = !_isNotificationsOpen;
                    });
                  },
                  icon: const Icon(Icons.notifications_outlined, size: 24),
                  color: const Color(0xFF42A5F5),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        // Quick Stats mobile
        _buildMobileQuickStats(isArabic),
      ],
    );
  }

  Widget _buildDesktopHeader(bool isArabic, List<DashboardItem> dashboardItems) {
    return Row(
      children: [
        // Page Title
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isArabic ? dashboardItems[_selectedIndex].titleAr : dashboardItems[_selectedIndex].title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isArabic ? 'مرحباً دكتور، كيف يمكنني مساعدتك اليوم؟' : 'Bonjour docteur, comment puis-je vous aider aujourd\'hui ?',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        
        // Quick Stats
        _buildQuickStats(isArabic),
        
        const SizedBox(width: 24),
        
        // Notifications
        Stack(
          children: [
            IconButton(
              onPressed: () {
                setState(() {
                  _isNotificationsOpen = !_isNotificationsOpen;
                });
              },
              icon: const Icon(Icons.notifications_outlined, size: 28),
              color: const Color(0xFF42A5F5),
            ),
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
        
        const SizedBox(width: 16),
        
        // Doctor Avatar
        GestureDetector(
          onTap: () {
            setState(() {
              _selectedIndex = 4; // Profil
            });
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF42A5F5).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF42A5F5).withOpacity(0.3),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.person,
              color: Color(0xFF42A5F5),
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileQuickStats(bool isArabic) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.people,
            value: '24',
            label: isArabic ? 'مرضى' : 'Patients',
            color: const Color(0xFF10B981),
            isMobile: true,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            icon: Icons.calendar_today,
            value: '8',
            label: isArabic ? 'RDV' : 'RDV',
            color: const Color(0xFF3B82F6),
            isMobile: true,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            icon: Icons.message,
            value: '12',
            label: isArabic ? 'Messages' : 'Messages',
            color: const Color(0xFF8B5CF6),
            isMobile: true,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildStatCard(
            icon: Icons.account_balance_wallet,
            value: '2.4k',
            label: isArabic ? 'TND' : 'TND',
            color: const Color(0xFFF59E0B),
            isMobile: true,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStats(bool isArabic) {
    final currentUser = ref.watch(currentUserProvider);
    
    if (currentUser == null) {
      return const SizedBox.shrink();
    }
    
    // Récupérer le nombre réel de patients
    final acceptedAttributionsAsync = ref.watch(acceptedAttributionsByPediatreProvider(currentUser.id));
    final patientsCount = acceptedAttributionsAsync.when(
      data: (attributions) => attributions.length,
      loading: () => 0,
      error: (_, __) => 0,
    );
    
    // Récupérer le nombre de messages non lus
    final conversationsAsync = ref.watch(conversationsProvider(currentUser.id));
    final unreadMessagesCount = conversationsAsync.when(
      data: (conversations) => conversations.fold(0, (sum, conv) => sum + conv.unreadCount),
      loading: () => 0,
      error: (_, __) => 0,
    );
    
    return Row(
      children: [
        _buildStatCard(
          icon: Icons.people,
          value: '$patientsCount',
          label: isArabic ? 'مرضى' : 'Patients',
          color: const Color(0xFF10B981),
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          icon: Icons.message,
          value: '$unreadMessagesCount',
          label: isArabic ? 'Messages' : 'Messages',
          color: const Color(0xFF8B5CF6),
        ),
        const SizedBox(width: 16),
        _buildStatCard(
          icon: Icons.account_balance_wallet,
          value: '2.4k',
          label: isArabic ? 'TND' : 'TND',
          color: const Color(0xFFF59E0B),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    bool isMobile = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 8 : 12, 
        vertical: isMobile ? 6 : 8
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: isMobile ? _buildMobileStatCard(icon, value, label, color) : _buildDesktopStatCard(icon, value, label, color),
    );
  }

  Widget _buildMobileStatCard(IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: color.withOpacity(0.8),
            fontSize: 9,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDesktopStatCard(IconData icon, String value, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: color.withOpacity(0.8),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _showLogoutDialog(bool isArabic) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.logout,
              color: const Color(0xFFEF4444),
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              isArabic ? 'تأكيد تسجيل الخروج' : 'Confirmer la déconnexion',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          isArabic 
            ? 'هل أنت متأكد من تسجيل الخروج؟'
            : 'Êtes-vous sûr de vouloir vous déconnecter ?',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              isArabic ? 'إلغاء' : 'Annuler',
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              isArabic ? 'تسجيل الخروج' : 'Déconnexion',
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await _handleLogout(isArabic);
    }
  }

  Future<void> _handleLogout(bool isArabic) async {
    try {
      // Afficher un indicateur de chargement
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      // Déconnecter de Firebase Auth
      final repository = PediatreRepositoryImpl();
      await repository.logout();

      // Mettre à jour le provider pour effacer l'utilisateur
      ref.read(currentUserProvider.notifier).state = null;
      ref.read(authStateProvider.notifier).state = false;

      // Fermer tous les dialogs
      if (mounted) {
        while (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      }

      // Naviguer vers la page de sélection de rôle
      if (mounted) {
        context.go('/role-selection');
      }

      // Afficher un message de succès
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic ? 'تم تسجيل الخروج بنجاح' : 'Déconnexion réussie',
            ),
            backgroundColor: const Color(0xFF10B981),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // Fermer le dialog de chargement en cas d'erreur
      if (mounted) {
        Navigator.pop(context);
      }

      // Afficher un message d'erreur
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic 
                ? 'خطأ في تسجيل الخروج: $e'
                : 'Erreur lors de la déconnexion: $e',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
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
