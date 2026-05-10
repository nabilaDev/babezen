# 🤝 Guide de Contribution - BabeZen

Merci de votre intérêt pour contribuer à BabeZen! Ce guide explique comment participer au développement du projet.

## 📋 Table des matières

- [Code de conduite](#code-de-conduite)
- [Comment commencer](#comment-commencer)
- [Types de contributions](#types-de-contributions)
- [Processus de contribution](#processus-de-contribution)
- [Standards de code](#standards-de-code)
- [Directives de commits](#directives-de-commits)
- [Pull Request](#pull-request)
- [Tests](#tests)
- [Documentation](#documentation)

---

## 📜 Code de conduite

Ce projet adhère au [Contributor Covenant Code of Conduct](CODE_OF_CONDUCT.md). En participant, vous acceptez ces termes. Tout comportement inacceptable peut être signalé à [support@babezen.app](mailto:support@babezen.app).

### Attendus:
- Soyez respectueux et inclusif
- Acceptez les critiques constructives
- Concentrez-vous sur ce qui est le mieux pour la communauté
- Montrez de l'empathie envers les autres contributeurs

---

## 🚀 Comment commencer

### Prérequis
- Flutter 3.0+
- Dart 3.0+
- Git
- Comptes: Firebase, OpenAI (pour tests)

### Installation du développement
```bash
# 1. Fork le projet sur GitHub
# 2. Clone votre fork
git clone https://github.com/YOUR_USERNAME/BabeZen.git
cd BabeZen

# 3. Ajoutez le upstream
git remote add upstream https://github.com/ORIGINAL_OWNER/BabeZen.git

# 4. Installez les dépendances
flutter pub get

# 5. Créez une branche
git checkout -b feature/ma-feature
```

### Vérifier votre configuration
```bash
flutter doctor
flutter pub get
dart analyze lib/
```

---

## 💡 Types de contributions

### 🐛 Rapporter un bug
- Vérifiez d'abord les [issues existantes](https://github.com/yourusername/BabeZen/issues)
- Créez une nouvelle issue avec le tag `bug`
- Décrivez le problème, les étapes de reproduction et l'environnement
- Attachez des screenshots si pertinent

### ✨ Proposer une nouvelle feature
- Ouvrez une issue avec le tag `feature`
- Décrivez la feature souhaitée
- Expliquez le cas d'usage
- Attendez le feedback de la team avant de coder

### 📚 Améliorer la documentation
- Corrigez les fautes dans le README, guides, etc.
- Améliorez la clarté des explications
- Ajoutez des exemples ou tutoriels

### ⚡ Optimiser les performances
- Analysez les goulots d'étranglement
- Proposez des optimisations
- Fournissez des benchmarks avant/après

### 🎨 Améliorer l'UI/UX
- Proposez des améliorations visuelles
- Améliorez l'accessibilité
- Testez sur plusieurs appareils/résolutions

---

## 🔄 Processus de contribution

### 1️⃣ Préparez votre travail
```bash
# Récupérez les derniers changements du upstream
git fetch upstream
git rebase upstream/main

# Créez une branche descriptive
git checkout -b fix/auth-login-crash
# ou
git checkout -b feature/menu-export-pdf
```

### 2️⃣ Codez et testez
```bash
# Développez votre feature/fix
# Testez localement
flutter run

# Lancez les tests
flutter test

# Analysez le code
dart analyze lib/
dart format lib/
```

### 3️⃣ Committez vos changements
```bash
git add .
git commit -m "refactor: improve menu generation performance"
```

### 4️⃣ Pushez et créez une PR
```bash
git push origin feature/ma-feature
# Puis allez sur GitHub et créez une Pull Request
```

---

## 📝 Standards de code

### Architecture et patterns
- ✅ Suivez **Clean Architecture**
- ✅ Un fichier = une classe/widget principal
- ✅ Nommez les fichiers en `snake_case`
- ✅ Utilisez Riverpod pour l'état global
- ✅ Utilisez GoRouter pour la navigation

### Style Dart
```dart
// ✅ BON
class UserProfile extends ConsumerWidget {
  const UserProfile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container();
  }
}

// ❌ MAUVAIS
class userProfile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
```

### Conventions de nommage
```dart
// Variables et méthodes : camelCase
final userName = 'John';
void fetchUserData() {}

// Classes et enums : PascalCase
class UserRepository {}
enum UserRole { admin, user, pediatrician }

// Constantes : camelCase avec underscore prefix
const _maxAttempts = 3;

// Fichiers : snake_case
user_repository.dart
user_provider.dart
```

### Commentaires
```dart
/// Description générale de la classe/fonction
/// 
/// Détails plus spécifiques si nécessaire.
/// 
/// Exemple:
/// ```dart
/// final user = User(name: 'John');
/// ```
class User {
  final String name;
  
  /// Crée un nouvel utilisateur
  /// 
  /// Le nom doit être non vide.
  /// Lance [ArgumentError] si le nom est vide.
  User({required this.name}) {
    if (name.isEmpty) {
      throw ArgumentError('Name cannot be empty');
    }
  }
}
```

### Sécurité
- ❌ N'ajoutez JAMAIS de secrets au code
- ✅ Utilisez les variables d'environnement
- ✅ Validez toutes les entrées utilisateur
- ✅ Utilisez le chiffrement pour les données sensibles

---

## 💬 Directives de commits

Nous utilisons **Conventional Commits**:

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Types
- `feat`: Nouvelle feature
- `fix`: Correction de bug
- `docs`: Documentation
- `style`: Formatage, pas de changement logic
- `refactor`: Refactoring du code
- `perf`: Amélioration de performance
- `test`: Ajout de tests
- `chore`: Tâches build, dépendances, etc.

### Exemples
```bash
git commit -m "feat(ai): add menu export to PDF functionality"
git commit -m "fix(auth): resolve login crash on web platform"
git commit -m "docs: update Firebase setup guide"
git commit -m "refactor(baby): improve profile data validation"
```

---

## 🔀 Pull Request

### Avant de créer une PR
- [ ] Votre code respecte les standards
- [ ] Tous les tests passent
- [ ] Pas de merge conflicts
- [ ] Documentation mise à jour
- [ ] Commits sont en Conventional Commits

### Template de PR
```markdown
## Description
Brève description des changements.

## Type de changement
- [ ] Bug fix
- [ ] Nouvelle feature
- [ ] Breaking change
- [ ] Documentation

## Liens vers les issues
Closes #123

## Checklist
- [ ] Code followes les standards
- [ ] Tests ajoutés/mis à jour
- [ ] Documentation mise à jour
- [ ] Pas de breaking changes ou documentés
```

### Processus de review
1. Au moins 1 review approuvée requis
2. Tous les tests doivent passer
3. Pas de merge conflicts
4. L'auteur doit adresser les commentaires
5. Merge par les mainteneurs

---

## 🧪 Tests

### Lancer les tests
```bash
# Tous les tests
flutter test

# Fichier spécifique
flutter test test/features/auth/auth_test.dart

# Avec couverture
flutter test --coverage
```

### Écrire des tests
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:babezen/features/auth/models/user.dart';

void main() {
  group('User', () {
    test('creates a user with valid name', () {
      final user = User(name: 'John');
      expect(user.name, 'John');
    });

    test('throws error with empty name', () {
      expect(
        () => User(name: ''),
        throwsArgumentError,
      );
    });
  });
}
```

---

## 📚 Documentation

### Mettre à jour la documentation
- README.md pour les changements publics importants
- Code comments pour les fonctions/classes complexes
- CHANGELOG.md pour les releases

### Exemple de doc code
```dart
/// Génère un menu personnalisé pour un bébé
///
/// Prend en compte l'âge, les allergies et préférences de l'enfant.
/// Utilise l'API OpenAI pour générer un menu varié et nutritif.
///
/// Paramètres:
/// * [babyAge] - L'âge du bébé en mois (6-36)
/// * [allergies] - Liste des allergies connues
/// * [preferences] - Préférences alimentaires
///
/// Retourne une Future contenant le menu généré
/// 
/// Lance [ArgumentError] si l'âge n'est pas valide
/// Lance [AIServiceException] si l'appel API échoue
Future<Menu> generateMenu({
  required int babyAge,
  List<String>? allergies,
  MenuPreferences? preferences,
}) async {
  // ...
}
```

---

## ✅ Checklist finale

Avant de soumettre votre PR:

- [ ] Code analysé (`dart analyze`)
- [ ] Code formaté (`dart format .`)
- [ ] Tests passent (`flutter test`)
- [ ] Pas de warnings
- [ ] README/docs mise à jour si nécessaire
- [ ] Commits bien formatés (Conventional Commits)
- [ ] Branche à jour avec main

---

## 🆘 Aide et support

- 📖 Lisez le [README.md](README.md)
- 📚 Consultez les [guides de configuration](.)
- 💬 Rejoignez le [Discord](https://discord.gg/babezen)
- 📧 Contactez [support@babezen.app](mailto:support@babezen.app)

---

## 📝 Licence

En contribuant à BabeZen, vous acceptez que vos contributions soient sous la [licence MIT](LICENSE).

---

**Merci beaucoup pour votre contribution à BabeZen! 🌟**
