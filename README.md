# 🌟 BabeZen

**BabeZen** est une application Flutter complète et intelligente pour accompagner les parents dans la nutrition et la santé de leurs bébés. Combinant l'IA OpenAI, Firebase et une équipe de pédiatres, BabeZen propose des menus personnalisés, un assistant nutritionnel et une communication directe avec des professionnels de santé.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Flutter Version](https://img.shields.io/badge/Flutter-3.0%2B-blue.svg)](https://flutter.dev)
[![Dart Version](https://img.shields.io/badge/Dart-3.0%2B-blue.svg)](https://dart.dev)

---

## 🎯 Fonctionnalités principales

### 👶 Gestion intelligente des profils bébé
- ✅ Création et gestion de profils multiples
- ✅ Suivi de l'âge, du poids et des mesures
- ✅ Enregistrement des allergies et intolérances
- ✅ Validation des données avec règles métier (6-36 mois)
- ✅ Historique de croissance et analyses

### 🤖 Menus générés par IA
- ✅ Génération de menus personnalisés avec OpenAI GPT-4
- ✅ Adaptation automatique à l'âge et aux allergies
- ✅ Conseils nutritionnels quotidiens basés sur l'IA
- ✅ Historique complet des menus générés
- ✅ Recommandations de portions adaptées
- ✅ Variété nutritionnelle garantie

### 💬 Assistant nutritionnel IA
- ✅ Chatbot intelligent pour questions nutritionnelles
- ✅ Réponses personnalisées et basées sur les profils bébé
- ✅ Suggestions de questions prédéfinies
- ✅ Conversation contextuelle en temps réel

### 👨‍⚕️ Connexion avec pédiatres
- ✅ Annuaire de pédiatres vérifiés
- ✅ Messagerie directe et sécurisée
- ✅ Suivi du historique des conversations
- ✅ Notifications en temps réel
- ✅ Demandes de consultation prioritaires

### 💳 Système d'abonnement flexible
- ✅ Plan gratuit avec fonctionnalités de base
- ✅ Plan premium avec accès illimité à l'IA
- ✅ Accès prioritaire aux pédiatres
- ✅ Paiements sécurisés avec Stripe
- ✅ Gestion de commissions pour pédiatres

### 👤 Authentification sécurisée
- ✅ Inscription par email/mot de passe
- ✅ Double authentification (2FA)
- ✅ Récupération de compte sécurisée
- ✅ Intégration Firebase Authentication

---

## 🏗️ Architecture du projet

BabeZen suit une **Clean Architecture** pour une maintenabilité optimale :

```
lib/
├── core/                 # Configuration globale et utilitaires
│   ├── config/          # Configuration de l'API, thème
│   ├── constants/       # Constantes de l'application
│   ├── providers/       # Providers Riverpod globaux
│   ├── router/          # Navigation avec GoRouter
│   ├── services/        # Services globaux
│   ├── theme/           # Thème et styling
│   ├── widgets/         # Widgets réutilisables
│   └── utils/           # Fonctions utilitaires
│
├── features/            # Modules fonctionnels
│   ├── auth/            # Authentification
│   ├── baby/            # Gestion des bébés
│   ├── chatbot/         # Assistant IA
│   ├── home/            # Accueil
│   ├── menu/            # Menus et recettes
│   ├── messages/        # Messagerie avec pédiatres
│   ├── pediatre/        # Profils pédiatres
│   ├── subscription/    # Abonnements et paiements
│   └── admin/           # Panneau d'administration
│
└── main.dart           # Point d'entrée
```

Chaque feature suit le pattern :
```
feature/
├── data/               # Repositories et API calls
├── domain/             # Entities et use cases
└── presentation/       # Pages et widgets
```

---

## 🛠️ Stack technologique

| Catégorie | Technologies |
|-----------|--------------|
| **Framework** | Flutter 3.0+, Dart 3.0+ |
| **Backend** | Firebase (Authentication, Firestore, Storage) |
| **IA** | OpenAI GPT-4 / GPT-3.5-turbo |
| **État** | Riverpod 2.0+ |
| **Navigation** | GoRouter |
| **Stockage local** | Hive, SharedPreferences |
| **API** | Dio, HTTP |
| **Paiements** | Stripe |
| **Notifications** | Firebase Cloud Messaging, Local Notifications |
| **Permissions** | Permission Handler |
| **Assets** | Lottie (animations) |

---

## 📋 Prérequis

- **Flutter** : 3.0.0 ou supérieur
- **Dart** : 3.0.0 ou supérieur  
- **Node.js** : 18.0.0 ou supérieur (pour Firebase CLI)
- **Comptes Cloud** :
  - Compte [Firebase](https://firebase.google.com) gratuit
  - Compte [OpenAI](https://platform.openai.com) avec crédits
  - Compte [Stripe](https://stripe.com) (optionnel pour développement)

---

## 🚀 Installation et configuration

### 1️⃣ Cloner le projet

```bash
git clone https://github.com/yourusername/BabeZen.git
cd BabeZen
```

### 2️⃣ Installer les dépendances Flutter

```bash
flutter pub get
flutter pub global activate build_runner
```

### 3️⃣ Configuration Firebase

#### A. Configurer Firebase CLI

```bash
# Installer Firebase CLI
npm install -g firebase-tools

# Se connecter à Firebase
firebase login

# Initialiser le projet
flutterfire configure
```

#### B. Importer les fichiers Firebase

1. Accédez à [Firebase Console](https://console.firebase.google.com)
2. Créez un nouveau projet ou utilisez un existant
3. Téléchargez les fichiers de configuration :
   - `google-services.json` pour Android
   - `GoogleService-Info.plist` pour iOS
4. Placez-les au bon endroit dans le projet

#### C. Configurer Firestore et Storage

```bash
firebase deploy --only firestore:rules
firebase deploy --only storage:rules
```

### 4️⃣ Configuration OpenAI

1. Allez sur [OpenAI Platform](https://platform.openai.com)
2. Créez une nouvelle clé API
3. Créez un fichier `lib/core/config/api_config.dart` (si absent) :

```dart
class ApiConfig {
  static const String openaiApiKey = 'sk-your-actual-api-key-here';
  static const String openaiModel = 'gpt-3.5-turbo';
  static const int maxTokens = 2000;
  static const double temperature = 0.7;
}
```

⚠️ **Sécurité** : N'ajoutez JAMAIS votre clé API au contrôle de version. Utilisez les variables d'environnement :

```bash
flutter run --dart-define=OPENAI_API_KEY=sk-your-key
```

### 5️⃣ Configuration Stripe (optionnel)

Pour les paiements, consultez le guide complet : [STRIPE_INTEGRATION_GUIDE.md](STRIPE_INTEGRATION_GUIDE.md)

```bash
# Configurer les clés Stripe
# Voir STRIPE_INTEGRATION_GUIDE.md pour les détails
```

### 6️⃣ Lancer l'application

```bash
# Mode debug
flutter run

# Spécifier la plateforme
flutter run -d android    # Android
flutter run -d ios        # iOS
flutter run -d web        # Web
flutter run -d windows    # Windows
flutter run -d linux      # Linux
flutter run -d macos      # macOS
```

---

## ⚙️ Configuration avancée

### 🔒 Variables d'environnement

Créez un fichier `.env` pour les configurations sensibles :

```env
OPENAI_API_KEY=sk-your-key
FIREBASE_PROJECT_ID=your-project-id
STRIPE_PUBLIC_KEY=pk_your_key
```

Puis chargez-les avec un package comme `flutter_dotenv`.

### 🎨 Design

### Charte graphique
- **Couleurs principales** : Rose pastel (#FFB6C1), Vert menthe (#B4E7CE), Jaune doux (#FFF5BA)
- **Polices** : Poppins (titres), Inter (corps)
- **Style** : Interface douce, rassurante et accessible
- **Ton** : Bienveillant, professionnel et pédagogique

### Composants UI
- Widgets réutilisables dans `lib/core/widgets/`
- Thème personnalisé dans `lib/core/theme/`
- Animations et transitions fluides

---

## 📁 Structure détaillée du projet

```
BabeZen/
├── android/                    # Code natif Android
├── ios/                        # Code natif iOS
├── lib/
│   ├── main.dart              # Point d'entrée
│   ├── core/
│   │   ├── config/            # Configuration APIs
│   │   ├── constants/         # Constantes globales
│   │   ├── mocks/             # Mocks pour tests
│   │   ├── providers/         # Providers Riverpod
│   │   ├── router/            # Navigation GoRouter
│   │   ├── services/          # Services globaux
│   │   ├── theme/             # Thème Material
│   │   ├── utils/             # Utilitaires
│   │   └── widgets/           # Widgets réutilisables
│   └── features/
│       ├── admin/             # Panneau admin
│       ├── ai/                # Service IA OpenAI
│       ├── attribution/       # Attribution des repas
│       ├── auth/              # Authentification
│       ├── baby/              # Gestion profils bébés
│       ├── chatbot/           # Assistant IA textuel
│       ├── history/           # Historique
│       ├── home/              # Écran accueil
│       ├── menu/              # Menus et recettes
│       ├── messages/          # Messagerie
│       ├── pediatre/          # Gestion pédiatres
│       ├── profile/           # Profil utilisateur
│       ├── role_selection/    # Sélection rôle
│       ├── splash/            # Écran splash
│       └── subscription/      # Paiements & abonnements
├── test/
│   └── widget_test.dart       # Tests unitaires
├── assets/                     # Ressources
│   ├── animations/            # Fichiers Lottie
│   ├── fonts/                 # Polices personnalisées
│   ├── icons/                 # Icônes
│   └── images/                # Images
├── pubspec.yaml               # Dépendances Flutter
├── analysis_options.yaml      # Linter config
└── README.md                  # Ce fichier
```

---

## 🔐 Configuration des services

### Détails des fichiers de configuration
- [OPENAI_SETUP.md](OPENAI_SETUP.md) - Guide complet OpenAI
- [STRIPE_INTEGRATION_GUIDE.md](STRIPE_INTEGRATION_GUIDE.md) - Intégration Stripe
- [firebase.json](firebase.json) - Configuration Firebase

---

## 📊 Fonctionnalités avancées

### ✨ Notifications intelligentes
- ⏰ Rappels personnalisés de repas
- 📬 Notifications de nouveaux menus générés
- 💬 Alertes de messages des pédiatres
- 📲 Support FCM (Firebase Cloud Messaging)

### 🔌 Mode hors ligne
- 💾 Cache local complet avec Hive
- 🔄 Synchronisation automatique au retour en ligne
- 📝 Sauvegarde des brouillons
- ⚡ Performance optimisée

### 🔒 Sécurité renforcée
- 🛡️ Authentification Firebase sécurisée
- ✔️ Validation stricte des données
- 🔐 Chiffrement des communications sensibles
- 👤 Gestion des rôles et permissions

### 📈 Analytics et monitoring
- 📊 Suivi d'utilisation des features
- ⚙️ Monitoring de la performance
- 💹 Analyse des conversions
- 📉 Rapports de satisfaction utilisateur

---

## 🚀 Déploiement en production

### Build Android
```bash
# Build APK
flutter build apk --release

# Build App Bundle (Google Play)
flutter build appbundle --release
```

### Build iOS
```bash
# Build archive
flutter build ios --release

# Exporter pour TestFlight
# Utilisez Xcode ou xcrun pour créer l'IPA
```

### Build Web
```bash
# Build web optimisé
flutter build web --release

# Servir en local pour tester
cd build/web
python3 -m http.server 8000
```

### Checklist pré-déploiement
- [ ] Clés API sécurisées (variables d'environnement)
- [ ] Tous les tests passent (`flutter test`)
- [ ] Code analysé (`dart analyze`)
- [ ] Permissions vérifiées
- [ ] Images optimisées
- [ ] Versioning à jour dans `pubspec.yaml`

---

## 🧪 Tests

### Lancer tous les tests
```bash
flutter test
```

### Tests avec couverture
```bash
flutter test --coverage
```

### Tests spécifiques
```bash
flutter test test/widget_test.dart
```

---

## 🤝 Contribution

Les contributions sont les bienvenues! Pour contribuer à BabeZen :

1. **Fork** le projet
2. **Créez** une branche feature (`git checkout -b feature/AmazingFeature`)
3. **Commitez** vos changements (`git commit -m 'Add AmazingFeature'`)
4. **Pushez** vers la branche (`git push origin feature/AmazingFeature`)
5. **Ouvrez** une Pull Request

### Directives de contribution
- Suivez la structure Clean Architecture
- Écrivez des tests pour les nouvelles features
- Respectez les conventions de code Dart
- Commentez les fonctions complexes
- Mettez à jour la documentation

### Style de code
```bash
# Formater le code
dart format .

# Analyser le code
dart analyze lib/
```

---

## 🐛 Signaler un bug

Vous avez trouvé un bug? Consultez les [issues](https://github.com/yourusername/BabeZen/issues) ou [créez une nouvelle issue](https://github.com/yourusername/BabeZen/issues/new/choose).

**Modèle de rapport de bug :**
```
## Description du bug
Courte description du problème.

## Étapes pour reproduire
1. Aller à...
2. Cliquer sur...
3. Voir l'erreur...

## Comportement attendu
Ce qui devrait se passer.

## Captures d'écran
Si applicable, ajoutez des captures d'écran.

## Environnement
- Version Flutter: 
- Plateforme: (iOS/Android/Web)
- Appareil:
```

---

## 📚 Ressources et documentation

| Ressource | Lien |
|-----------|------|
| Flutter Docs | [flutter.dev](https://flutter.dev) |
| Firebase Docs | [firebase.google.com/docs](https://firebase.google.com/docs) |
| OpenAI Docs | [platform.openai.com/docs](https://platform.openai.com/docs) |
| Riverpod Guide | [riverpod.dev](https://riverpod.dev) |
| GoRouter Guide | [gorouter.dev](https://gorouter.dev) |
| Dart Effective | [dart.dev/guides/language/effective-dart](https://dart.dev/guides/language/effective-dart) |

---

## 📜 Licence

Ce projet est licencié sous la **MIT License** - voir le fichier [LICENSE](LICENSE) pour les détails.

---

## 💌 Support et contact

Avez-vous des questions ou besoin d'aide?

- 📧 **Email** : support@babezen.app
- 🐦 **Twitter** : [@BabeZenApp](https://twitter.com/babezen)
- 💬 **Discord** : [Rejoindre le serveur](https://discord.gg/babezen)
- 🌐 **Site web** : [www.babezen.app](https://www.babezen.app)

---

## 🙏 Remerciements

- ❤️ Merci à tous les contributeurs qui ont aidé ce projet à voir le jour
- 🎨 Merci aux designers pour le superbe UI/UX
- 🔧 Merci à la communauté Flutter pour le soutien
- 👨‍⚕️ Merci aux pédiatres consultants pour l'expertise médicale

---

## 🚀 Feuille de route

### Version 1.0 (Actuelle)
- ✅ Authentification utilisateur
- ✅ Gestion des profils bébés
- ✅ Génération de menus IA
- ✅ Chat assistant nutritionnel
- ✅ Messagerie avec pédiatres
- ✅ Système d'abonnement

### Version 1.1 (En cours)
- 🚧 Intégration Apple HealthKit
- 🚧 Export PDF des menus
- 🚧 Partage avec famille
- 🚧 Perfectionnements IA

### Version 1.2 (Planifié)
- 📋 Suivi des étapes motricité
- 📋 Intégration Google Fit
- 📋 Mode sombre complet
- 📋 Multi-langue complète

---

**BabeZen** - Parce que chaque bébé mérite le meilleur en matière de nutrition! 🌟👶💚

## 🔒 Sécurité et confidentialité

- Conformité RGPD
- Chiffrement des données sensibles
- Authentification sécurisée
- Respect de la vie privée

## 🤝 Contribution

1. Fork le projet
2. Créer une branche feature
3. Commiter les changements
4. Pousser vers la branche
5. Ouvrir une Pull Request

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier LICENSE pour plus de détails.

## 📞 Support

Pour toute question ou problème :
- Email : support@babynutrition.app
- Documentation : [docs.babynutrition.app](https://docs.babynutrition.app)
- Issues GitHub : [github.com/babynutrition/issues](https://github.com/babynutrition/issues)

## 🎯 Roadmap

### Version 1.1
- [ ] Notifications push
- [ ] Mode sombre
- [ ] Export des données
- [ ] Statistiques avancées

### Version 1.2
- [ ] Mode multilingue
- [ ] Intégration calendrier
- [ ] Rappels personnalisés
- [ ] Partage de menus

### Version 2.0
- [ ] Communauté de parents
- [ ] Contenu éducatif
- [ ] Jeux nutritionnels
- [ ] IA avancée

---

**Développé avec ❤️ pour les parents et leurs bébés**