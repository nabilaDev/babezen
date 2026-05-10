import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../../features/auth/domain/models/user_model.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/login_maman_page.dart';
import '../../features/auth/presentation/pages/login_pediatre_page.dart';
import '../../features/auth/presentation/pages/login_parent_page.dart';
import '../../features/auth/presentation/pages/login_admin_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/auth/presentation/pages/register_parent_page.dart';
import '../../features/auth/presentation/pages/register_pediatre_page.dart';
import '../../features/role_selection/presentation/pages/role_selection_page.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/maman_dashboard_page.dart';
import '../../features/baby/presentation/pages/baby_profile_page.dart';
import '../../features/baby/presentation/pages/add_baby_page.dart';
import '../../features/history/presentation/pages/history_page.dart';
import '../../features/chatbot/presentation/pages/chatbot_page.dart';
import '../../features/messages/presentation/pages/messages_page.dart';
import '../../features/messages/presentation/pages/chat_page.dart';
import '../../features/messages/presentation/pages/select_pediatre_page.dart';
import '../../features/messages/presentation/pages/parent_chat_page.dart';
import '../../features/messages/presentation/pages/conversations_page.dart';
import '../../features/messages/presentation/pages/conversation_page.dart';
import '../../features/subscription/presentation/pages/subscription_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/pediatre/presentation/pages/pediatre_dashboard_page.dart';
import '../../features/pediatre/presentation/pages/medecin_dashboard_page.dart';
import '../../features/menu/presentation/pages/menu_generation_page.dart';
import '../../features/menu/presentation/pages/menu_result_page.dart';
import '../../features/menu/presentation/pages/mes_menus_page.dart';
import '../../features/menu/presentation/pages/all_menus_page.dart';
import '../../features/menu/presentation/pages/manual_menus_page.dart';
import '../../features/menu/presentation/pages/manual_menu_detail_page.dart';
import '../../features/menu/domain/models/manual_menu_model.dart';
import '../../features/baby/domain/models/baby_model.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final currentUser = ref.watch(currentUserProvider);
  
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = authState;
      final isOnAuthPages = state.matchedLocation == '/login' || 
                           state.matchedLocation == '/login-maman' ||
                           state.matchedLocation == '/login-pediatre' ||
                           state.matchedLocation == '/login-admin' ||
                           state.matchedLocation == '/register' ||
                           state.matchedLocation == '/register-parent' ||
                           state.matchedLocation == '/register-pediatre' ||
                           state.matchedLocation == '/role-selection';
      
      print('🔍 État de redirection - isLoggedIn: $isLoggedIn, location: ${state.matchedLocation}');
      print('🔍 isOnAuthPages: $isOnAuthPages');
      
      if (!isLoggedIn && !isOnAuthPages) {
        print('❌ Non connecté et pas sur page auth, redirection vers /role-selection');
        return '/role-selection';
      }
      
      // Si connecté, rediriger selon le rôle
      if (isLoggedIn && currentUser != null) {
        print('🔄 Utilisateur connecté avec rôle: ${currentUser.role.name}');
        
        // Si on est sur une page d'auth, rediriger selon le rôle
        if (isOnAuthPages || state.matchedLocation == '/splash') {
          switch (currentUser.role) {
            case UserRole.admin:
              print('🎯 Redirection vers Admin Dashboard');
              return '/admin-dashboard';
                case UserRole.pediatre:
                  print('🎯 Redirection vers Dashboard Pédiatre');
                  return '/medecin-dashboard';
            case UserRole.maman:
            default:
              print('🎯 Redirection vers Espace Maman');
              return '/home';
          }
        }
      }
      
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/login-maman',
        builder: (context, state) => const LoginMamanPage(),
      ),
      GoRoute(
        path: '/login-pediatre',
        builder: (context, state) => const LoginPediatrePage(),
      ),
      GoRoute(
        path: '/login-parent',
        builder: (context, state) => const LoginParentPage(),
      ),
      GoRoute(
        path: '/login-admin',
        builder: (context, state) => const LoginAdminPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/register-parent',
        builder: (context, state) => const RegisterParentPage(),
      ),
      GoRoute(
        path: '/register-pediatre',
        builder: (context, state) => const RegisterPediatrePage(),
      ),
      GoRoute(
        path: '/role-selection',
        builder: (context, state) => const RoleSelectionPage(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const MamanDashboardPage(),
      ),
      GoRoute(
        path: '/baby-profile/:babyId',
        builder: (context, state) {
          final babyId = state.pathParameters['babyId']!;
          return BabyProfilePage(babyId: babyId);
        },
      ),
      GoRoute(
        path: '/add-baby',
        builder: (context, state) => const AddBabyPage(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryPage(),
      ),
      GoRoute(
        path: '/chatbot',
        builder: (context, state) => const ChatbotPage(),
      ),
      GoRoute(
        path: '/messages',
        builder: (context, state) => const ConversationsPage(),
      ),
      GoRoute(
        path: '/chat/:pediatreId',
        builder: (context, state) {
          final pediatreId = state.pathParameters['pediatreId']!;
          return ChatPage(pediatreId: pediatreId);
        },
      ),
      GoRoute(
        path: '/select-pediatre',
        builder: (context, state) => const SelectPediatrePage(),
      ),
      GoRoute(
        path: '/parent-chat/:pediatreId',
        builder: (context, state) {
          final pediatreId = state.pathParameters['pediatreId']!;
          final pediatreName = state.uri.queryParameters['name'] ?? 'Pédiatre';
          final babyName = state.uri.queryParameters['baby'];
          return ParentChatPage(
            pediatreId: pediatreId,
            pediatreName: pediatreName,
            babyName: babyName,
          );
        },
      ),
      GoRoute(
        path: '/conversation/:conversationId',
        builder: (context, state) {
          final conversationId = state.pathParameters['conversationId']!;
          final pediatreName = state.uri.queryParameters['pediatreName'];
          final babyName = state.uri.queryParameters['babyName'];
          return ConversationPage(
            conversationId: conversationId,
            pediatreName: pediatreName,
            babyName: babyName,
          );
        },
      ),
      GoRoute(
        path: '/subscription',
        builder: (context, state) => const SubscriptionPage(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfilePage(),
      ),
          GoRoute(
            path: '/admin-dashboard',
            builder: (context, state) => const AdminDashboardPage(),
          ),
          GoRoute(
            path: '/pediatre-dashboard',
            builder: (context, state) => const PediatreDashboardPage(),
          ),
      GoRoute(
        path: '/medecin-dashboard',
        builder: (context, state) => const MedecinDashboardPage(),
      ),
      GoRoute(
        path: '/menu-generation',
        builder: (context, state) => const MenuGenerationPage(),
      ),
      GoRoute(
        path: '/menu-result',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return MenuResultPage(menuData: extra ?? {});
        },
      ),
      GoRoute(
        path: '/mes-menus',
        builder: (context, state) => const AllMenusPage(),
      ),
      GoRoute(
        path: '/manual-menus',
        builder: (context, state) => const ManualMenusPage(),
      ),
      GoRoute(
        path: '/manual-menu-detail',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          final menu = extra?['menu'] as ManualMenuModel?;
          final baby = extra?['baby'] as BabyModel?;
          
          if (menu == null) {
            return const Scaffold(
              body: Center(
                child: Text('Menu non trouvé'),
              ),
            );
          }
          
          return ManualMenuDetailPage(
            menu: menu,
            baby: baby,
          );
        },
      ),
    ],
  );
});