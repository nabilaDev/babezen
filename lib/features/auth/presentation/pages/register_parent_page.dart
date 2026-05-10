import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../data/repositories/parent_repository_impl.dart';
import '../../domain/models/user_model.dart';

class RegisterParentPage extends ConsumerStatefulWidget {
  const RegisterParentPage({super.key});

  @override
  ConsumerState<RegisterParentPage> createState() => _RegisterParentPageState();
}

class _RegisterParentPageState extends ConsumerState<RegisterParentPage> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  
  // Contrôleurs de champs
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  // Variables d'état
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  bool _isLoading = false;
  int _currentPage = 0;
  
  // Choix du pédiatre
  String? _selectedPediatre;
  bool _hasPediatre = false;
  
  // Consentements
  bool _acceptCGU = false;
  bool _acceptRGPD = false;
  bool _acceptNewsletter = false;
  
  // Repository
  final ParentRepositoryImpl _parentRepository = ParentRepositoryImpl();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _postalCodeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = ref.watch(languageProvider) == 'ar';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFF8BBD9), // Rose doux
              Color(0xFFE1BEE7), // Violet doux
              Color(0xFFBBDEFB), // Bleu doux
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: CustomCard(
                padding: const EdgeInsets.all(32),
                borderRadius: BorderRadius.circular(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header avec logo
                      _buildHeader(isArabic),
                      
                      const SizedBox(height: 32),
                      
                      // Indicateur de progression
                      _buildProgressIndicator(isArabic),
                      
                      const SizedBox(height: 32),
                      
                      // Contenu des pages
                      SizedBox(
                        height: 500,
                        child: PageView(
                          controller: _pageController,
                          onPageChanged: (page) {
                            setState(() {
                              _currentPage = page;
                            });
                          },
                          children: [
                            _buildPersonalInfoPage(isArabic),
                            _buildPediatreSelectionPage(isArabic),
                            _buildConsentPage(isArabic),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Boutons de navigation
                      _buildNavigationButtons(isArabic),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isArabic) {
    return Column(
      children: [
        // Logo
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF8BBD9), Color(0xFFE1BEE7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFF8BBD9).withOpacity(0.4),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.family_restroom,
            size: 40,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        
        // Titre
        Text(
          isArabic ? 'إنشاء حساب جديد' : 'Créer un compte',
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            color: const Color(0xFF2C2C2C),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isArabic ? 'انضم إلى عائلتنا المتنامية' : 'Rejoignez notre famille grandissante',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: const Color(0xFF64748B),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildProgressIndicator(bool isArabic) {
    return Row(
      children: [
        Expanded(
          child: _buildProgressStep(0, isArabic ? 'المعلومات' : 'Informations', _currentPage >= 0),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildProgressStep(1, isArabic ? 'الطبيب' : 'Pédiatre', _currentPage >= 1),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildProgressStep(2, isArabic ? 'الموافقة' : 'Consentement', _currentPage >= 2),
        ),
      ],
    );
  }

  Widget _buildProgressStep(int step, String label, bool isActive) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFF8BBD9) : Colors.grey[300],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              '${step + 1}',
              style: TextStyle(
                color: isActive ? Colors.white : Colors.grey[600],
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isActive ? const Color(0xFFF8BBD9) : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalInfoPage(bool isArabic) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'المعلومات الشخصية' : 'Informations Personnelles',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isArabic ? 'أدخل معلوماتك الأساسية' : 'Entrez vos informations de base',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          
          // Nom et prénom
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _firstNameController,
                  label: isArabic ? 'الاسم الأول' : 'Prénom',
                  icon: Icons.person_outline,
                  validator: Validators.validateName,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  controller: _lastNameController,
                  label: isArabic ? 'الاسم الأخير' : 'Nom',
                  icon: Icons.person_outline,
                  validator: Validators.validateName,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Email
          _buildTextField(
            controller: _emailController,
            label: isArabic ? 'البريد الإلكتروني' : 'Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEmail,
          ),
          
          const SizedBox(height: 16),
          
          // Téléphone
          _buildTextField(
            controller: _phoneController,
            label: isArabic ? 'رقم الهاتف' : 'Téléphone',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: Validators.validatePhoneNumber,
          ),
          
          const SizedBox(height: 16),
          
          // Adresse
          _buildTextField(
            controller: _streetController,
            label: isArabic ? 'العنوان' : 'Adresse',
            icon: Icons.home_outlined,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return isArabic ? 'يرجى إدخال العنوان' : 'Veuillez entrer votre adresse';
              }
              return null;
            },
          ),
          
          const SizedBox(height: 16),
          
          // Ville et code postal
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildTextField(
                  controller: _cityController,
                  label: isArabic ? 'المدينة' : 'Ville',
                  icon: Icons.location_city_outlined,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return isArabic ? 'يرجى إدخال المدينة' : 'Veuillez entrer votre ville';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  controller: _postalCodeController,
                  label: isArabic ? 'الرمز البريدي' : 'Code postal',
                  icon: Icons.local_post_office_outlined,
                  keyboardType: TextInputType.number,
                  validator: Validators.validatePostalCode,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Mot de passe
          _buildPasswordField(
            controller: _passwordController,
            label: isArabic ? 'كلمة المرور' : 'Mot de passe',
            isVisible: _isPasswordVisible,
            onToggleVisibility: () {
              setState(() {
                _isPasswordVisible = !_isPasswordVisible;
              });
            },
            validator: Validators.validatePassword,
          ),
          
          const SizedBox(height: 16),
          
          // Confirmation mot de passe
          _buildPasswordField(
            controller: _confirmPasswordController,
            label: isArabic ? 'تأكيد كلمة المرور' : 'Confirmer le mot de passe',
            isVisible: _isConfirmPasswordVisible,
            onToggleVisibility: () {
              setState(() {
                _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
              });
            },
            validator: (value) {
              if (value != _passwordController.text) {
                return isArabic ? 'كلمات المرور غير متطابقة' : 'Les mots de passe ne correspondent pas';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPediatreSelectionPage(bool isArabic) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'اختيار الطبيب' : 'Choix du Pédiatre',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isArabic ? 'هل لديك طبيب أطفال على منصتنا؟' : 'Avez-vous déjà un pédiatre sur notre plateforme ?',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          
          // Question sur l'existence d'un pédiatre
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Radio<bool>(
                      value: true,
                      groupValue: _hasPediatre,
                      onChanged: (value) {
                        setState(() {
                          _hasPediatre = value!;
                        });
                      },
                      activeColor: const Color(0xFFF8BBD9),
                    ),
                    Text(
                      isArabic ? 'نعم، لدي طبيب أطفال' : 'Oui, j\'ai déjà un pédiatre',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Radio<bool>(
                      value: false,
                      groupValue: _hasPediatre,
                      onChanged: (value) {
                        setState(() {
                          _hasPediatre = value!;
                          _selectedPediatre = null;
                        });
                      },
                      activeColor: const Color(0xFFF8BBD9),
                    ),
                    Text(
                      isArabic ? 'لا، سأختار لاحقاً' : 'Non, je choisirai plus tard',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          if (_hasPediatre) ...[
            const SizedBox(height: 24),
            
            // Liste des pédiatres
            Text(
              isArabic ? 'اختر طبيبك' : 'Choisissez votre pédiatre',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 12),
            
            DropdownButtonFormField<String>(
              value: _selectedPediatre,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFF8BBD9), width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              hint: Text(isArabic ? 'اختر من القائمة' : 'Sélectionnez dans la liste'),
              items: [
                DropdownMenuItem(
                  value: 'dr_ahmed',
                  child: Text(isArabic ? 'د. أحمد محمد - طب الأطفال العام' : 'Dr. Ahmed Mohamed - Pédiatrie générale'),
                ),
                DropdownMenuItem(
                  value: 'dr_fatima',
                  child: Text(isArabic ? 'د. فاطمة علي - طب الأطفال المتخصص' : 'Dr. Fatima Ali - Pédiatrie spécialisée'),
                ),
                DropdownMenuItem(
                  value: 'dr_omar',
                  child: Text(isArabic ? 'د. عمر حسن - طب الأطفال والرضع' : 'Dr. Omar Hassan - Pédiatrie et néonatologie'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedPediatre = value;
                });
              },
            ),
          ],
          
          const SizedBox(height: 24),
          
          // Note importante
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3CD),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFE69C)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: Color(0xFF856404),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isArabic 
                      ? 'سيصبح اختيار الطبيب إلزامياً عند حجز أول موعد'
                      : 'Le choix du pédiatre deviendra obligatoire lors de la première prise de rendez-vous',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF856404),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsentPage(bool isArabic) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'الموافقة والشروط' : 'Consentements et Conditions',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isArabic ? 'يرجى قراءة والموافقة على الشروط التالية' : 'Veuillez lire et accepter les conditions suivantes',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          
          // CGU
          _buildConsentItem(
            title: isArabic ? 'الشروط والأحكام العامة' : 'Conditions Générales d\'Utilisation',
            description: isArabic 
              ? 'أوافق على الشروط والأحكام العامة لاستخدام المنصة'
              : 'J\'accepte les conditions générales d\'utilisation de la plateforme',
            value: _acceptCGU,
            onChanged: (value) {
              setState(() {
                _acceptCGU = value!;
              });
            },
            isRequired: true,
          ),
          
          const SizedBox(height: 16),
          
          // RGPD
          _buildConsentItem(
            title: isArabic ? 'سياسة الخصوصية (RGPD)' : 'Politique de confidentialité (RGPD)',
            description: isArabic 
              ? 'أوافق على معالجة بياناتي الشخصية وفقاً لسياسة الخصوصية'
              : 'J\'accepte le traitement de mes données personnelles selon la politique de confidentialité',
            value: _acceptRGPD,
            onChanged: (value) {
              setState(() {
                _acceptRGPD = value!;
              });
            },
            isRequired: true,
          ),
          
          const SizedBox(height: 16),
          
          // Newsletter
          _buildConsentItem(
            title: isArabic ? 'النشرة الإخبارية' : 'Newsletter',
            description: isArabic 
              ? 'أرغب في تلقي النشرة الإخبارية والنصائح الصحية'
              : 'Je souhaite recevoir la newsletter et les conseils de santé',
            value: _acceptNewsletter,
            onChanged: (value) {
              setState(() {
                _acceptNewsletter = value!;
              });
            },
            isRequired: false,
          ),
        ],
      ),
    );
  }

  Widget _buildConsentItem({
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool?> onChanged,
    required bool isRequired,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isRequired && !value ? const Color(0xFFEF4444).withOpacity(0.3) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Checkbox(
                value: value,
                onChanged: onChanged,
                activeColor: const Color(0xFFF8BBD9),
              ),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isRequired && !value ? const Color(0xFFEF4444) : const Color(0xFF1E293B),
                  ),
                ),
              ),
              if (isRequired)
                Text(
                  ref.watch(languageProvider) == 'ar' ? 'مطلوب' : 'Obligatoire',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFEF4444),
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFF8BBD9)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF8BBD9), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool isVisible,
    required VoidCallback onToggleVisibility,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: !isVisible,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFFF8BBD9)),
        suffixIcon: IconButton(
          icon: Icon(
            isVisible ? Icons.visibility : Icons.visibility_off,
            color: const Color(0xFF64748B),
          ),
          onPressed: onToggleVisibility,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFF8BBD9), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
        ),
      ),
    );
  }

  Widget _buildNavigationButtons(bool isArabic) {
    return Row(
      children: [
        if (_currentPage > 0)
          Expanded(
            child: CustomButton(
              text: isArabic ? 'السابق' : 'Précédent',
              onPressed: () {
                _pageController.previousPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
              isOutlined: true,
              backgroundColor: Colors.transparent,
              textColor: const Color(0xFF64748B),
              icon: Icons.arrow_back,
            ),
          ),
        
        if (_currentPage > 0) const SizedBox(width: 16),
        
        Expanded(
          child: CustomButton(
            text: _currentPage == 2 
              ? (isArabic ? 'إنشاء الحساب' : 'Créer le compte')
              : (isArabic ? 'التالي' : 'Suivant'),
            onPressed: _handleNextOrSubmit,
            isLoading: _isLoading,
            icon: _currentPage == 2 ? Icons.person_add : Icons.arrow_forward,
            gradient: const LinearGradient(
              colors: [Color(0xFFF8BBD9), Color(0xFFE1BEE7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            textColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Future<void> _handleNextOrSubmit() async {
    if (_currentPage < 2) {
      // Validation de la page actuelle
      if (_currentPage == 0) {
        if (!_formKey.currentState!.validate()) return;
      } else if (_currentPage == 1) {
        if (_hasPediatre && _selectedPediatre == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ref.watch(languageProvider) == 'ar' 
                  ? 'يرجى اختيار طبيب أطفال' 
                  : 'Veuillez sélectionner un pédiatre',
              ),
              backgroundColor: const Color(0xFFEF4444),
            ),
          );
          return;
        }
      }
      
      // Passer à la page suivante
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      // Validation finale et soumission
      await _handleSubmit();
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (!_acceptCGU || !_acceptRGPD) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ref.watch(languageProvider) == 'ar' 
              ? 'يرجى الموافقة على الشروط المطلوبة' 
              : 'Veuillez accepter les conditions requises',
          ),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = await _parentRepository.registerParent(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        phone: _phoneController.text.trim(),
        street: _streetController.text.trim(),
        city: _cityController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        selectedPediatre: _hasPediatre ? _selectedPediatre : null,
      );

      if (user != null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ref.watch(languageProvider) == 'ar' 
                  ? 'تم إنشاء الحساب بنجاح!' 
                  : 'Compte créé avec succès !',
              ),
              backgroundColor: const Color(0xFF10B981),
            ),
          );
          
          // Redirection vers la page de connexion maman
          context.go('/login-maman');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
