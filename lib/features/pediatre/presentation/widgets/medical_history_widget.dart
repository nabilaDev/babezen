import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/language_provider.dart';

class MedicalHistoryWidget extends ConsumerWidget {
  final String childName;
  
  const MedicalHistoryWidget({
    super.key,
    required this.childName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
          // Header
          Row(
            children: [
              Icon(
                Icons.medical_information,
                color: const Color(0xFF42A5F5),
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                isArabic ? 'التاريخ الطبي لـ $childName' : 'Historique médical de $childName',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Informations générales
          _buildInfoCard(
            title: isArabic ? 'المعلومات العامة' : 'Informations générales',
            icon: Icons.info,
            children: [
              _buildInfoRow(
                isArabic ? 'تاريخ الميلاد' : 'Date de naissance',
                '15 Mars 2018',
              ),
              _buildInfoRow(
                isArabic ? 'العمر' : 'Âge',
                '6 ans',
              ),
              _buildInfoRow(
                isArabic ? 'الوزن الحالي' : 'Poids actuel',
                '22 kg',
              ),
              _buildInfoRow(
                isArabic ? 'الطول الحالي' : 'Taille actuelle',
                '115 cm',
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Allergies
          _buildInfoCard(
            title: isArabic ? 'الحساسيات' : 'Allergies',
            icon: Icons.warning,
            children: [
              _buildAllergyItem(
                isArabic ? 'حساسية من الفول السوداني' : 'Allergie aux arachides',
                isArabic ? 'حساسية شديدة' : 'Sévère',
                const Color(0xFFEF4444),
              ),
              _buildAllergyItem(
                isArabic ? 'حساسية من اللاكتوز' : 'Intolérance au lactose',
                isArabic ? 'خفيفة' : 'Légère',
                const Color(0xFFF59E0B),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Dernières consultations
          _buildInfoCard(
            title: isArabic ? 'آخر الاستشارات' : 'Dernières consultations',
            icon: Icons.history,
            children: [
              _buildConsultationItem(
                date: '15 Janvier 2024',
                reason: isArabic ? 'فحص دوري' : 'Examen de routine',
                diagnosis: isArabic ? 'صحة جيدة' : 'Bonne santé',
                doctor: 'Dr. Ahmed Mohamed',
              ),
              _buildConsultationItem(
                date: '10 Décembre 2023',
                reason: isArabic ? 'سعال مستمر' : 'Toux persistante',
                diagnosis: isArabic ? 'التهاب في الحلق' : 'Inflammation de la gorge',
                doctor: 'Dr. Ahmed Mohamed',
              ),
              _buildConsultationItem(
                date: '5 Novembre 2023',
                reason: isArabic ? 'حمى' : 'Fièvre',
                diagnosis: isArabic ? 'عدوى فيروسية' : 'Infection virale',
                doctor: 'Dr. Ahmed Mohamed',
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Vaccinations
          _buildInfoCard(
            title: isArabic ? 'التطعيمات' : 'Vaccinations',
            icon: Icons.vaccines,
            children: [
              _buildVaccinationItem(
                vaccine: isArabic ? 'لقاح الحصبة' : 'Vaccin ROR',
                date: '10 Janvier 2024',
                status: isArabic ? 'مكتمل' : 'Complété',
                color: const Color(0xFF10B981),
              ),
              _buildVaccinationItem(
                vaccine: isArabic ? 'لقاح الأنفلونزا' : 'Vaccin grippe',
                date: '15 Décembre 2023',
                status: isArabic ? 'مكتمل' : 'Complété',
                color: const Color(0xFF10B981),
              ),
              _buildVaccinationItem(
                vaccine: isArabic ? 'لقاح COVID-19' : 'Vaccin COVID-19',
                date: 'En attente',
                status: isArabic ? 'مجدول' : 'Programmé',
                color: const Color(0xFFF59E0B),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Actions
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Ajouter une consultation
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(isArabic ? 'إضافة استشارة' : 'Ajouter consultation'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF42A5F5),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    // TODO: Exporter le dossier
                  },
                  icon: const Icon(Icons.download, size: 18),
                  label: Text(isArabic ? 'تصدير الملف' : 'Exporter dossier'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF42A5F5),
                    side: const BorderSide(color: Color(0xFF42A5F5)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF42A5F5), size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF1E293B),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllergyItem(String name, String severity, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              name,
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              severity,
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsultationItem({
    required String date,
    required String reason,
    required String diagnosis,
    required String doctor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                date,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Terminé',
                  style: TextStyle(
                    fontSize: 10,
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            reason,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF1E293B),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            diagnosis,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            doctor,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVaccinationItem({
    required String vaccine,
    required String date,
    required String status,
    required Color color,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.vaccines, color: color, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vaccine,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              status,
              style: TextStyle(
                fontSize: 10,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
