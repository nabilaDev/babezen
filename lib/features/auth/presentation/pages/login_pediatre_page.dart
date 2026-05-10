import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_card.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/auth_provider.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/models/user_model.dart';

class LoginPediatrePage extends ConsumerStatefulWidget {
  const LoginPediatrePage({super.key});

  @override
  ConsumerState<LoginPediatrePage> createState() => _LoginPediatrePageState();
}

class _LoginPediatrePageState extends ConsumerState<LoginPediatrePage> {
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
              if (user.role == UserRole.pediatre) {
                // Mettre à jour l'état global d'authentification
                ref.read(authStateProvider.notifier).state = true;
                ref.read(currentUserProvider.notifier).state = user;
                
                // Afficher un message de succès
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Connexion réussie ! Bienvenue Dr. ${user.name}'),
                    backgroundColor: Colors.green,
                  ),
                );
                
                // Redirection vers le dashboard pédiatre
                context.go('/medecin-dashboard');
              } else {
                // L'utilisateur n'est pas un pédiatre
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Ce compte n\'est pas un compte pédiatre'),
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
              Color(0xFF42A5F5), // Bleu médical
              Color(0xFF66BB6A), // Vert apaisant
              Color(0xFF26C6DA), // Cyan professionnel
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
                      // Logo médical
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF42A5F5), Color(0xFF66BB6A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(50),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF42A5F5).withOpacity(0.4),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.medical_services,
                          size: 50,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Titre
                      Text(
                        isArabic ? 'تسجيل الدخول' : 'Connexion Pédiatre',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          color: const Color(0xFF2C2C2C),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isArabic ? 'مرحباً دكتور 👨‍⚕️' : 'Espace Professionnel 🩺',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Champ Email
                      TextFormField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: isArabic ? 'البريد الإلكتروني' : 'Email',
                          prefixIcon: const Icon(Icons.email, color: Color(0xFF42A5F5)),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: Validators.validateEmail,
                      ),
                      const SizedBox(height: 16),

                      // Champ Mot de passe
                      TextFormField(
                        controller: _passwordController,
                        obscureText: !_isPasswordVisible,
                        decoration: InputDecoration(
                          labelText: isArabic ? 'كلمة المرور' : 'Mot de passe',
                          prefixIcon: const Icon(Icons.lock, color: Color(0xFF66BB6A)),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                              color: const Color(0xFF64748B),
                            ),
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                          ),
                        ),
                        validator: Validators.validatePassword,
                      ),
                      const SizedBox(height: 24),

                      // Bouton de connexion
                      CustomButton(
                        text: isArabic ? 'تسجيل الدخول' : 'Se connecter',
                        onPressed: _handleLogin,
                        isLoading: _isLoading,
                        icon: Icons.login,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF42A5F5), Color(0xFF66BB6A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        textColor: Colors.white,
                      ),
                      const SizedBox(height: 16),

                      // Lien Mot de passe oublié
                      TextButton(
                        onPressed: () {
                          // TODO: Implémenter la récupération de mot de passe
                        },
                        child: Text(
                          isArabic ? 'هل نسيت كلمة المرور؟' : 'Mot de passe oublié ?',
                          style: TextStyle(color: Theme.of(context).colorScheme.secondary),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Lien vers l'inscription
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isArabic ? 'ليس لديك حساب؟' : 'Vous n\'avez pas de compte ?',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          TextButton(
                            onPressed: () {
                              context.go('/register-pediatre');
                            },
                            child: Text(
                              isArabic ? 'سجل الآن' : 'S\'inscrire',
                              style: TextStyle(color: Theme.of(context).colorScheme.primary),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Bouton Retour à la sélection de rôle
                      CustomButton(
                        text: isArabic ? 'العودة لاختيار الدور' : 'Retour à la sélection de rôle',
                        onPressed: () {
                          context.go('/role-selection');
                        },
                        isOutlined: true,
                        backgroundColor: Colors.transparent,
                        textColor: const Color(0xFF64748B),
                        icon: Icons.arrow_back,
                      ),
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
}