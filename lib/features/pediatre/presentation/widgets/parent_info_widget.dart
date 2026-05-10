import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/providers/language_provider.dart';
import '../../../auth/domain/models/user_model.dart';
import '../../../baby/domain/models/baby_model.dart';

// Provider pour charger les données complètes du parent
final parentDataProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, parentId) async {
  final firestore = FirebaseFirestore.instance;
  
  // Charger les données du parent
  final userDoc = await firestore.collection('users').doc(parentId).get();
  UserModel? user;
  if (userDoc.exists) {
    final data = userDoc.data()!;
    data['id'] = userDoc.id;
    user = UserModel.fromFirestore(data);
  }
  
  // Charger les données du bébé (s'il y en a)
  final babiesSnapshot = await firestore
      .collection('babies')
      .where('parentId', isEqualTo: parentId)
      .limit(1)
      .get();
  
  BabyModel? baby;
  if (babiesSnapshot.docs.isNotEmpty) {
    final babyData = babiesSnapshot.docs.first.data();
    babyData['id'] = babiesSnapshot.docs.first.id;
    baby = BabyModel.fromFirestore(babyData);
  }
  
  return {
    'user': user,
    'baby': baby,
  };
});

class ParentInfoWidget extends ConsumerWidget {
  final String parentId;
  final String parentName;
  final String childName;
  final VoidCallback? onScheduleAppointment;
  final VoidCallback? onViewProfile;
  
  const ParentInfoWidget({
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
    
    // Charger les données réelles depuis Firestore
    final parentDataAsync = ref.watch(parentDataProvider(parentId));
    
    return parentDataAsync.when(
      loading: () => Center(
        child: Container(
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF42A5F5)),
                strokeWidth: 3,
              ),
              const SizedBox(height: 20),
              Text(
                isArabic ? 'جاري التحميل...' : 'Chargement...',
                style: const TextStyle(
                  fontSize: 16,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
      error: (error, stack) => Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 15,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: Color(0xFFEF4444),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                isArabic ? 'خطأ في تحميل البيانات' : 'Erreur de chargement',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isArabic 
                  ? 'الرجاء المحاولة مرة أخرى'
                  : 'Veuillez réessayer plus tard',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
      data: (parentData) {
        final user = parentData['user'] as UserModel?;
        final baby = parentData['baby'] as BabyModel?;
        
        // Utiliser les vraies données ou les valeurs par défaut
        final displayName = user?.name ?? parentName;
        final email = user?.email ?? '';
        final phone = user?.phone ?? '';
        final address = user?.address ?? '';
        final babyName = baby?.name ?? childName;
        final babyAge = baby?.ageInMonths ?? 0;
        final babyWeight = baby?.weight ?? 0.0;
        
        return Column(
          children: [
            // Header Card moderne
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF42A5F5), Color(0xFF1E88E5)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF42A5F5).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Avatar avec bordure blanche
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(50),
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          displayName.isNotEmpty ? displayName[0].toUpperCase() : 'P',
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF42A5F5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Nom du parent
                    Text(
                      displayName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    // Parent de...
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.child_care, color: Colors.white, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            isArabic ? 'والد $babyName' : 'Parent de $babyName',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Badge "En ligne"
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isArabic ? 'متصل الآن' : 'En ligne maintenant',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Informations de contact - Card moderne
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Titre de la section
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF42A5F5).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.contact_phone,
                            color: Color(0xFF42A5F5),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          isArabic ? 'معلومات الاتصال' : 'Informations de contact',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Items de contact
                    if (phone.isNotEmpty)
                      _buildModernInfoItem(
                        icon: Icons.phone_rounded,
                        iconColor: const Color(0xFF10B981),
                        label: isArabic ? 'الهاتف' : 'Téléphone',
                        value: phone,
                      ),
                    if (phone.isNotEmpty && (email.isNotEmpty || address.isNotEmpty))
                      const SizedBox(height: 12),
                    if (email.isNotEmpty)
                      _buildModernInfoItem(
                        icon: Icons.email_rounded,
                        iconColor: const Color(0xFFEF4444),
                        label: isArabic ? 'البريد الإلكتروني' : 'Email',
                        value: email,
                      ),
                    if (email.isNotEmpty && address.isNotEmpty)
                      const SizedBox(height: 12),
                    if (address.isNotEmpty)
                      _buildModernInfoItem(
                        icon: Icons.location_on_rounded,
                        iconColor: const Color(0xFFF59E0B),
                        label: isArabic ? 'العنوان' : 'Adresse',
                        value: address,
                      ),
                    if (phone.isEmpty && email.isEmpty && address.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Icon(
                                Icons.info_outline,
                                size: 48,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                isArabic 
                                  ? 'لا توجد معلومات اتصال متاحة'
                                  : 'Aucune information de contact disponible',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  fontStyle: FontStyle.italic,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Informations de l'enfant - Card moderne
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Titre de la section
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF8B5CF6).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.child_care,
                            color: Color(0xFF8B5CF6),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          isArabic ? 'معلومات الطفل' : 'Informations de l\'enfant',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Items de l'enfant
                    _buildModernInfoItem(
                      icon: Icons.person_rounded,
                      iconColor: const Color(0xFF8B5CF6),
                      label: isArabic ? 'الاسم' : 'Nom',
                      value: babyName,
                    ),
                    if (babyAge > 0) ...[
                      const SizedBox(height: 12),
                      _buildModernInfoItem(
                        icon: Icons.cake_rounded,
                        iconColor: const Color(0xFFEC4899),
                        label: isArabic ? 'العمر' : 'Âge',
                        value: isArabic 
                          ? '$babyAge ${babyAge > 12 ? "شهرًا" : "أشهر"}'
                          : '$babyAge mois',
                      ),
                    ],
                    if (babyWeight > 0) ...[
                      const SizedBox(height: 12),
                      _buildModernInfoItem(
                        icon: Icons.monitor_weight_rounded,
                        iconColor: const Color(0xFF06B6D4),
                        label: isArabic ? 'الوزن' : 'Poids',
                        value: '${babyWeight.toStringAsFixed(1)} kg',
                      ),
                    ],
                    if (baby?.allergies.isNotEmpty ?? false) ...[
                      const SizedBox(height: 12),
                      _buildModernInfoItem(
                        icon: Icons.warning_rounded,
                        iconColor: const Color(0xFFF59E0B),
                        label: isArabic ? 'الحساسية' : 'Allergies',
                        value: baby!.allergies.join(', '),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Actions rapides - Boutons modernes
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onScheduleAppointment,
                    icon: const Icon(Icons.calendar_today_rounded, size: 20),
                    label: Text(
                      isArabic ? 'حجز موعد' : 'Planifier RDV',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF42A5F5),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                      shadowColor: const Color(0xFF42A5F5).withOpacity(0.4),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onViewProfile,
                    icon: const Icon(Icons.message_rounded, size: 20),
                    label: Text(
                      isArabic ? 'إرسال رسالة' : 'Message',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                      shadowColor: const Color(0xFF10B981).withOpacity(0.4),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  // Nouvelle méthode pour les items modernes
  Widget _buildModernInfoItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xFF42A5F5), size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF64748B), size: 16),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
