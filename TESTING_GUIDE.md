# 🧪 Guide de test et QA - BabeZen

Guide complet pour tester et assurer la qualité de BabeZen.

---

## 🎯 Stratégie de test

BabeZen suit une stratégie de test multi-niveaux:

```
Unit Tests (80%)
├── Models et entities
├── Services et repositories
└── Utilities

Widget Tests (15%)
├── Composants UI
├── Pages
└── Interactions utilisateur

Integration Tests (5%)
├── Flows complets
└── Scenarios réels
```

---

## 🧪 Tests unitaires

### Lancer les tests unitaires
```bash
# Tous les tests
flutter test

# Tests d'un fichier spécifique
flutter test test/features/auth/auth_test.dart

# Tests avec pattern
flutter test --name "auth"

# Avec couverture
flutter test --coverage
```

### Exemple de test unitaire
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:babezen/features/baby/models/baby.dart';

void main() {
  group('Baby Model', () {
    test('creates a baby with valid data', () {
      final baby = Baby(
        name: 'John',
        ageInMonths: 12,
        weight: 10.5,
        allergies: ['dairy'],
      );
      
      expect(baby.name, equals('John'));
      expect(baby.ageInMonths, equals(12));
    });

    test('throws error with invalid age', () {
      expect(
        () => Baby(
          name: 'John',
          ageInMonths: 5, // < 6 months
          weight: 8.0,
          allergies: [],
        ),
        throwsArgumentError,
      );
    });
  });
}
```

---

## 🎨 Tests de widgets

### Lancer les tests de widgets
```bash
# Tests de widgets
flutter test test/features/auth/login_page_test.dart

# Tests avec vérification visuelle
flutter test --enable-software-rendering
```

### Exemple de test de widget
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babezen/features/auth/pages/login_page.dart';

void main() {
  group('Login Page', () {
    testWidgets('displays email and password fields', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginPage()));
      
      expect(find.byType(TextField), findsWidgets);
      expect(find.byText('Email'), findsOneWidget);
      expect(find.byText('Password'), findsOneWidget);
    });

    testWidgets('submits form with valid input', (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginPage()));
      
      // Entrer les données
      await tester.enterText(find.byType(TextField).first, 'test@example.com');
      await tester.enterText(find.byType(TextField).last, 'password123');
      
      // Appuyer sur le bouton
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();
      
      // Vérifier le résultat
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}
```

---

## 📊 Couverture de code

### Générer un rapport de couverture
```bash
# Générer la couverture
flutter test --coverage

# Observer le rapport
# Note: Le fichier coverage/lcov.info est généré

# Convertir en HTML (optionnel)
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

### Cibles de couverture
- **Code coverage global**: > 80%
- **Features critiques**: > 90%
- **Services**: > 85%
- **Models**: > 85%

---

## 🔄 Tests d'intégration

### Créer un test d'intégration
```dart
import 'package:integration_test/integration_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:babezen/main.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End User Flow', () {
    testWidgets('User can sign up', (WidgetTester tester) async {
      // Lancer l'app
      await tester.pumpWidget(const BabyNutritionApp());
      
      // Naviguer vers signup
      await tester.tap(find.byText('Sign Up'));
      await tester.pumpAndSettle();
      
      // Remplir les champs
      await tester.enterText(find.byType(TextField).first, 'test@example.com');
      // ... plus de champs
      
      // Soumettre
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      
      // Vérifier succès
      expect(find.byType(HomePage), findsOneWidget);
    });
  });
}
```

### Lancer les tests d'intégration
```bash
# Sur un device
flutter test integration_test/end_to_end_test.dart

# Sur un émulateur Android
flutter test integration_test/end_to_end_test.dart -d emulator-5554

# Sur un simulateur iOS
flutter test integration_test/end_to_end_test.dart -d iPhone-simulator
```

---

## 🐛 Procédure de test manuel

### Configuration de test
1. **Device/Émulateur**:
   - [ ] Android 8+ (API 26+)
   - [ ] iOS 12+
   - [ ] Web (Chrome, Firefox)
   - [ ] Windows 10+

2. **Données de test**:
   - [ ] Compte test créé
   - [ ] Bébé test créé
   - [ ] Données de base chargées

### Cas de test critiques

#### Authentification
- [ ] Inscription avec email valide
- [ ] Connexion avec le bon mot de passe
- [ ] Erreur avec mot de passe wrong
- [ ] Récupération de compte
- [ ] Déconnexion

#### Profils bébés
- [ ] Créer un profil bébé
- [ ] Modifier un profil
- [ ] Supprimer un profil
- [ ] Voir les détails du profil

#### Génération de menus
- [ ] Générer un menu valide
- [ ] Respecter les allergies
- [ ] Adapter à l'âge
- [ ] Sauvegarde du menu
- [ ] Vue de l'historique

#### Chat IA
- [ ] Poser une question
- [ ] Obtenir une réponse pertinente
- [ ] Historique conservé
- [ ] Suggestions fonctionnent

#### Messagerie pédiatres
- [ ] Voir l'annuaire
- [ ] Envoyer un message
- [ ] Recevoir une réponse
- [ ] Notifications reçues

#### Paiements (test mode)
- [ ] Plan gratuit accessible
- [ ] Sélection du plan premium
- [ ] Redirection vers Stripe
- [ ] Confirmation du paiement simulé

---

## ⚡ Performance & Stress Testing

### Benchmark de performance
```bash
# Compiler en mode release
flutter run --release --profile

