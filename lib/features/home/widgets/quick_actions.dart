import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Actions rapides',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Grille d'actions
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _buildActionCard(
                  context,
                  'Générer menu',
                  Icons.auto_awesome,
                  Colors.blue,
                  () {
                    // TODO: Implémenter la génération de menu
                  },
                ),
                _buildActionCard(
                  context,
                  'Ajouter bébé',
                  Icons.child_care,
                  Colors.pink,
                  () => context.go('/add-baby'),
                ),
                _buildActionCard(
                  context,
                  'Chat IA',
                  Icons.smart_toy,
                  Colors.purple,
                  () => context.go('/chatbot'),
                ),
                _buildActionCard(
                  context,
                  'Messages',
                  Icons.message,
                  Colors.green,
                  () => context.go('/messages'),
                ),
                _buildActionCard(
                  context,
                  'Historique',
                  Icons.history,
                  Colors.orange,
                  () => context.go('/history'),
                ),
                _buildActionCard(
                  context,
                  'Abonnement',
                  Icons.star,
                  Colors.amber,
                  () => context.go('/subscription'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: color,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}