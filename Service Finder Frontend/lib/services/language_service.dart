import 'dart:convert';
import 'package:cat_image_app/constants/base_url.dart';
import 'package:http/http.dart' as http;

class LanguageService {
  static Future<List<Map<String, String>>> fetchLanguages() async {
    final response = await http.get(
      Uri.parse('$BASE_URL/languages'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> codes = data['supported_languages'];

      return codes.map<Map<String, String>>((code) {
        return {
          'code': code.toString(),
          'name': code.toString().toUpperCase(), 
        };
      }).toList();
    } else {
      throw Exception('Failed to load languages');
    }
  }
}
