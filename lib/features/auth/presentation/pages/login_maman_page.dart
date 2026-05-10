import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/models/user_model.dart';

class LoginMamanPage extends ConsumerStatefulWidget {
  const LoginMamanPage({super.key});

  @override
  ConsumerState<LoginMamanPage> createState() => _LoginMamanPageState();
}

class _LoginMamanPageState extends ConsumerState<LoginMamanPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authRepository = AuthRepositoryImpl();
      final user = await authRepository.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (user != null && mounted) {
        // Vérifier le rôle de l'utilisateur
        if (user.role == UserRole.maman) {
          // Mettre à jour l'état global d'authentification
          ref.read(authStateProvider.notifier).state = true;
          ref.read(currentUserProvider.notifier).state = user;
          
          // Afficher un message de succès
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Connexion réussie ! Bienvenue ${user.name}'),
              backgroundColor: Colors.green,
            ),
          );
          
          // Redirection vers le dashboard parent
          context.go('/home');
        } else {
          // L'utilisateur n'est pas une maman
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Ce compte n\'est pas un compte parent'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Email ou mot de passe incorrect'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur de connexion: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),
                  
                  // Header avec logo et message d'accueil
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFF8BBD9),
                                Color(0xFFE1BEE7),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(50),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFF8BBD9).withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.favorite,
                            size: 50,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          isArabic ? 'مرحباً ماما 👋' : 'Bienvenue maman 👋',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isArabic 
                            ? 'رحلة التغذية الصحية لطفلك تبدأ هنا'
                            : 'Le parcours nutritionnel de votre bébé commence ici',
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 50),
                  
                  // Formulaire de connexion
                  CustomCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Champ email
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: isArabic ? 'البريد الإلكتروني' : 'Email',
                            prefixIcon: const Icon(Icons.email_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFF8BBD9),
                                width: 2,
                              ),
                            ),
                            focusColor: const Color(0xFFF8BBD9),
                          ),
                          validator: Validators.validateEmail,
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Champ mot de passe
                        TextFormField(
                          controller: _passwordController,
                          obscureText: !_isPasswordVisible,
                          decoration: InputDecoration(
                            labelText: isArabic ? 'كلمة المرور' : 'Mot de passe',
                            prefixIcon: const Icon(Icons.lock_outlined),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _isPasswordVisible
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFFF8BBD9),
                                width: 2,
                              ),
                            ),
                            focusColor: const Color(0xFFF8BBD9),
                          ),
                          validator: Validators.validatePassword,
                        ),
                        
                        const SizedBox(height: 30),
                        
                        // Bouton de connexion avec gradient rose/violet
                        CustomButton(
                          text: isArabic ? 'تسجيل الدخول' : 'Se connecter',
                          onPressed: _isLoading ? null : _handleLogin,
                          isLoading: _isLoading,
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFFFB6C1), // Rose
                              Color(0xFFDDA0DD), // Violet
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Lien d'inscription
                        Center(
                          child: TextButton(
                            onPressed: () => context.go('/register-parent'),
                            child: Text(
                              isArabic 
                                ? 'ليس لديك حساب؟ سجل هنا'
                                : 'Pas encore de compte ? S\'inscrire',
                              style: const TextStyle(
                                color: Color(0xFFF8BBD9),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Message rassurant pour les mamans
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFF8BBD9).withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.favorite,
                          color: Color(0xFFF8BBD9),
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isArabic 
                              ? 'نحن هنا لمساعدتك في رحلة التغذية الصحية لطفلك'
                              : 'Nous sommes là pour vous accompagner dans le parcours nutritionnel de votre bébé',
                            style: const TextStyle(
                              color: Color(0xFF2C2C2C),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Bouton retour
                  Center(
                    child: TextButton.icon(
                      onPressed: () => context.go('/role-selection'),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      label: Text(
                        isArabic ? 'العودة لاختيار الدور' : 'Retour au choix de rôle',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
