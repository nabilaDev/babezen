import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/message_provider.dart';
import '../providers/pediatre_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../widgets/pediatre_card.dart';

class MessagesPage extends ConsumerWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pediatres = ref.watch(pediatresProvider);
    final isArabic = ref.watch(languageProvider) == 'ar';
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          isArabic ? 'الرسائل' : 'Messages',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Color(0xFF3B82F6)),
            onPressed: () {
              // TODO: Implémenter la recherche
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_add, color: Color(0xFF10B981)),
            onPressed: () {
              context.go('/select-pediatre');
            },
          ),
        ],
      ),
      body: pediatres.when(
        data: (pediatresList) {
          if (pediatresList.isEmpty) {
            return _buildEmptyState(context);
          }
          
          return RefreshIndicator(
            onRefresh: () async {
              // TODO: Implémenter le rechargement
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: pediatresList.length,
              itemBuilder: (context, index) {
                final pediatre = pediatresList[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: PediatreCard(
                    pediatre: pediatre,
                    onTap: () => context.go('/parent-chat/${pediatre.id}?name=${Uri.encodeComponent(pediatre.name)}'),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => _buildErrorState(context),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    // Note: ref n'est pas disponible dans cette méthode statique
    // On utilise une valeur par défaut pour l'instant
    final isArabic = false;
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6).withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.medical_services,
                size: 64,
                color: Color(0xFF3B82F6),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              isArabic ? 'لا يوجد أطباء أطفال' : 'Aucun pédiatre',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isArabic 
                ? 'لم يتم تعيين طبيب أطفال لك بعد. اختر طبيباً من القائمة.'
                : 'Vous n\'avez pas encore de pédiatre assigné. Sélectionnez-en un dans la liste.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: ElevatedButton.icon(
                onPressed: () {
                  context.go('/select-pediatre');
                },
                icon: const Icon(Icons.person_add, color: Colors.white),
                label: Text(
                  isArabic ? 'اختيار طبيب أطفال' : 'Sélectionner un pédiatre',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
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
              'Impossible de charger la liste des pédiatres.',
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