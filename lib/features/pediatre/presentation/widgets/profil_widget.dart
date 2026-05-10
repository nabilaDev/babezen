import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../features/auth/domain/models/user_model.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../auth/data/repositories/pediatre_repository_impl.dart';
import 'package:flutter/foundation.dart';

class ProfilWidget extends ConsumerStatefulWidget {
  final UserModel currentUser;
  
  const ProfilWidget({
    super.key,
    required this.currentUser,
  });
  
  @override
  ConsumerState<ProfilWidget> createState() => _ProfilWidgetState();
}

class _ProfilWidgetState extends ConsumerState<ProfilWidget> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _specialityController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  
  bool _isEditing = false;
  bool _isSaving = false;
  final PediatreRepositoryImpl _repository = PediatreRepositoryImpl();
  
  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }
  
  @override
  void dispose() {
    _phoneController.dispose();
    _addressController.dispose();
    _specialityController.dispose();
    _experienceController.dispose();
    super.dispose();
  }
  
  void _loadProfileData() {
    _phoneController.text = widget.currentUser.phone ?? '';
    _addressController.text = widget.currentUser.address ?? '';
    _specialityController.text = widget.currentUser.speciality ?? '';
    _experienceController.text = widget.currentUser.experience ?? '';
  }

  Future<void> _saveProfile() async {
    setState(() {
      _isSaving = true;
    });
    
    try {
      final isArabic = ref.read(languageProvider) == 'ar';
      
      final updatedUser = await _repository.updateProfile(
        userId: widget.currentUser.id,
        phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        address: _addressController.text.trim().isEmpty ? null : _addressController.text.trim(),
        speciality: _specialityController.text.trim().isEmpty ? null : _specialityController.text.trim(),
        experience: _experienceController.text.trim().isEmpty ? null : _experienceController.text.trim(),
      );
      
      if (updatedUser != null) {
        // Mettre à jour le provider avec les nouvelles données
        ref.read(currentUserProvider.notifier).state = updatedUser;
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isArabic ? 'تم حفظ الملف الشخصي بنجاح' : 'Profil sauvegardé avec succès',
              ),
              backgroundColor: const Color(0xFF10B981),
            ),
          );
        }
        
        setState(() {
          _isEditing = false;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Erreur lors de la sauvegarde: $e');
      }
      
      final isArabic = ref.read(languageProvider) == 'ar';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic 
                ? 'خطأ في حفظ الملف الشخصي: $e'
                : 'Erreur lors de la sauvegarde: $e',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }
  
  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(languageProvider) == 'ar';
    final currentUser = ref.watch(currentUserProvider) ?? widget.currentUser;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(24),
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
              children: [
                // Photo de profil
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFF42A5F5).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(50),
                    border: Border.all(
                      color: const Color(0xFF42A5F5).withOpacity(0.3),
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.person,
                    size: 50,
                    color: Color(0xFF42A5F5),
                  ),
                ),
                const SizedBox(height: 16),
                
                Text(
                  'Dr. ${currentUser.name}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pédiatre • ${currentUser.experience ?? 'N/A'} ${isArabic ? 'سنة' : 'ans'} ${isArabic ? 'من الخبرة' : 'd\'expérience'}',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'En ligne',
                    style: TextStyle(
                      color: Color(0xFF10B981),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Informations personnelles
          _buildInfoSection(isArabic),
          
          const SizedBox(height: 24),
          
          // Informations professionnelles
          _buildProfessionalSection(isArabic),
        ],
      ),
    );
  }

  Widget _buildInfoSection(bool isArabic) {
    final currentUser = ref.watch(currentUserProvider) ?? widget.currentUser;
    
    return Container(
      padding: const EdgeInsets.all(24),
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
          Row(
            children: [
              Text(
                isArabic ? 'المعلومات الشخصية' : 'Informations Personnelles',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const Spacer(),
              if (!_isEditing)
                IconButton(
                  onPressed: () {
                    setState(() {
                      _isEditing = true;
                    });
                  },
                  icon: const Icon(Icons.edit, color: Color(0xFF42A5F5)),
                  tooltip: isArabic ? 'تعديل' : 'Modifier',
                )
              else
                Row(
                  children: [
                    if (_isSaving)
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    else ...[
                      IconButton(
                        onPressed: _saveProfile,
                        icon: const Icon(Icons.check, color: Color(0xFF10B981)),
                        tooltip: isArabic ? 'حفظ' : 'Sauvegarder',
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _isEditing = false;
                            _loadProfileData(); // Restaurer les valeurs originales
                          });
                        },
                        icon: const Icon(Icons.close, color: Colors.red),
                        tooltip: isArabic ? 'إلغاء' : 'Annuler',
                      ),
                    ],
                  ],
                ),
            ],
          ),
          const SizedBox(height: 20),
          
          _buildInfoField(
            isArabic ? 'البريد الإلكتروني' : 'Email',
            currentUser.email,
            Icons.email,
            null,
            false, // Email non modifiable
          ),
          _buildInfoField(
            isArabic ? 'الهاتف' : 'Téléphone',
            _isEditing ? null : (currentUser.phone ?? (isArabic ? 'غير محدد' : 'Non renseigné')),
            Icons.phone,
            _phoneController,
            _isEditing,
          ),
          _buildInfoField(
            isArabic ? 'العنوان' : 'Adresse',
            _isEditing ? null : (currentUser.address ?? (isArabic ? 'غير محدد' : 'Non renseignée')),
            Icons.location_on,
            _addressController,
            _isEditing,
          ),
          _buildInfoField(
            isArabic ? 'التخصص' : 'Spécialité',
            _isEditing ? null : (currentUser.speciality ?? (isArabic ? 'طب الأطفال العام' : 'Pédiatrie générale')),
            Icons.medical_services,
            _specialityController,
            _isEditing,
          ),
        ],
      ),
    );
  }

  Widget _buildProfessionalSection(bool isArabic) {
    final currentUser = ref.watch(currentUserProvider) ?? widget.currentUser;
    
    return Container(
      padding: const EdgeInsets.all(24),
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
          Text(
            isArabic ? 'المعلومات المهنية' : 'Informations Professionnelles',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 20),
          
          _buildInfoField(
            isArabic ? 'الكابينة' : 'Cabinet',
            isArabic ? 'غير محدد' : 'Non renseigné',
            Icons.local_hospital,
            null,
            false,
          ),
          _buildInfoField(
            isArabic ? 'الخبرة' : 'Expérience',
            _isEditing ? null : '${currentUser.experience ?? 'N/A'} ${isArabic ? 'سنة' : 'ans'}',
            Icons.work,
            _experienceController,
            _isEditing,
          ),
          _buildInfoField(
            isArabic ? 'الشهادات' : 'Diplômes',
            isArabic ? 'غير محدد' : 'Non renseignés',
            Icons.school,
            null,
            false,
          ),
          _buildInfoField(
            isArabic ? 'اللغات' : 'Langues',
            isArabic ? 'غير محدد' : 'Non renseignées',
            Icons.language,
            null,
            false,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoField(
    String label,
    String? value,
    IconData icon,
    TextEditingController? controller,
    bool isEditable,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF42A5F5), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: isEditable && controller != null
                ? Column(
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
                      const SizedBox(height: 4),
                      TextField(
                        controller: controller,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1E293B),
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Color(0xFF42A5F5), width: 2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          isDense: true,
                        ),
                      ),
                    ],
                  )
                : Column(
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
                      const SizedBox(height: 4),
                      Text(
                        value ?? '',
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
