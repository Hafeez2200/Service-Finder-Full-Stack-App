import 'dart:convert';

import 'package:cat_image_app/constants/base_url.dart';
import 'package:http/http.dart' as http;

class ApiService {
  
  static Future<List<Map<String, dynamic>>> fetchCities(String langCode) async {
    final response = await http.get(Uri.parse('$BASE_URL/cities/$langCode'));

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(body['cities']);
    } else {
      throw Exception('Failed to load cities');
    }
  }
}
