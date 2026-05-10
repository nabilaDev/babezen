# 🚀 Guide de démarrage rapide - BabeZen

Bienvenue dans BabeZen! Ce guide vous aidera à mettre en place le projet en 5 minutes.

---

## ⚡ Installation rapide (5 minutes)

### 1️⃣ Cloner le projet
```bash
git clone https://github.com/yourusername/BabeZen.git
cd BabeZen
```

### 2️⃣ Installer Flutter (si non fait)
```bash
# Télécharger depuis https://flutter.dev/docs/get-started/install
flutter doctor

# Vous devriez voir des ✅ verts
```

### 3️⃣ Installer les dépendances
```bash
flutter pub get
```

### 4️⃣ Configurer Firebase
```bash
# Installer Firebase CLI
npm install -g firebase-tools

# Se connecter
firebase login

# Configurer le projet
flutterfire configure
```

### 5️⃣ Configurer OpenAI (optionnel)
Créez un fichier `.env`:
```bash
cp .env.example .env
# Éditez .env et remplissez OPENAI_API_KEY
```

### 6️⃣ Lancer l'application
```bash
flutter run
```

✅ **C'est fait!** L'application devrait s'ouvrir sur votre appareil/émulateur.

---

## 📱 Développement par plateforme

### Android
```bash
flutter run -d android
# ou sur un device spécifique
adb devices
flutter run -d <device-id>
```

### iOS
```bash
flutter run -d ios
# Vous devez avoir un Mac et Xcode installé
```

### Web
```bash
flutter run -d web
# Ouvre dans votre navigateur par défaut
```

### Windows/MacOS
```bash
flutter run -d windows
flutter run -d macos
```

---

## 🛠️ Commandes utiles

### Nettoyer et reconstruire
```bash
flutter clean
flutter pub get
flutter pub global run build_runner build
```

### Analyser le code
```bash
dart analyze lib/
```

### Formater le code
```bash
dart format .
```

### Lancer les tests
```bash
flutter test
flutter test --coverage  # Avec couverture
```

### Build pour production
```bash
# APK Android
flutter build apk --release

# App Bundle Android
flutter build appbundle --release

# iOS
flutter build ios --release

# Web
flutter build web --release
```

---

## 🔍 Dépannage courant

### "CocoaPods not installed" (macOS/iOS)
```bash
sudo gem install cocoapods
cd ios
pod install
cd ..
```

### "Android license status unknown"
```bash
flutter doctor --android-licenses
# Acceptez les licences
```

### "pub get timed out"
```bash
flutter pub get --verbose
# Ou réessayez après quelques minutes
```

### "Firebase initialization failed"
- Vérifiez que `flutterfire configure` a été exécuté
- Assurez-vous que `google-services.json` existe

### "OpenAI API key not found"
```bash
# Vérifiez que .env existe et contient la clé
cat .env | grep OPENAI

# Ou lancez avec
flutter run --dart-define=OPENAI_API_KEY=sk-your-key
```

---

## 📚 Ressources

| Ressource | Lien |
|-----------|------|
| README complet | [README.md](README.md) |
| Guide de contribution | [CONTRIBUTING.md](CONTRIBUTING.md) |
| Configuration OpenAI | [OPENAI_SETUP.md](OPENAI_SETUP.md) |
| Configuration Stripe | [STRIPE_INTEGRATION_GUIDE.md](STRIPE_INTEGRATION_GUIDE.md) |
| Guide de sécurité | [SECURITY.md](SECURITY.md) |
| Flutter Docs | [flutter.dev](https://flutter.dev) |

---

## 🎯 Prochaines étapes

1. ✅ Explorez le code dans `lib/features/`
2. ✅ Lisez [CONTRIBUTING.md](CONTRIBUTING.md) si vous voulez contribuer
3. ✅ Rejoignez notre [Discord](https://discord.gg/babezen)
4. ✅ Signalez les bugs via [Issues](https://github.com/yourusername/BabeZen/issues)

---

## 💡 Tips & Tricks

### Hot Reload
```bash
# Appuyez sur 'r' dans le terminal pendant flutter run
r  # Hot reload
R  # Hot restart
```

### Débugger
```bash
# Ajouter un breakpoint dans VS Code
# Puis appuyer sur 'D' pour attacher le debugger
```

### Performance
```bash
# Profiler la performance
flutter run --profile

# Tracer les performances
flutterfire analyze --profile
```

---

## ❓ Questions?

- 📧 Email: support@babezen.app
- 💬 Discord: [Rejoindre](https://discord.gg/babezen)
- 🐦 Twitter: [@BabeZenApp](https://twitter.com/babezen)
- 📖 Docs: [babezen.app](https://babezen.app)

---

**Bienvenue à bord! Rendez-nous visite bientôt! 🌟**

Pour plus de détails, consultez le [README.md](README.md) complet.
