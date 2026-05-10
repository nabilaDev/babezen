import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/providers/language_provider.dart';
import '../../../auth/domain/models/user_model.dart';

// Provider pour charger les données du parent
final compactParentDataProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, parentId) async {
  final firestore = FirebaseFirestore.instance;
  
  // Charger les données du parent
  final userDoc = await firestore.collection('users').doc(parentId).get();
  UserModel? user;
  if (userDoc.exists) {
    final data = userDoc.data()!;
    data['id'] = userDoc.id;
    user = UserModel.fromFirestore(data);
  }
  
  // Charger le prochain RDV (si une collection appointments existe)
  // Pour l'instant, on retourne null car cette fonctionnalité n'est peut-être pas encore implémentée
  DateTime? nextAppointment;
  String? nextAppointmentId;
  
  // TODO: Implémenter la récupération des rendez-vous depuis la collection appropriée
  // Exemple: final appointmentsSnapshot = await firestore.collection('appointments')...
  
  return {
    'user': user,
    'nextAppointment': nextAppointment,
    'nextAppointmentId': nextAppointmentId,
  };
});

class CompactParentInfo extends ConsumerWidget {
  final String parentId;
  final String parentName;
  final String childName;
  final VoidCallback? onScheduleAppointment;
  final VoidCallback? onViewProfile;
  
  const CompactParentInfo({
    super.key,
    required this.parentId,
    required this.parentName,
    required this.childName,
    this.onScheduleAppointment,
    this.onViewProfile,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    
    // Charger les données réelles du parent
    final parentDataAsync = ref.watch(compactParentDataProvider(parentId));
    
    return parentDataAsync.when(
      loading: () => Container(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Container(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          isArabic ? 'خطأ في تحميل البيانات' : 'Erreur de chargement',
          style: const TextStyle(color: Colors.red),
        ),
      ),
      data: (parentData) {
        final user = parentData['user'] as UserModel?;
        final nextAppointment = parentData['nextAppointment'] as DateTime?;
        
        final phone = user?.phone ?? '';
        final email = user?.email ?? '';
        
        return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header compact
          Row(
            children: [
              // Avatar
              Container(
                width: isMobile ? 40 : 50,
                height: isMobile ? 40 : 50,
                decoration: BoxDecoration(
                  color: const Color(0xFF42A5F5).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(isMobile ? 20 : 25),
                  border: Border.all(
                    color: const Color(0xFF42A5F5).withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Text(
                    parentName[0],
                    style: TextStyle(
                      fontSize: isMobile ? 16 : 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF42A5F5),
                    ),
                  ),
                ),
              ),
              
              SizedBox(width: isMobile ? 12 : 16),
              
              // Infos principales
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      parentName,
                      style: TextStyle(
                        fontSize: isMobile ? 14 : 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Parent de $childName',
                      style: TextStyle(
                        fontSize: isMobile ? 12 : 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B981),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isArabic ? 'متصل' : 'En ligne',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF10B981),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Actions rapides
              Row(
                children: [
                  IconButton(
                    onPressed: onScheduleAppointment,
                    icon: const Icon(Icons.calendar_today, size: 18),
                    color: const Color(0xFF42A5F5),
                    tooltip: isArabic ? 'حجز موعد' : 'Planifier RDV',
                  ),
                  IconButton(
                    onPressed: onViewProfile,
                    icon: const Icon(Icons.person, size: 18),
                    color: const Color(0xFF10B981),
                    tooltip: isArabic ? 'الملف الشخصي' : 'Voir profil',
                  ),
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Informations de contact compactes
          if (phone.isNotEmpty || email.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  if (phone.isNotEmpty)
                    Expanded(
                      child: _buildContactItem(
                        icon: Icons.phone,
                        label: isArabic ? 'الهاتف' : 'Téléphone',
                        value: phone,
                        isMobile: isMobile,
                      ),
                    ),
                  if (phone.isNotEmpty && email.isNotEmpty && !isMobile) ...[
                    const SizedBox(width: 16),
                  ],
                  if (email.isNotEmpty && !isMobile)
                    Expanded(
                      child: _buildContactItem(
                        icon: Icons.email,
                        label: isArabic ? 'البريد' : 'Email',
                        value: email,
                        isMobile: isMobile,
                      ),
                    ),
                  if (phone.isEmpty && email.isEmpty)
                    Expanded(
                      child: Text(
                        isArabic ? 'لا توجد معلومات اتصال' : 'Aucune information de contact',
                        style: TextStyle(
                          fontSize: isMobile ? 11 : 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          
          if (phone.isNotEmpty || email.isNotEmpty)
            const SizedBox(height: 12),
          
          // Prochain RDV
          if (nextAppointment != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF42A5F5).withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF42A5F5).withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    color: const Color(0xFF42A5F5),
                    size: isMobile ? 16 : 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isArabic ? 'الموعد القادم' : 'Prochain RDV',
                          style: TextStyle(
                            fontSize: isMobile ? 12 : 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF42A5F5),
                          ),
                        ),
                        Text(
                          _formatAppointmentDate(nextAppointment, isArabic),
                          style: TextStyle(
                            fontSize: isMobile ? 11 : 12,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onScheduleAppointment,
                    icon: const Icon(Icons.edit, color: Color(0xFF42A5F5), size: 16),
                    tooltip: isArabic ? 'تعديل الموعد' : 'Modifier le RDV',
                  ),
                ],
              ),
            ),
        ],
      ),
    );
      },
    );
  }
  
  String _formatAppointmentDate(DateTime date, bool isArabic) {
    final day = date.day;
    final month = date.month;
    final year = date.year;
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    
    final monthNames = isArabic 
      ? ['', 'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر']
      : ['', 'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin', 'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'];
    
    return isArabic
      ? '$day ${monthNames[month]} $year à $hour:$minute'
      : '$day ${monthNames[month]} $year à $hour:$minute';
  }

  Widget _buildContactItem({
    required IconData icon,
    required String label,
    required String value,
    required bool isMobile,
  }) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF64748B), size: isMobile ? 14 : 16),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isMobile ? 10 : 11,
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: isMobile ? 11 : 12,
                  color: const Color(0xFF1E293B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
