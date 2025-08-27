import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cat_image_app/screens/main_screen.dart';
import 'package:cat_image_app/screens/welcome_screen.dart';
import 'package:cat_image_app/theme_provider.dart';
import 'package:cat_image_app/services/content_provider.dart';
import 'package:cat_image_app/services/language_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  String? lang = prefs.getString('language_code');

  if (lang == null) {
    final deviceLang = PlatformDispatcher.instance.locale.languageCode;
    try {
      final languageList = await LanguageService.fetchLanguages();
      final supportedCodes = languageList.map((lang) => lang['code']).toList();
      lang = supportedCodes.contains(deviceLang) ? deviceLang : supportedCodes.first;
    } catch (e) {
      lang = 'en'; 
    }
  }

  final String? token = prefs.getString('auth_token');
  final int? userId = prefs.getInt('user_id');
  final String? userName = prefs.getString('user_name');
  final String? userEmail = prefs.getString('user_email');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => ContentProvider()..fetchContent(lang!),
        ),
      ],
      child: MyApp(
        isLoggedIn: token != null && userId != null && userName != null && userEmail != null,
        userId: userId,
        userName: userName,
        userEmail: userEmail,
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final int? userId;
  final String? userName;
  final String? userEmail;

  const MyApp({
    super.key,
    required this.isLoggedIn,
    this.userId,
    this.userName,
    this.userEmail,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final contentProvider = Provider.of<ContentProvider>(context);

    return MaterialApp(
      title: 'Service Finder',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: themeProvider.themeMode,
      home: isLoggedIn
          ? MainScreen(userId: userId!, userName: userName!, userEmail: userEmail!)
          : const WelcomeScreen(),
      locale: Locale(contentProvider.language),
    );
  }
}
