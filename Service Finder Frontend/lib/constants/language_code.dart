import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cat_image_app/services/language_service.dart';


Future<String> getResolvedLanguageCode() async {
  final prefs = await SharedPreferences.getInstance();
  String? langCode = prefs.getString('language_code');

  if (langCode == null) {
    try {
      final deviceLang = PlatformDispatcher.instance.locale.languageCode;
      final languageList = await LanguageService.fetchLanguages();
      final supportedCodes = languageList.map((lang) => lang['code']).toList();

      langCode = supportedCodes.contains(deviceLang)
          ? deviceLang
          : supportedCodes.first;

      // ✅ Force unwrap after logic guarantees it's not null
      await prefs.setString('language_code', langCode!);
    } catch (e) {
      langCode = 'en';
      await prefs.setString('language_code', langCode);
    }
  }

  return langCode;
}

