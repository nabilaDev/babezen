import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/language_provider.dart';
import '../../../../core/widgets/responsive_layout.dart';
import '../widgets/pediatre_patients_list.dart';
import '../widgets/pediatre_daily_menus.dart';
import '../widgets/pediatre_growth_tracking.dart';
import '../widgets/pediatre_messaging.dart';
import '../widgets/pediatre_profile.dart';

class PediatreDashboardPage extends ConsumerStatefulWidget {
  const PediatreDashboardPage({super.key});

  @override
  ConsumerState<PediatreDashboardPage> createState() => _PediatreDashboardPageState();
}

class _PediatreDashboardPageState extends ConsumerState<PediatreDashboardPage>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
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
                Icons.medical_services,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              isArabic ? 'لوحة التحكم الطبية' : 'Tableau de Bord Pédiatre',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontSize: 20,
              ),
            ),
          ],
        ),
        backgroundColor: const Color(0xFF42A5F5),
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF42A5F5),
                Color(0xFF66BB6A),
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
                  _tabController.animateTo(4); // Profil tab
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
                color: const Color(0xFF42A5F5).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              indicatorPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              labelColor: const Color(0xFF42A5F5),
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
                  icon: const Icon(Icons.child_care, size: 20),
                  text: isArabic ? 'المرضى' : 'Patients',
                ),
                Tab(
                  icon: const Icon(Icons.restaurant_menu, size: 20),
                  text: isArabic ? 'القوائم' : 'Menus',
                ),
                Tab(
                  icon: const Icon(Icons.trending_up, size: 20),
                  text: isArabic ? 'النمو' : 'Croissance',
                ),
                Tab(
                  icon: const Icon(Icons.message, size: 20),
                  text: isArabic ? 'الرسائل' : 'Messages',
                ),
                Tab(
                  icon: const Icon(Icons.person, size: 20),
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
    return TabBarView(
      controller: _tabController,
      children: [
        // Liste des patients
        PediatrePatientsList(isArabic: isArabic),
        
        // Menus journaliers
        PediatreDailyMenus(isArabic: isArabic),
        
        // Suivi croissance
        PediatreGrowthTracking(isArabic: isArabic),
        
        // Messagerie
        PediatreMessaging(isArabic: isArabic),
        
        // Profil pédiatre
        PediatreProfile(isArabic: isArabic),
      ],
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
