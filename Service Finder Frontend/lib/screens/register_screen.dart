import 'package:cat_image_app/constants/language_code.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cat_image_app/services/auth_service.dart';
import 'package:cat_image_app/services/content_provider.dart';
import 'package:cat_image_app/screens/login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String errorMessage = '';
  bool isContentLoading = true;
  String? contentError;
  bool isLoading = false;
  bool showPassword = false;

  @override
  void initState() {
    super.initState();
    fetchTexts();
  }

  Future<void> fetchTexts() async {
    try {
      final langCode = await getResolvedLanguageCode();

      await Provider.of<ContentProvider>(
        context,
        listen: false,
      ).fetchContent(langCode);

      setState(() => isContentLoading = false);
    } catch (e) {
      setState(() {
        contentError = 'Failed to load content.';
        isContentLoading = false;
      });
    }
  }

  void register() async {
    setState(() {
      errorMessage = '';
      isLoading = true;
    });

    final res = await AuthService.register(
      nameController.text,
      emailController.text,
      passwordController.text,
    );

    setState(() => isLoading = false);

    if (res.containsKey('user')) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } else {
      setState(() {
        errorMessage = res['message'] ?? 'Registration failed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = Provider.of<ContentProvider>(context);
    final theme = Theme.of(context);
    final iconColor = theme.iconTheme.color;
    final isDark = theme.brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFF6C63FF),
      body: isContentLoading
          ? const Center(child: CircularProgressIndicator())
          : contentError != null
              ? Center(
                  child: Text(
                    contentError!,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              : SingleChildScrollView(
                  child: SizedBox(
                    width: screenWidth,
                    height: screenHeight,
                    child: Stack(
                      children: [
                        // Top Image Container 
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            height: screenHeight * 0.40,
                            padding: const EdgeInsets.all(20),
                            child: Image.asset(
                              'assets/images/signup_screen.png',
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade300,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.image_not_supported,
                                    size: 50,
                                    color: Colors.grey.shade500,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),

                        // Bottom Form Container 
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            constraints: BoxConstraints(
                              minHeight: screenHeight * 0.60,
                              maxHeight: screenHeight * 0.75,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: screenWidth * 0.08,
                              vertical: 30,
                            ),
                            decoration: BoxDecoration(
                              color: theme.cardColor,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(70),
                                topRight: Radius.circular(70),
                              ),
                            ),
                            child: SingleChildScrollView(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Title
                                  Text(
                                    content.texts['register_title'] ?? "Register",
                                    style: theme.textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 28,
                                      color: theme.textTheme.bodyLarge?.color,
                                    ),
                                  ),
                                  const SizedBox(height: 35),

                                  // Name Field
                                  TextField(
                                    controller: nameController,
                                    decoration: InputDecoration(
                                      hintText: content.texts['register_name'] ?? "Name",
                                      prefixIcon: Icon(Icons.person, color: iconColor),
                                      filled: true,
                                      fillColor: isDark
                                          ? theme.inputDecorationTheme.fillColor
                                          : Colors.grey.shade200,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                      hintStyle: TextStyle(color: theme.hintColor),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Email Field
                                  TextField(
                                    controller: emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: InputDecoration(
                                      hintText: content.texts['register_email'] ?? "Email",
                                      prefixIcon: Icon(Icons.email, color: iconColor),
                                      filled: true,
                                      fillColor: isDark
                                          ? theme.inputDecorationTheme.fillColor
                                          : Colors.grey.shade200,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                      hintStyle: TextStyle(color: theme.hintColor),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Password Field
                                  TextField(
                                    controller: passwordController,
                                    obscureText: !showPassword,
                                    decoration: InputDecoration(
                                      hintText: content.texts['register_password'] ?? "Password",
                                      prefixIcon: Icon(Icons.lock, color: iconColor),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          showPassword
                                              ? Icons.visibility
                                              : Icons.visibility_off,
                                          color: iconColor?.withOpacity(0.6),
                                          
                                        ),
                                        onPressed: () {
                                          setState(() => showPassword = !showPassword);
                                        },
                                      ),
                                      filled: true,
                                      fillColor: isDark
                                          ? theme.inputDecorationTheme.fillColor
                                          : Colors.grey.shade200,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide.none,
                                      ),
                                      hintStyle: TextStyle(color: theme.hintColor),
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Error Message
                                  if (errorMessage.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 15),
                                      child: Text(
                                        errorMessage,
                                        style: const TextStyle(color: Colors.red),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),

                                  // Register Button
                                  SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: ElevatedButton.icon(
                                      onPressed: isLoading ? null : register,
                                      icon: isLoading 
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Icon(Icons.person_add),
                                      label: isLoading 
                                          ? const Text("Signing up...")
                                          : Text(
                                              content.texts['register_button'] ?? "Sign up",
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: isDark
                                            ? theme.colorScheme.primary
                                            : const Color(0xFFFEC107),
                                        foregroundColor: isDark
                                            ? theme.colorScheme.onPrimary
                                            : Colors.black,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(30),
                                        ),
                                        elevation: 2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Login Link
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const LoginScreen(),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      content.texts['register_login'] ?? "Already have an account? Login",
                                      style: TextStyle(
                                        color: theme.colorScheme.onSurface,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        decoration: TextDecoration.underline,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}