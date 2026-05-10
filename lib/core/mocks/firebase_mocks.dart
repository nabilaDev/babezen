// Mock implementations for Firebase services
// This allows the app to run without Firebase for testing

import 'package:flutter/material.dart';

// Mock Auth Service
class MockAuthService {
  static bool _isLoggedIn = false;
  static String? _currentUser;

  static Future<bool> signInWithEmailAndPassword(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    _isLoggedIn = true;
    _currentUser = email;
    return true;
  }

  static Future<bool> signUpWithEmailAndPassword(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1));
    _isLoggedIn = true;
    _currentUser = email;
    return true;
  }

  static Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _isLoggedIn = false;
    _currentUser = null;
  }

  static bool get isLoggedIn => _isLoggedIn;
  static String? get currentUser => _currentUser;
}

// Mock Firestore Service
class MockFirestoreService {
  static final Map<String, dynamic> _data = {};

  static Future<void> addDocument(String collection, Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _data[collection] = _data[collection] ?? [];
    (_data[collection] as List).add(data);
  }

  static Future<List<Map<String, dynamic>>> getDocuments(String collection) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List<Map<String, dynamic>>.from(_data[collection] ?? []);
  }

  static Future<void> updateDocument(String collection, String docId, Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Mock implementation
  }

  static Future<void> deleteDocument(String collection, String docId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Mock implementation
  }
}

// Mock Storage Service
class MockStorageService {
  static Future<String> uploadFile(String path, List<int> data) async {
    await Future.delayed(const Duration(seconds: 2));
    return 'https://mock-storage-url.com/$path';
  }

  static Future<void> deleteFile(String path) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}

// Mock Messaging Service
class MockMessagingService {
  static Future<String?> getToken() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return 'mock-fcm-token-12345';
  }

  static Future<void> subscribeToTopic(String topic) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  static Future<void> unsubscribeFromTopic(String topic) async {
    await Future.delayed(const Duration(milliseconds: 300));
  }
}

// Mock OpenAI Service
class MockOpenAIService {
  static Future<Map<String, dynamic>> generateMenu({
    required int ageInMonths,
    required List<String> allergies,
    required String preferences,
  }) async {
    await Future.delayed(const Duration(seconds: 2)); // Simulate API call
    
    return {
      'id': 'mock-menu-${DateTime.now().millisecondsSinceEpoch}',
      'date': DateTime.now().toIso8601String(),
      'ageInMonths': ageInMonths,
      'allergies': allergies,
      'preferences': preferences,
      'meals': {
        'petit_dejeuner': {
          'name': 'Bouillie de riz aux fruits',
          'ingredients': ['Riz', 'Pomme', 'Banane'],
          'instructions': 'Mixer le riz cuit avec les fruits',
          'calories': 120,
          'prepTime': 15,
        },
        'dejeuner': {
          'name': 'Purée de légumes verts',
          'ingredients': ['Épinards', 'Courgette', 'Pomme de terre'],
          'instructions': 'Cuire et mixer les légumes',
          'calories': 180,
          'prepTime': 20,
        },
        'gouter': {
          'name': 'Compote de pomme',
          'ingredients': ['Pomme', 'Eau'],
          'instructions': 'Cuire la pomme et mixer',
          'calories': 80,
          'prepTime': 10,
        },
        'diner': {
          'name': 'Soupe de légumes',
          'ingredients': ['Carotte', 'Courgette', 'Tomate'],
          'instructions': 'Cuire et mixer les légumes',
          'calories': 150,
          'prepTime': 25,
        },
      },
      'totalCalories': 530,
      'generatedAt': DateTime.now().toIso8601String(),
      'source': 'mock-ai',
    };
  }

  static Future<String> generateChatResponse(String message) async {
    await Future.delayed(const Duration(seconds: 1));
    
    final responses = [
      "C'est une excellente question ! Pour un bébé de cet âge, je recommande...",
      "Je comprends votre préoccupation. Voici mes conseils nutritionnels...",
      "C'est normal de s'inquiéter. Voici ce que je peux vous suggérer...",
      "Excellente question ! Voici mes recommandations basées sur l'âge de votre bébé...",
    ];
    
    return responses[DateTime.now().millisecond % responses.length];
  }
}
