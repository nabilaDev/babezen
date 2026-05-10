import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card.dart';
import '../../../../core/providers/baby_provider.dart';

class BabyProfilePage extends ConsumerWidget {
  final String babyId;
  
  const BabyProfilePage({
    super.key,
    required this.babyId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final babies = ref.watch(babiesProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil bébé'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Implémenter l'édition du profil
            },
          ),
        ],
      ),
      body: babies.when(
        data: (babiesList) {
          final baby = babiesList.firstWhere(
            (b) => b.id == babyId,
            orElse: () => throw Exception('Bébé non trouvé'),
          );
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // En-tête du profil
                _buildProfileHeader(context, baby),
                const SizedBox(height: 24),
                
                // Informations générales
                _buildGeneralInfo(context, baby),
                const SizedBox(height: 24),
                
                // Allergies
                if (baby.allergies.isNotEmpty) ...[
                  _buildAllergiesSection(context, baby),
                  const SizedBox(height: 24),
                ],
                
                // Actions
                _buildActionsSection(context, baby),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => _buildErrorState(context),
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, baby) {
    return CustomCard(
      child: Column(
        children: [
          // Avatar
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Icon(
              Icons.child_care,
              size: 50,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          
          // Nom
          Text(
            baby.name,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          
          // Âge et poids
          Text(
            '${baby.ageInMonths} mois • ${baby.weight} kg',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGeneralInfo(BuildContext context, baby) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informations générales',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          // Grille d'informations
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  context,
                  'Âge',
                  '${baby.ageInMonths} mois',
                  Icons.cake,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInfoItem(
                  context,
                  'Poids',
                  '${baby.weight} kg',
                  Icons.monitor_weight,
                  Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  context,
                  'Date de naissance',
                  '${baby.birthDate.day}/${baby.birthDate.month}/${baby.birthDate.year}',
                  Icons.calendar_today,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInfoItem(
                  context,
                  'Profil créé',
                  '${baby.createdAt.day}/${baby.createdAt.month}/${baby.createdAt.year}',
                  Icons.person_add,
                  Colors.purple,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAllergiesSection(BuildContext context, baby) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning,
                color: Colors.red.shade600,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Allergies connues',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Liste des allergies
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: baby.allergies.map<Widget>((allergy) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  allergy,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.red.shade700,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsSection(BuildContext context, baby) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Actions',
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          // Boutons d'action
          CustomButton(
            text: 'Générer un menu',
            onPressed: () {
              // TODO: Implémenter la génération de menu
            },
            icon: Icons.auto_awesome,
          ),
          const SizedBox(height: 12),
          
          OutlinedButton.icon(
            onPressed: () {
              // TODO: Implémenter l'édition du profil
            },
            icon: const Icon(Icons.edit),
            label: const Text('Modifier le profil'),
          ),
          const SizedBox(height: 12),
          
          OutlinedButton.icon(
            onPressed: () {
              // TODO: Implémenter la suppression du profil
            },
            icon: const Icon(Icons.delete),
            label: const Text('Supprimer le profil'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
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
      ),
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
              'Impossible de charger le profil du bébé.',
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