# Profiler les performances
flutter timeline
```

### Points de test de performance
- [ ] Temps de démarrage < 3 secondes
- [ ] Génération de menu < 5 secondes
- [ ] Chat response < 2 secondes
- [ ] Scroll fluide (60 FPS min)
- [ ] Navigation sans lag
- [ ] Pas d'OOM (Out of Memory)

### Stress testing
```bash
# Tester avec beaucoup de données
# - 100+ bébés
# - 1000+ messages
# - 500+ menus générés

# Vérifier:
# - Pas de crash
# - Performance acceptable
# - Utilisation mémoire ok
```

---

## 🔒 Tests de sécurité

### Vérifications de sécurité
- [ ] Pas de secrets en code source
- [ ] Validation des entrées
- [ ] Pas d'injection SQL (Firebase)
- [ ] HTTPS obligatoire
- [ ] Authentification valide
- [ ] Autorisation correcte
- [ ] Pas de données sensibles en logs

### Test d'authentification
```dart
test('User cannot access admin. page without permission', () async {
  final user = TestUser(role: UserRole.user);
  final result = await authService.canAccess(user, '/admin');
  expect(result, false);
});
```

---

## 🌐 Tests multi-plateforme

### Plateforme Android
```bash
flutter test -d android
```
- [ ] Permissions correctes
- [ ] Orientation portrait/landscape
- [ ] Notifs push reçues
- [ ] Storage permissions

### Plateforme iOS
```bash
flutter test -d ios
```
- [ ] Safe area respectée
- [ ] Notifs push reçues
- [ ] Haptic feedback
- [ ] Screenshots utilisé

### Plateforme Web
```bash
flutter run -d web
```
- [ ] Responsive (mobile/tablet/desktop)
- [ ] Navigateur supports: Chrome, Firefox, Safari, Edge
- [ ] Pas d'erreurs console
- [ ] LocalStorage fonctionne

---

## 📝 Checklist de test avant release

### Phase 1: Développeur
- [ ] Code compiles sans erreur
- [ ] Tests unitaires passent (>80% couverture)
- [ ] Dart analyze: zéro erreur
- [ ] Code formaté
- [ ] Pull request review approuvée

### Phase 2: QA
- [ ] Tous les cas de test manuels passent
- [ ] Pas de regressions identifiées
- [ ] Performance acceptable
- [ ] Pas de crash observé
- [ ] Données de test saines

### Phase 3: Release Manager
- [ ] Version bumped
- [ ] CHANGELOG actualisé
- [ ] Build APK/IPA générés
- [ ] Tests d'installation réussis
- [ ] Documentation à jour

---

## 🚀 CI/CD Testing

Voir **.github/workflows/ci_cd.yml** pour:
- Build automatique
- Tests automatiques
- Coverage reporting
- Artifact generation

### Vérifier les résultats
1. Allez dans **Actions** tab sur GitHub
2. Cliquez sur le workflow récent
3. Vérifiez le statut des jobs:
   - ✅ analyze
   - ✅ test
   - ✅ build_web
   - ✅ build_android

---

## 📊 Métriques de qualité

| Métrique | Target | Status |
|----------|--------|--------|
| Code Coverage | > 80% | 🔄 |
| Build Success | 100% | 🔄 |
| Test Pass Rate | 100% | 🔄 |
| Performance (startup) | < 3s | 🔄 |
| Crash Rate | < 0.1% | 🔄 |

---

## 🆘 Dépannage des tests

### Test échoue avec timeout
```bash
# Augmenter le timeout
flutter test --timeout=120000

# Ou dans le code
testWidgets('test name', (tester) async {
  // ...
}, timeout: const Timeout(Duration(seconds: 120)));
```

### Erreur Firebase en test
```dart
// Utiliser les mocks
setUp(() {
  setupFirebaseMocks();
  Firebase.initializeApp();
});
```

### Widget not found
```dart
// Utiliser find.byType, find.byText, etc.
expect(find.byType(MyWidget), findsOneWidget);
expect(find.byText('Hello'), findsOneWidget);
```

---

## 📚 Ressources

- [Flutter Testing Docs](https://flutter.dev/docs/testing)
- [Unit Testing Guide](https://flutter.dev/docs/testing/unit-testing)
- [Widget Testing Guide](https://flutter.dev/docs/testing/widget-test-intro)
- [Integration Testing](https://flutter.dev/docs/testing/integration-tests)
- [Best Practices](https://codewithandrea.com/articles/flutter-unit-testing/)

---

**Happy Testing! 🧪✨**
