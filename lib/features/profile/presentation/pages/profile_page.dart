import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/subscription_provider.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../subscription/domain/models/subscription_model.dart';
import '../widgets/profile_section.dart';
import '../widgets/settings_section.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final currentSubscription = ref.watch(currentSubscriptionProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // TODO: Implémenter la déconnexion
            },
          ),
        ],
      ),
      body: currentUser == null 
        ? _buildErrorState(context)
        : _buildProfileContent(context, currentUser, currentSubscription),
    );
  }

  Widget _buildProfileContent(BuildContext context, UserModel user, AsyncValue<SubscriptionModel?> currentSubscription) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête du profil
          _buildProfileHeader(context, user),
          const SizedBox(height: 24),
          
          // Informations personnelles
          ProfileSection(
            title: 'Informations personnelles',
            children: [
              _buildInfoItem(
                context,
                'Nom',
                user.name,
                Icons.person,
              ),
              _buildInfoItem(
                context,
                'Email',
                user.email,
                Icons.email,
              ),
              _buildInfoItem(
                context,
                'Rôle',
                user.role.toString().split('.').last,
                Icons.badge,
              ),
              _buildInfoItem(
                context,
                'Membre depuis',
                '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}',
                Icons.calendar_today,
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Abonnement
          ProfileSection(
            title: 'Abonnement',
            children: [
              _buildSubscriptionInfo(context, currentSubscription),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Paramètres
          SettingsSection(
            title: 'Paramètres',
            children: [
              _buildSettingsItem(
                context,
                'Notifications',
                'Gérer les notifications',
                Icons.notifications,
                () {},
              ),
              _buildSettingsItem(
                context,
                'Confidentialité',
                'Paramètres de confidentialité',
                Icons.privacy_tip,
                () {},
              ),
              _buildSettingsItem(
                context,
                'Aide',
                'Centre d\'aide et support',
                Icons.help,
                () {},
              ),
              _buildSettingsItem(
                context,
                'À propos',
                'Version 1.0.0',
                Icons.info,
                () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, UserModel user) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.white,
            child: Text(
              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  user.email,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    user.role.toString().split('.').last,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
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

  Widget _buildInfoItem(BuildContext context, String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubscriptionInfo(BuildContext context, AsyncValue<SubscriptionModel?> currentSubscription) {
    return currentSubscription.when(
      data: (subscription) {
        if (subscription == null) {
          return _buildInfoItem(
            context,
            'Statut',
            'Gratuit',
            Icons.free_breakfast,
          );
        }
        
        return Column(
          children: [
            _buildInfoItem(
              context,
              'Plan',
              subscription.plan.toString().split('.').last,
              Icons.star,
            ),
            _buildInfoItem(
              context,
              'Prix',
              '${subscription.amount} TND',
              Icons.attach_money,
            ),
            _buildInfoItem(
              context,
              'Statut',
              subscription.isActive ? 'Actif' : 'Inactif',
              subscription.isActive ? Icons.check_circle : Icons.cancel,
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => _buildInfoItem(
        context,
        'Erreur',
        'Impossible de charger l\'abonnement',
        Icons.error,
      ),
    );
  }

  Widget _buildSettingsItem(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Erreur de chargement',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Impossible de charger les informations du profil',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.go('/login'),
            child: const Text('Se connecter'),
          ),
        ],
      ),
    );
  }
}