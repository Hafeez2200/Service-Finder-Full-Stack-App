import 'package:cat_image_app/constants/language_code.dart';
import 'package:cat_image_app/screens/login_screen.dart';
import 'package:cat_image_app/services/content_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchTexts();
  }

  Future<void> fetchTexts() async {
    try {
      final langCode =
          await getResolvedLanguageCode();
      await Provider.of<ContentProvider>(
        context,
        listen: false,
      ).fetchContent(langCode);
      setState(() => isLoading = false);
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load content from server.';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = Provider.of<ContentProvider>(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = isDark ? Colors.black : const Color(0xFFF0F0F0);
    final headerColor = isDark ? theme.primaryColor : const Color(0xFF6C63FF);
    final cardColor = theme.cardColor;
    final textColor = theme.textTheme.bodyLarge?.color;
    final subtitleColor = isDark ? Colors.grey[400] : const Color(0xFF777777);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              : Stack(
                  children: [
                    // Top Background
                    Container(
                      width: double.infinity,
                      height: MediaQuery.sizeOf(context).height / 1.6,
                      decoration: BoxDecoration(
                        color: headerColor,
                        borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(70),
                        ),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/images/welcome_screen.png',
                        ),
                      ),
                    ),

                    // Bottom Background Layer
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: double.infinity,
                        height: MediaQuery.sizeOf(context).height / 2.66,
                        color: headerColor,
                      ),
                    ),

                    // Bottom Foreground Card
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        width: double.infinity,
                        height: MediaQuery.sizeOf(context).height / 2.66,
                        padding: const EdgeInsets.only(top: 40, bottom: 30),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(70),
                          ),
                        ),
                        child: Column(
                          children: [
                            // Title
                            Text(
                              content.texts['welcome_title']!,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 28,
                                color: textColor,
                                wordSpacing: 2,
                                letterSpacing: 1,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),

                            // Subtitle
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 40),
                              child: Text(
                                content.texts['welcome_subtext']!,
                                style: TextStyle(
                                  color: subtitleColor,
                                  fontSize: 16,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),

                            const SizedBox(height: 70),

                            // Continue Button
                            SizedBox(
                              width: MediaQuery.sizeOf(context).width * 0.5,
                              height: 45,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const LoginScreen(),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: headerColor,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  content.texts['welcome_button']!,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
