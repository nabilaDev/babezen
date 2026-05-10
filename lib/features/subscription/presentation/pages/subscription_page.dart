import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/subscription_provider.dart';
import '../widgets/plan_card.dart';

class SubscriptionPage extends ConsumerWidget {
  const SubscriptionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSubscription = ref.watch(currentSubscriptionProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Abonnements'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              // TODO: Implémenter les informations sur les abonnements
            },
          ),
        ],
      ),
      body: currentSubscription.when(
        data: (subscription) {
          if (subscription != null) {
            return _buildCurrentSubscription(context, subscription);
          }
          
          return _buildPlansList(context);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => _buildErrorState(context),
      ),
    );
  }

  Widget _buildCurrentSubscription(BuildContext context, subscription) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.star,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Abonnement actif',
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Plan ${subscription.durationText}',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Détails de l'abonnement
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Détails de l\'abonnement',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  _buildDetailRow(
                    context,
                    'Prix',
                    subscription.formattedPrice,
                    Icons.attach_money,
                    Colors.green,
                  ),
                  const SizedBox(height: 12),
                  
                  _buildDetailRow(
                    context,
                    'Début',
                    '${subscription.startDate.day}/${subscription.startDate.month}/${subscription.startDate.year}',
                    Icons.calendar_today,
                    Colors.blue,
                  ),
                  const SizedBox(height: 12),
                  
                  _buildDetailRow(
                    context,
                    'Fin',
                    '${subscription.endDate.day}/${subscription.endDate.month}/${subscription.endDate.year}',
                    Icons.event,
                    Colors.orange,
                  ),
                  const SizedBox(height: 12),
                  
                  _buildDetailRow(
                    context,
                    'Jours restants',
                    '${subscription.daysRemaining} jours',
                    Icons.timer,
                    Colors.purple,
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Actions
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  // TODO: Implémenter le renouvellement
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Renouveler l\'abonnement'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  // TODO: Implémenter l'annulation
                },
                icon: const Icon(Icons.cancel),
                label: const Text('Annuler l\'abonnement'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlansList(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tête
          const Text(
            'Choisissez votre plan',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Débloquez toutes les fonctionnalités premium pour une expérience complète',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Plans
          const PlanCard(
            title: 'Gratuit',
            price: '0 TND',
            duration: 'À vie',
            features: [
              '1 profil bébé',
              'Menus basiques',
              'Chatbot limité',
              'Support communautaire',
            ],
            isRecommended: false,
            isCurrent: true,
          ),
          
          const SizedBox(height: 16),
          
          const PlanCard(
            title: 'Premium Mensuel',
            price: '15 TND',
            duration: 'Par mois',
            features: [
              'Profils bébé illimités',
              'Menus IA personnalisés',
              'Chat avec pédiatres',
              'Assistant nutritionnel avancé',
              'Notifications intelligentes',
              'Support prioritaire',
            ],
            isRecommended: true,
            isCurrent: false,
          ),
          
          const SizedBox(height: 16),
          
          const PlanCard(
            title: 'Premium Annuel',
            price: '150 TND',
            duration: 'Par an',
            features: [
              'Tout du plan mensuel',
              'Économisez 30%',
              'Rapports nutritionnels',
              'Accès aux webinaires',
              'Support 24/7',
            ],
            isRecommended: false,
            isCurrent: false,
          ),
          
          const SizedBox(height: 32),
          
          // Informations supplémentaires
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pourquoi passer au premium ?',
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  _buildBenefitItem(
                    context,
                    'Menus personnalisés',
                    'Recevez des menus adaptés à l\'âge et aux préférences de votre bébé',
                    Icons.restaurant_menu,
                  ),
                  const SizedBox(height: 12),
                  
                  _buildBenefitItem(
                    context,
                    'Conseils de pédiatres',
                    'Posez vos questions directement à des professionnels de santé',
                    Icons.medical_services,
                  ),
                  const SizedBox(height: 12),
                  
                  _buildBenefitItem(
                    context,
                    'Assistant IA avancé',
                    'Obtenez des réponses instantanées à vos questions nutritionnelles',
                    Icons.smart_toy,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Inter',
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildBenefitItem(
    BuildContext context,
    String title,
    String description,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.red.shade400,
            ),
            const SizedBox(height: 24),
            const Text(
              'Erreur de chargement',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Impossible de charger les informations d\'abonnement.',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                // TODO: Implémenter le rechargement
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}