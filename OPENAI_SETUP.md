# Configuration OpenAI pour la génération de menus

## 🚀 Configuration de l'API OpenAI

### 1. Obtenir une clé API OpenAI

1. Allez sur [OpenAI Platform](https://platform.openai.com/)
2. Créez un compte ou connectez-vous
3. Allez dans "API Keys" dans le menu
4. Cliquez sur "Create new secret key"
5. Copiez la clé générée

### 2. Configuration dans l'application

1. Ouvrez le fichier `lib/core/config/api_config.dart`
2. Remplacez `YOUR_OPENAI_API_KEY` par votre vraie clé API :

```dart
class ApiConfig {
  static const String openaiApiKey = 'sk-your-actual-api-key-here';
  // ... reste de la configuration
}
```

### 3. Modèles disponibles

- **gpt-3.5-turbo** (recommandé) : Plus rapide et moins cher
- **gpt-4** : Plus intelligent mais plus cher
- **gpt-4-turbo** : Équilibre entre performance et coût

### 4. Paramètres de génération

Vous pouvez ajuster ces paramètres dans `api_config.dart` :

- `maxTokens` : Nombre maximum de tokens (2000 par défaut)
- `temperature` : Créativité (0.0 = déterministe, 1.0 = très créatif)

### 5. Coûts estimés

- **gpt-3.5-turbo** : ~$0.002 par 1K tokens
- **gpt-4** : ~$0.03 par 1K tokens
- Un menu complet coûte environ $0.01-0.05

### 6. Sécurité

⚠️ **Important** : Ne commitez jamais votre clé API dans le code source !

Pour la production, utilisez des variables d'environnement :

```dart
static const String openaiApiKey = String.fromEnvironment('OPENAI_API_KEY');
```

### 7. Test de l'intégration

1. Lancez l'application
2. Allez dans "Mes menus" → "Générer"
3. Configurez les préférences
4. Cliquez sur "🤖 Générer le menu"
5. L'IA devrait générer un menu personnalisé !

### 8. Fallback

Si l'API OpenAI n'est pas disponible, l'application utilise automatiquement des données simulées pour assurer le fonctionnement.

## 🎯 Fonctionnalités IA

- **Menus personnalisés** selon l'âge de l'enfant
- **Respect des allergies** et intolérances
- **Variété des repas** chaque jour
- **Conseils nutritionnels** adaptés
- **Liste de courses** automatique
- **Informations nutritionnelles** détaillées

## 🔧 Dépannage

### Erreur "Invalid API Key"
- Vérifiez que votre clé API est correcte
- Assurez-vous d'avoir des crédits sur votre compte OpenAI

### Erreur "Rate Limit"
- Attendez quelques minutes avant de réessayer
- Considérez passer à un plan payant OpenAI

### Erreur "Model not found"
- Vérifiez que le modèle spécifié existe
- Essayez avec `gpt-3.5-turbo` qui est plus stable

## 📞 Support

Si vous rencontrez des problèmes :
1. Vérifiez les logs dans la console
2. Testez votre clé API sur [OpenAI Playground](https://platform.openai.com/playground)
3. Consultez la [documentation OpenAI](https://platform.openai.com/docs)
