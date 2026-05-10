class AppConstants {
  // URLs et API
  static const String openaiApiUrl = 'https://api.openai.com/v1/chat/completions';
  static const String firebaseStorageUrl = 'gs://your-project-id.appspot.com';
  
  // Limites et contraintes
  static const int maxBabiesPerUser = 5;
  static const int maxMenuHistoryDays = 30;
  static const int maxChatMessages = 100;
  static const int maxFileSize = 5 * 1024 * 1024; // 5MB
  
  // Âges et poids
  static const int minBabyAgeMonths = 6;
  static const int maxBabyAgeMonths = 36;
  static const double minBabyWeight = 3.0;
  static const double maxBabyWeight = 25.0;
  
  // Allergies communes
  static const List<String> commonAllergies = [
    'Lait de vache',
    'Œufs',
    'Arachides',
    'Noix',
    'Soja',
    'Blé',
    'Poisson',
    'Crustacés',
    'Sésame',
    'Moutarde',
  ];
  
  // Plans d'abonnement
  static const Map<String, double> subscriptionPrices = {
    'monthly': 15.0,
    'yearly': 150.0,
  };
  
  // Commission pédiatre
  static const double pediatreCommissionRate = 0.1; // 10%
  
  // Notifications
  static const int notificationDelayMinutes = 30;
  static const int maxNotificationsPerDay = 5;
  
  // Cache et stockage
  static const int cacheExpirationHours = 24;
  static const int maxCacheSize = 100 * 1024 * 1024; // 100MB
  
  // Validation
  static const int minPasswordLength = 8;
  static const int maxNameLength = 50;
  static const int maxMessageLength = 1000;
  
  // UI
  static const double defaultPadding = 16.0;
  static const double cardRadius = 16.0;
  static const double buttonRadius = 12.0;
  
  // Animations
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration splashDuration = Duration(seconds: 3);
  
  // Erreurs
  static const String networkErrorMessage = 'Erreur de connexion internet';
  static const String serverErrorMessage = 'Erreur du serveur';
  static const String unknownErrorMessage = 'Une erreur inattendue s\'est produite';
}