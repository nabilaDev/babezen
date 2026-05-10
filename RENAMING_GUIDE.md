# 📝 Guide de renommage de Baby Nutrition App → BabeZen

Ce document documente les changements effectués lors du renommage du projet.

## ✅ Changements effectués

### 1. Fichiers principaux
- ✅ `pubspec.yaml` : Nom du package changé de `baby_nutrition_app` à `babezen`
- ✅ `lib/main.dart` : Titre de l'app changé de `Baby Nutrition` à `BabeZen`
- ✅ `README.md` : Documentation renommée et amplifiée pour BabeZen
- ✅ `build_config.md` : Référence mise à jour

### 2. Notes importantes

#### Pour les développeurs
- Le nom du package dans `pubspec.yaml` est `babezen` (en minuscules, sans underscores)
- Le nom d'affichage dans l'app est `BabeZen`
- Les noms de dossiers de features restent inchangés (e.g., `baby`, `chatbot`, etc.)

#### Fichiers à vérifier manuellement
- [ ] `firebase.json` - Vérifier le `projectId` Firebase
- [ ] `android/app/build.gradle.kts` - Vérifier `applicationId`
- [ ] `ios/Runner/Info.plist` - Vérifier le bundle identifier
- [ ] `web/index.html` - Mettre à jour le titre de la page si nécessaire
- [ ] Fichiers `.iml` - Renommer si nécessaire pour IDE

### 3. Fichiers à renommer (optionnel mais recommandé)
```bash
# Si vous utilisez Android Studio / IntelliJ
mv baby_nutrition_app.iml babezen.iml
mv android/baby_nutrition_app_android.iml android/babezen_android.iml
```

### 4. Configuration des ID natifs

Pour un builds en production, mettez à jour les identifiants:

**Android** (`android/app/build.gradle.kts`):
```kotlin
applicationId = "app.babezen.app"  // ou votre domaine
```

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>CFBundleIdentifier</key>
<string>app.babezen.app</string>  <!-- ou votre domaine -->
```

**Web** (`web/index.html`):
```html
<title>BabeZen - Nutrition Intelligente pour Bébés</title>
```

### 5. Configuration Firebase

Si vous avez des références au projet Firebase, assurez-vous que:
- Le `projectId` dans `firebase.json` correspond à votre projet Firebase
- Les fichiers de configuration (`google-services.json`, `GoogleService-Info.plist`) sont à jour

### 6. Déploiement et publication

Lors de la publication sur les app stores:

**Google Play (Android)**:
- Application name: `BabeZen`
- Package name: `app.babezen.app` (ou votre domaine)

**Apple App Store (iOS)**:
- App name: `BabeZen`
- Bundle ID: `app.babezen.app` (ou votre domaine)

## 🔄 Redémarrage après renommage

Après ces changements, redémarrez le projet:

```bash
flutter clean
flutter pub get
flutter run
```

## 📋 Checklist de vérification

- [ ] App Title affiche "BabeZen"
- [ ] `pubspec.yaml` utilise `babezen`
- [ ] Pas de références à "baby_nutrition_app" en code
- [ ] Firebase project ID est correct
- [ ] Tests passent (`flutter test`)
- [ ] App fonctionne en debug
- [ ] App fonctionne en release

## ⚠️ Points d'attention

**DO NOT FORGET:**
- Les clés API (OpenAI, Stripe) sont sécurisées
- Pas de secrets dans le code source
- Utilisez les variables d'environnement pour les configurations sensibles

## 📚 Ressources

- [Flutter Package Naming](https://dart.dev/guides/libraries/create-library-packages#pubspec)
- [Firebase Console](https://console.firebase.google.com)
- [App Store Connect](https://appstoreconnect.apple.com)
- [Google Play Console](https://play.google.com/console)

---

**Version**: 1.0  
**Date**: 2024  
**Projet**: BabeZen
