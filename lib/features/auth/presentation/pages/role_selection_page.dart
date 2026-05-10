import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card.dart';
import '../../../../features/auth/domain/models/user_model.dart';

class RoleSelectionPage extends ConsumerStatefulWidget {
  const RoleSelectionPage({super.key});

  @override
  ConsumerState<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends ConsumerState<RoleSelectionPage> {
  UserRole? _selectedRole;
  bool _isLoading = false;

  Future<void> _handleRoleSelection() async {
    if (_selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner un rôle')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // TODO: Implémenter la logique de sélection de rôle
      await Future.delayed(const Duration(seconds: 2)); // Simulation
      
      if (mounted) {
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: const Text('Choisir votre rôle'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/register'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              
              // Titre
              const Text(
                'Comment souhaitez-vous utiliser l\'application ?',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Sélectionnez le rôle qui vous correspond le mieux',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 40),
              
              // Carte Maman
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedRole = UserRole.maman;
                  });
                },
                child: CustomCard(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _selectedRole == UserRole.maman
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey.shade300,
                        width: _selectedRole == UserRole.maman ? 2 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // Icône
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: _selectedRole == UserRole.maman
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(40),
                            ),
                            child: Icon(
                              Icons.family_restroom,
                              size: 40,
                              color: _selectedRole == UserRole.maman
                                  ? Colors.white
                                  : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Titre
                          Text(
                            'Maman',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: _selectedRole == UserRole.maman
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          // Description
                          const Text(
                            'Je suis une maman qui souhaite suivre la nutrition de mon bébé et recevoir des conseils personnalisés.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          
                          // Fonctionnalités
                          const Column(
                            children: [
                              _FeatureItem(
                                icon: Icons.child_care,
                                text: 'Profils bébé personnalisés',
                              ),
                              _FeatureItem(
                                icon: Icons.restaurant_menu,
                                text: 'Menus générés par IA',
                              ),
                              _FeatureItem(
                                icon: Icons.chat,
                                text: 'Chat avec pédiatres',
                              ),
                              _FeatureItem(
                                icon: Icons.smart_toy,
                                text: 'Assistant nutritionnel',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Carte Pédiatre
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedRole = UserRole.pediatre;
                  });
                },
                child: CustomCard(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _selectedRole == UserRole.pediatre
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey.shade300,
                        width: _selectedRole == UserRole.pediatre ? 2 : 1,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // Icône
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: _selectedRole == UserRole.pediatre
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(40),
                            ),
                            child: Icon(
                              Icons.medical_services,
                              size: 40,
                              color: _selectedRole == UserRole.pediatre
                                  ? Colors.white
                                  : Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          
                          // Titre
                          Text(
                            'Pédiatre',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: _selectedRole == UserRole.pediatre
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          // Description
                          const Text(
                            'Je suis un pédiatre qui souhaite accompagner les parents et suivre mes patients.',
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          
                          // Fonctionnalités
                          const Column(
                            children: [
                              _FeatureItem(
                                icon: Icons.people,
                                text: 'Suivi des patients',
                              ),
                              _FeatureItem(
                                icon: Icons.message,
                                text: 'Messagerie avec parents',
                              ),
                              _FeatureItem(
                                icon: Icons.analytics,
                                text: 'Statistiques et rapports',
                              ),
                              _FeatureItem(
                                icon: Icons.attach_money,
                                text: 'Commission sur abonnements',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Bouton de confirmation
              CustomButton(
                text: 'Continuer',
                onPressed: _isLoading ? null : _handleRoleSelection,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;
  
  const _FeatureItem({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: Colors.grey.shade600,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}