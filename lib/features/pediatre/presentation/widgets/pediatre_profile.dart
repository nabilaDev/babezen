import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../auth/data/repositories/pediatre_repository_impl.dart';

class PediatreProfile extends ConsumerStatefulWidget {
  final bool isArabic;
  
  const PediatreProfile({
    super.key,
    required this.isArabic,
  });

  @override
  ConsumerState<PediatreProfile> createState() => _PediatreProfileState();
}

class _PediatreProfileState extends ConsumerState<PediatreProfile> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _specialtyController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _specialtyController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  void _loadProfileData() {
    // Données mockées
    _nameController.text = 'د. أحمد محمد';
    _emailController.text = 'ahmed.mohamed@pediatre.com';
    _phoneController.text = '+216 12 345 678';
    _specialtyController.text = 'طب الأطفال العام';
    _experienceController.text = '15 سنة';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header avec photo de profil
          _buildProfileHeader(),
          
          const SizedBox(height: 20),
          
          // Informations personnelles
          _buildPersonalInfo(),
          
          const SizedBox(height: 20),
          
          // Statistiques
          _buildStatistics(),
          
          const SizedBox(height: 20),
          
          // Paramètres
          _buildSettings(),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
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
        children: [
          // Photo de profil
          Stack(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFF42A5F5).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(60),
                  border: Border.all(
                    color: const Color(0xFF42A5F5).withOpacity(0.3),
                    width: 3,
                  ),
                ),
                child: const Icon(
                  Icons.medical_services,
                  size: 60,
                  color: Color(0xFF42A5F5),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFF42A5F5),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Nom et titre
          Text(
            'د. أحمد محمد',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'طبيب أطفال',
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFF10B981),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  widget.isArabic ? 'متصل' : 'En ligne',
                  style: const TextStyle(
                    color: Color(0xFF10B981),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfo() {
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B5CF6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.person,
                  color: Color(0xFF8B5CF6),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.isArabic ? 'المعلومات الشخصية' : 'Informations Personnelles',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () {
                  setState(() {
                    _isEditing = !_isEditing;
                  });
                },
                icon: Icon(
                  _isEditing ? Icons.check : Icons.edit,
                  color: _isEditing ? const Color(0xFF10B981) : const Color(0xFF42A5F5),
                ),
                tooltip: _isEditing 
                  ? (widget.isArabic ? 'حفظ' : 'Sauvegarder')
                  : (widget.isArabic ? 'تعديل' : 'Modifier'),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Champs d'informations
          _buildInfoField(
            widget.isArabic ? 'الاسم الكامل' : 'Nom complet',
            _nameController,
            Icons.person_outline,
            _isEditing,
          ),
          
          const SizedBox(height: 16),
          
          _buildInfoField(
            widget.isArabic ? 'البريد الإلكتروني' : 'Email',
            _emailController,
            Icons.email_outlined,
            _isEditing,
          ),
          
          const SizedBox(height: 16),
          
          _buildInfoField(
            widget.isArabic ? 'رقم الهاتف' : 'Téléphone',
            _phoneController,
            Icons.phone_outlined,
            _isEditing,
          ),
          
          const SizedBox(height: 16),
          
          _buildInfoField(
            widget.isArabic ? 'التخصص' : 'Spécialité',
            _specialtyController,
            Icons.medical_services_outlined,
            _isEditing,
          ),
          
          const SizedBox(height: 16),
          
          _buildInfoField(
            widget.isArabic ? 'سنوات الخبرة' : 'Années d\'expérience',
            _experienceController,
            Icons.work_outline,
            _isEditing,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoField(String label, TextEditingController controller, IconData icon, bool isEditing) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          enabled: isEditing,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF8B5CF6)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isEditing ? const Color(0xFF8B5CF6) : const Color(0xFFE2E8F0),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: isEditing ? const Color(0xFF8B5CF6) : const Color(0xFFE2E8F0),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 2),
            ),
            filled: !isEditing,
            fillColor: isEditing ? Colors.transparent : const Color(0xFFF8FAFC),
          ),
        ),
      ],
    );
  }

  Widget _buildStatistics() {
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.analytics,
                  color: Color(0xFF10B981),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.isArabic ? 'الإحصائيات' : 'Statistiques',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Cartes de statistiques
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  widget.isArabic ? 'المرضى النشطون' : 'Patients Actifs',
                  '24',
                  const Color(0xFF3B82F6),
                  Icons.people,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  widget.isArabic ? 'الرسائل اليوم' : 'Messages Aujourd\'hui',
                  '12',
                  const Color(0xFF10B981),
                  Icons.message,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  widget.isArabic ? 'المواعيد هذا الأسبوع' : 'Rendez-vous cette semaine',
                  '8',
                  const Color(0xFF8B5CF6),
                  Icons.calendar_today,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  widget.isArabic ? 'التقييم' : 'Note',
                  '4.9',
                  const Color(0xFFF59E0B),
                  Icons.star,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSettings() {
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
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF64748B).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.settings,
                  color: Color(0xFF64748B),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.isArabic ? 'الإعدادات' : 'Paramètres',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Options de paramètres
          _buildSettingItem(
            widget.isArabic ? 'الإشعارات' : 'Notifications',
            widget.isArabic ? 'إدارة الإشعارات والتنبيهات' : 'Gérer les notifications et alertes',
            Icons.notifications,
            () {
              // TODO: Ouvrir les paramètres de notifications
            },
          ),
          
          _buildSettingItem(
            widget.isArabic ? 'الخصوصية' : 'Confidentialité',
            widget.isArabic ? 'إعدادات الخصوصية والأمان' : 'Paramètres de confidentialité et sécurité',
            Icons.security,
            () {
              // TODO: Ouvrir les paramètres de confidentialité
            },
          ),
          
          _buildSettingItem(
            widget.isArabic ? 'النسخ الاحتياطي' : 'Sauvegarde',
            widget.isArabic ? 'نسخ احتياطي للبيانات' : 'Sauvegarde des données',
            Icons.backup,
            () {
              // TODO: Ouvrir les options de sauvegarde
            },
          ),
          
          _buildSettingItem(
            widget.isArabic ? 'المساعدة' : 'Aide',
            widget.isArabic ? 'الدعم والمساعدة' : 'Support et aide',
            Icons.help,
            () {
              // TODO: Ouvrir l'aide
            },
          ),
          
          const SizedBox(height: 16),
          
          // Bouton de déconnexion
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFFEF4444).withOpacity(0.2),
                width: 1,
              ),
            ),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Color(0xFFEF4444)),
              title: Text(
                widget.isArabic ? 'تسجيل الخروج' : 'Déconnexion',
                style: const TextStyle(
                  color: Color(0xFFEF4444),
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                widget.isArabic ? 'تسجيل الخروج من الحساب' : 'Se déconnecter du compte',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
              onTap: () {
                _showLogoutDialog();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF64748B)),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF1E293B),
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 12,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF64748B)),
        onTap: onTap,
      ),
    );
  }

  Future<void> _showLogoutDialog() async {
    final isArabic = widget.isArabic;
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.logout,
              color: Color(0xFFEF4444),
              size: 24,
            ),
            const SizedBox(width: 12),
            Text(
              isArabic ? 'تأكيد تسجيل الخروج' : 'Confirmer la déconnexion',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        content: Text(
          isArabic 
            ? 'هل أنت متأكد من تسجيل الخروج؟'
            : 'Êtes-vous sûr de vouloir vous déconnecter ?',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              isArabic ? 'إلغاء' : 'Annuler',
              style: const TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              isArabic ? 'تسجيل الخروج' : 'Déconnexion',
            ),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await _handleLogout();
    }
  }

  Future<void> _handleLogout() async {
    final isArabic = widget.isArabic;
    try {
      // Afficher un indicateur de chargement
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );
      }

      // Déconnecter de Firebase Auth
      final repository = PediatreRepositoryImpl();
      await repository.logout();

      // Mettre à jour le provider pour effacer l'utilisateur
      ref.read(currentUserProvider.notifier).state = null;
      ref.read(authStateProvider.notifier).state = false;

      // Fermer tous les dialogs
      if (mounted) {
        while (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      }

      // Naviguer vers la page de sélection de rôle
      if (mounted) {
        context.go('/role-selection');
      }

      // Afficher un message de succès
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic ? 'تم تسجيل الخروج بنجاح' : 'Déconnexion réussie',
            ),
            backgroundColor: const Color(0xFF10B981),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // Fermer le dialog de chargement en cas d'erreur
      if (mounted) {
        Navigator.pop(context);
      }

      // Afficher un message d'erreur
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic 
                ? 'خطأ في تسجيل الخروج: $e'
                : 'Erreur lors de la déconnexion: $e',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}
