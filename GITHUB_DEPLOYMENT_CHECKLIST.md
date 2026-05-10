# ✅ Checklist pré-déploiement GitHub - BabeZen

Voici une checklist complète pour vérifier que tout est prêt avant de pousser le projet sur GitHub.

---

## 📋 Avant le premier push

### 🔐 Sécurité et secrets
- [ ] Aucune clé API en code source
- [ ] Aucun token hardcodé
- [ ] `.env` est dans `.gitignore`
- [ ] `.env.example` contient les templates
- [ ] Firebase credentials ne sont pas en plaintext
- [ ] Toutes les clés sont en variables d'environnement

### 📖 Documentation
- [ ] `README.md` complété et actualisé
- [ ] `GETTING_STARTED.md` présent et clair
- [ ] `CONTRIBUTING.md` présent
- [ ] `CHANGELOG.md` actualisé pour v1.0.0
- [ ] `CODE_OF_CONDUCT.md` présent
- [ ] `SECURITY.md` présent
- [ ] `LICENSE` présent (MIT)
- [ ] `RENAMING_GUIDE.md` présent

### 🤖 Configuration GitHub
- [ ] `.github/ISSUE_TEMPLATE/bug_report.md` présent
- [ ] `.github/ISSUE_TEMPLATE/feature_request.md` présent
- [ ] `.github/ISSUE_TEMPLATE/documentation.md` présent
- [ ] `.github/pull_request_template.md` présent

### 🛠️ Code et qualité
- [ ] `dart analyze lib/` - Zéro warning
- [ ] `dart format .` - Code formaté
- [ ] `flutter test` - Tous les tests passent
- [ ] pas d'erreurs de compilation
- [ ] Aucun TODO/FIXME critique
- [ ] Commentaires sont à jour

### 📦 Dépendances
- [ ] `pubspec.yaml` est logique
- [ ] Version correcte en `version: 1.0.0+1`
- [ ] Toutes les dépendances sont utilisées
- [ ] `flutter pub outdated` ne montre pas d'alerts critiques

### 📁 Structure du projet
- [ ] Pas de fichiers secrets dans le code
- [ ] `build/` et `.dart_tool/` ne sont pas commités
- [ ] `android/app/google-services.json` n'existe pas (à générer)
- [ ] `ios/GoogleService-Info.plist` n'existe pas (à générer)
- [ ] Tous les `*.iml` sont dans `.gitignore`

### 🔗 Configuration du contenu
- [ ] Remplacez `yourusername` par votre username GitHub
- [ ] Remplacez `ORIGINAL_OWNER` par le vôtre
- [ ] URLs Discord/Twitter/Email sont correctes
- [ ] URLs du site web sont correctes

---

## 🚀 Premier push

### Configuration Git
```bash
# Vérifiez que git est configuré
git config --global user.name "Votre Nom"
git config --global user.email "votre@email.com"

# Vérifiez le statut
git status
```

### Initialiser le repo
```bash
# Si c'est un nouveau repo
git init

# Ajouter tous les fichiers
git add .

# Créer le premier commit
git commit -m "chore: initial commit - BabeZen project restructuring"

# Vérifier les branches
git branch -a
```

### Créer le repository sur GitHub
- [ ] Allez sur https://github.com/new
- [ ] Créez un room nommé `BabeZen` (case-sensitive)
- [ ] Optionnel: Ajoutez une description
- [ ] Optionnel: Sélectionnez "Public" pour open source
- [ ] Ne créez PAS de README (vous en avez déjà un)

### Pousser le code
```bash
# Ajouter l'origin
git remote add origin https://github.com/VOTRE_USERNAME/BabeZen.git

# Vérifier
git remote -v

# Changer la branche par défaut
git branch -M main

# Premier push
git push -u origin main
```

---

## 📊 Après le premier push

### Configurer GitHub
- [ ] Ajouter une description au repo
- [ ] Ajouter un logo/image
- [ ] Ajouter des topics (`flutter`, `ai`, `nutrition`, `firebase`)
- [ ] Activer les discussions
- [ ] Configurer les actions

### Protéger les branches
- [ ] Allez dans **Settings > Branches**
- [ ] Ajouter une règle pour `main`
- [ ] Requérir les révues avant merge
- [ ] Requérir la réussite des tests

### Configurer les labels
- [ ] Créez les labels personnalisés:
  - `bug` - Pour les rapports de bugs
  - `feature` - Pour les demandes de feature
  - `documentation` - Pour les améliorations doc
  - `help-wanted` - Pour les contributeurs externes
  - `good-first-issue` - Pour débuter

### Ajouter des badges au README
```markdown
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![GitHub release](https://img.shields.io/github/release/yourusername/BabeZen.svg)](https://github.com/yourusername/BabeZen/releases)
[![Flutter Version](https://img.shields.io/badge/Flutter-3.0%2B-blue.svg)](https://flutter.dev)
[![Build Status](https://img.shields.io/github/workflow/status/yourusername/BabeZen/CI/main)](https://github.com/yourusername/BabeZen/actions)
```

---

## 🔄 Processus continu

### Maintenance mensuelle
- [ ] Exécutez `flutter pub outdated`
- [ ] Mettez à jour les dépendances critiques
- [ ] Vérifiez les dépendances non utilisées
- [ ] Mettez à jour le CHANGELOG

### Sécurité
- [ ] Vérifiez les alertes Dependabot
- [ ] Mettez à jour les packages de sécurité
- [ ] Auditez les dépendances publinées
- [ ] Revérifiez la config `.env`

### Communication
- [ ] Postez les mises à jour sur Twitter
- [ ] Mettez à jour le Discord
- [ ] Répondez aux issues et PRs
- [ ] Merciez les contributeurs

---

## 🆘 En cas de problème

### Le push échoue
```bash
# Si la branche existe déjà
git pull origin main
git push origin main

# Si authentification échoue
git credential-osxkeychain erase
# ou
git credential reject https://github.com
```

### Fichiers sensibles poussés par accident
```bash
# Supprimer du historique
git rm --cached .env
git commit -m "Remove .env file"
git push origin main

# Puis dans GitHub, supprimer le secret du cache
```

### Besoin de rebase
```bash
git fetch origin
git rebase origin/main
git push -f origin main
```

---

## 📋 Checklist finale

- [ ] ✅ Tous les secrets sont sécurisés
- [ ] ✅ Documentation est complète
- [ ] ✅ Tests passent
- [ ] ✅ Code est formaté
- [ ] ✅ GitHub est configuré
- [ ] ✅ Branches sont protégées
- [ ] ✅ Labels sont créés
- [ ] ✅ Badges sont ajoutés
- [ ] ✅ Premier push a réussi
- [ ] ✅ URL GitHub est correcte

---

## 🎉 Félicitations!

Votre projet **BabeZen** est maintenant sur GitHub! 🌟

### Maintenant, continuez à:
1. 📢 Promouvoir le projet
2. 👥 Inviter les contributeurs
3. 📚 Maintenir la documentation
4. 🐛 Gérer les issues
5. ⭐ Collecter les stars

---

**Bonne chance! Et merci d'avoir créé un projet open source! 💚**
