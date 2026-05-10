import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/language_provider.dart';

class QuickResponsesWidget extends ConsumerWidget {
  final Function(String) onResponseSelected;
  
  const QuickResponsesWidget({
    super.key,
    required this.onResponseSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'الردود السريعة' : 'Réponses Rapides',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 12),
          
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _getQuickResponses(isArabic).map((response) {
              return InkWell(
                onTap: () => onResponseSelected(response),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF42A5F5).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF42A5F5).withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    response,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF42A5F5),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  List<String> _getQuickResponses(bool isArabic) {
    if (isArabic) {
      return [
        'شكراً لرسالتك',
        'سأراجع حالتك قريباً',
        'هل يمكنك إعطائي المزيد من التفاصيل؟',
        'يبدو أن طفلك يحتاج إلى فحص',
        'سأكون متاحاً غداً في الساعة 10:00',
        'هل يمكنك إرسال صورة؟',
        'هذا طبيعي، لا تقلقي',
        'يجب عليك زيارة الطوارئ',
      ];
    } else {
      return [
        'Merci pour votre message',
        'Je vais examiner votre cas bientôt',
        'Pouvez-vous me donner plus de détails ?',
        'Votre enfant semble avoir besoin d\'un examen',
        'Je serai disponible demain à 10h00',
        'Pouvez-vous envoyer une photo ?',
        'C\'est normal, ne vous inquiétez pas',
        'Vous devez vous rendre aux urgences',
      ];
    }
  }
}
