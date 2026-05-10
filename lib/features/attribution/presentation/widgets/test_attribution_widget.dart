import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../providers/attribution_provider.dart';

class TestAttributionWidget extends ConsumerWidget {
  const TestAttributionWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    final currentUser = ref.watch(currentUserProvider);

    if (currentUser == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.bug_report,
                color: Colors.orange[600],
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isArabic ? 'أدوات الاختبار' : 'Outils de Test',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isArabic 
              ? 'إنشاء بيانات تجريبية للاختبار'
              : 'Créer des données de test pour le débogage',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ElevatedButton.icon(
                onPressed: () => _createTestAttribution(ref, currentUser.id, isArabic),
                icon: const Icon(Icons.add, size: 16),
                label: Text(isArabic ? 'إنشاء طلب' : 'Créer Demande'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _createTestPediatre(ref, isArabic),
                icon: const Icon(Icons.person_add, size: 16),
                label: Text(isArabic ? 'إنشاء طبيب' : 'Créer Pédiatre'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _checkFirebaseData(ref, currentUser.id, isArabic),
                icon: const Icon(Icons.search, size: 16),
                label: Text(isArabic ? 'فحص البيانات' : 'Vérifier Données'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _createTestAttribution(WidgetRef ref, String mamanId, bool isArabic) async {
    try {
      final actions = ref.read(attributionActionsProvider);
      
      await actions.createAttributionRequest(
        mamanId: mamanId,
        mamanName: 'Test Maman',
        mamanEmail: 'test@maman.com',
        babyId: 'test-baby-1',
        babyName: isArabic ? 'محمد' : 'Mohamed',
        pediatreId: 'test-pediatre-1',
        pediatreName: 'Dr. Test Pédiatre',
        pediatreEmail: 'test@pediatre.com',
        message: isArabic 
          ? 'طلب تجريبي للطفل محمد'
          : 'Demande de test pour l\'enfant Mohamed',
      );

      if (isArabic) {
        print('✅ تم إنشاء طلب تجريبي للطفل محمد');
      } else {
        print('✅ Demande de test créée pour l\'enfant Mohamed');
      }
    } catch (e) {
      print('❌ Erreur: $e');
    }
  }

  void _createTestPediatre(WidgetRef ref, bool isArabic) async {
    try {
      // Créer un pédiatre de test dans la collection users
      final firestore = FirebaseFirestore.instance;
      
      await firestore.collection('users').doc('test-pediatre-1').set({
        'id': 'test-pediatre-1',
        'name': 'Dr. Test Pédiatre',
        'email': 'test@pediatre.com',
        'role': 'pediatre',
        'createdAt': DateTime.now().toIso8601String(),
        'subscription': 'premium',
      });

      if (isArabic) {
        print('✅ تم إنشاء طبيب تجريبي');
      } else {
        print('✅ Pédiatre de test créé');
      }
    } catch (e) {
      print('❌ Erreur: $e');
    }
  }

  void _checkFirebaseData(WidgetRef ref, String mamanId, bool isArabic) async {
    try {
      final firestore = FirebaseFirestore.instance;
      
      // Vérifier les attributions
      final attributionsSnapshot = await firestore
          .collection('attributions')
          .where('mamanId', isEqualTo: mamanId)
          .get();
      
      print('📊 Attributions trouvées: ${attributionsSnapshot.docs.length}');
      for (var doc in attributionsSnapshot.docs) {
        print('  - ${doc.id}: ${doc.data()}');
      }
      
      // Vérifier les pédiatres
      final pediatresSnapshot = await firestore
          .collection('users')
          .where('role', isEqualTo: 'pediatre')
          .get();
      
      print('👨‍⚕️ Pédiatres trouvés: ${pediatresSnapshot.docs.length}');
      for (var doc in pediatresSnapshot.docs) {
        print('  - ${doc.id}: ${doc.data()}');
      }
      
    } catch (e) {
      print('❌ Erreur lors de la vérification: $e');
    }
  }
}
