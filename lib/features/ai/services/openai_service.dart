import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenAIService {
  static const String _apiKey = 'your-openai-api-key'; // À remplacer par votre clé API
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';
  
  Future<Map<String, dynamic>> generateMenu({
    required int ageInMonths,
    required double weight,
    required List<String> allergies,
    required DateTime date,
  }) async {
    try {
      final prompt = _buildPrompt(ageInMonths, weight, allergies, date);
      
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content': 'Tu es un nutritionniste pédiatrique expert. Génère des menus adaptés aux bébés tunisiens avec des ingrédients locaux disponibles.',
            },
            {
              'role': 'user',
              'content': prompt,
            }
          ],
          'temperature': 0.7,
          'max_tokens': 1500,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        return _parseMenuResponse(content);
      } else {
        throw Exception('Erreur API OpenAI: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur lors de la génération du menu: $e');
    }
  }
  
  Future<String> generateChatbotResponse(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'user',
              'content': prompt,
            }
          ],
          'temperature': 0.7,
          'max_tokens': 300,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        throw Exception('Erreur API OpenAI: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur lors de la génération de la réponse: $e');
    }
  }
  
  String _buildPrompt(int ageInMonths, double weight, List<String> allergies, DateTime date) {
    final allergiesText = allergies.isEmpty ? 'Aucune allergie connue' : allergies.join(', ');
    
    return '''
Génère un menu quotidien pour un bébé avec ces informations:
- Âge: $ageInMonths mois
- Poids: $weight kg
- Allergies: $allergiesText
- Date: ${date.day}/${date.month}/${date.year}

Structure requise (JSON):
{
  "petit_dejeuner": {
    "nom": "Nom du plat",
    "ingredients": ["ingrédient1", "ingrédient2"],
    "preparation": "Instructions de préparation",
    "calories": 150
  },
  "dejeuner": {
    "nom": "Nom du plat",
    "ingredients": ["ingrédient1", "ingrédient2"],
    "preparation": "Instructions de préparation",
    "calories": 200
  },
  "gouter": {
    "nom": "Nom du plat",
    "ingredients": ["ingrédient1", "ingrédient2"],
    "preparation": "Instructions de préparation",
    "calories": 100
  },
  "diner": {
    "nom": "Nom du plat",
    "ingredients": ["ingrédient1", "ingrédient2"],
    "preparation": "Instructions de préparation",
    "calories": 180
  },
  "conseils_du_jour": "Conseil nutritionnel adapté à l'âge"
}

Règles importantes:
- Adapté à l'âge (texture, quantité)
- Varié et équilibré
- Éviter strictement les allergènes: $allergiesText
- Portions réalistes pour $ageInMonths mois
- Recettes simples (max 30 min)
- Ingrédients disponibles en Tunisie
- Respecter les traditions culinaires tunisiennes
- Inclure des fruits et légumes de saison
- Équilibrer protéines, glucides et lipides
''';
  }
  
  Map<String, dynamic> _parseMenuResponse(String content) {
    try {
      // Extraire le JSON de la réponse
      final jsonStart = content.indexOf('{');
      final jsonEnd = content.lastIndexOf('}') + 1;
      
      if (jsonStart == -1 || jsonEnd == -1) {
        throw Exception('Format de réponse invalide');
      }
      
      final jsonString = content.substring(jsonStart, jsonEnd);
      final menuData = jsonDecode(jsonString);
      
      // Calculer le total des calories
      int totalCalories = 0;
      for (final meal in ['petit_dejeuner', 'dejeuner', 'gouter', 'diner']) {
        final calories = menuData[meal]['calories'];
        if (calories is int) {
          totalCalories += calories;
        } else if (calories is double) {
          totalCalories += calories.toInt();
        }
      }
      menuData['total_calories'] = totalCalories;
      
      return menuData;
    } catch (e) {
      // En cas d'erreur de parsing, retourner un menu par défaut
      return _getDefaultMenu();
    }
  }
  
  Map<String, dynamic> _getDefaultMenu() {
    return {
      'petit_dejeuner': {
        'nom': 'Bouillie de céréales',
        'ingredients': ['Céréales pour bébé', 'Lait maternisé'],
        'preparation': 'Mélanger les céréales avec le lait tiède',
        'calories': 120
      },
      'dejeuner': {
        'nom': 'Purée de légumes',
        'ingredients': ['Carottes', 'Pommes de terre', 'Courgettes'],
        'preparation': 'Cuire les légumes à la vapeur et mixer',
        'calories': 150
      },
      'gouter': {
        'nom': 'Compote de fruits',
        'ingredients': ['Pomme', 'Banane'],
        'preparation': 'Mixer les fruits bien mûrs',
        'calories': 80
      },
      'diner': {
        'nom': 'Soupe de légumes',
        'ingredients': ['Légumes variés', 'Bouillon de légumes'],
        'preparation': 'Cuire et mixer les légumes dans le bouillon',
        'calories': 100
      },
      'conseils_du_jour': 'Assurez-vous que votre bébé boit suffisamment d\'eau entre les repas.',
      'total_calories': 450
    };
  }
}