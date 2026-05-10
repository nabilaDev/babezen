import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenAIService {
  static const String _apiKey = 'YOUR_OPENAI_API_KEY'; // À remplacer par votre clé API
  static const String _baseUrl = 'https://api.openai.com/v1/chat/completions';
  
  static Future<String> generateMenu(String prompt) async {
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
              'role': 'system',
              'content': 'Tu es un expert en nutrition infantile. Réponds UNIQUEMENT en JSON valide, sans texte supplémentaire.',
            },
            {
              'role': 'user',
              'content': prompt,
            }
          ],
          'max_tokens': 2000,
          'temperature': 0.7,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        throw Exception('Erreur API OpenAI: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur OpenAI: $e');
      rethrow;
    }
  }
}
