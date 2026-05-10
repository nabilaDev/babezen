class ApiConfig {
  // Remplacez par votre clé API OpenAI
  // Obtenez votre clé sur https://platform.openai.com/api-keys
  static const String openaiApiKey = 'YOUR_OPENAI_API_KEY';
  
  // URL de l'API OpenAI
  static const String openaiBaseUrl = 'https://api.openai.com/v1/chat/completions';
  
  // Modèle à utiliser
  static const String openaiModel = 'gpt-3.5-turbo';
  
  // Paramètres de génération
  static const int maxTokens = 4000; // Augmenté pour les menus complets avec culture tunisienne
  static const double temperature = 0.7; // Équilibre entre créativité et cohérence
}

