import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/language_provider.dart';

class TestPediatreWidget extends ConsumerWidget {
  const TestPediatreWidget({super.key});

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
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.medical_services,
                color: Colors.blue[600],
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isArabic ? 'أدوات الطبيب' : 'Outils Pédiatre',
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
              ? 'فحص الطلبات المرسلة من المرضى'
              : 'Vérifier les demandes envoyées par les patients',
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
                onPressed: () => _checkAttributions(ref, currentUser.id, isArabic),
                icon: const Icon(Icons.search, size: 16),
                label: Text(isArabic ? 'فحص الطلبات' : 'Vérifier Demandes'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _createTestAttribution(ref, currentUser.id, isArabic),
                icon: const Icon(Icons.add, size: 16),
                label: Text(isArabic ? 'إنشاء طلب تجريبي' : 'Créer Demande Test'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _checkAttributions(WidgetRef ref, String pediatreId, bool isArabic) async {
    try {
      final firestore = FirebaseFirestore.instance;
      
      // Vérifier toutes les attributions pour ce pédiatre
      final allAttributions = await firestore
          .collection('attributions')
          .where('pediatreId', isEqualTo: pediatreId)
          .get();
      
      print('📊 Toutes les attributions pour pédiatre $pediatreId: ${allAttributions.docs.length}');
      for (var doc in allAttributions.docs) {
        final data = doc.data();
        print('  - ${doc.id}: ${data['status']} - ${data['mamanName']}');
      }
      
      // Vérifier les demandes en attente
      final pendingAttributions = allAttributions.docs
          .where((doc) => doc.data()['status'] == 'pending')
          .toList();
      
      print('⏳ Demandes en attente: ${pendingAttributions.length}');
      for (var doc in pendingAttributions) {
        final data = doc.data();
        print('  - ${doc.id}: ${data['mamanName']} - ${data['message']}');
      }
      
    } catch (e) {
      print('❌ Erreur lors de la vérification: $e');
    }
  }

  void _createTestAttribution(WidgetRef ref, String pediatreId, bool isArabic) async {
    try {
      final firestore = FirebaseFirestore.instance;
      
      // Créer une attribution de test pour ce pédiatre
      await firestore.collection('attributions').add({
        'mamanId': 'test-maman-${DateTime.now().millisecondsSinceEpoch}',
        'mamanName': 'Test Maman ${DateTime.now().millisecondsSinceEpoch}',
        'mamanEmail': 'test${DateTime.now().millisecondsSinceEpoch}@maman.com',
        'pediatreId': pediatreId,
        'pediatreName': 'Dr. Test Pédiatre',
        'pediatreEmail': 'test@pediatre.com',
        'status': 'pending',
        'createdAt': Timestamp.now(),
        'message': isArabic 
          ? 'طلب تجريبي للطبيب ${pediatreId}'
          : 'Demande de test pour le pédiatre ${pediatreId}',
      });

      if (isArabic) {
        print('✅ تم إنشاء طلب تجريبي للطبيب');
      } else {
        print('✅ Demande de test créée pour le pédiatre');
      }
    } catch (e) {
      print('❌ Erreur: $e');
    }
  }
}
