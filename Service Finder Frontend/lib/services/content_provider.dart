import 'dart:convert';
import 'package:cat_image_app/constants/base_url.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ContentProvider with ChangeNotifier {
  Map<String, String> _texts = {};

  String _language = 'en';

  Map<String, String> get texts => _texts;

  String get language => _language;

  Future<void> fetchContent(String lang) async {
    final url = Uri.parse('$BASE_URL/content/$lang');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _texts = {for (var item in data['texts']) item['key']: item['value']};

      _language = lang;
      notifyListeners();
    } else {
      throw Exception('Failed to load content');
    }
  }

  String getText(String key) => _texts[key] ?? key;
}
