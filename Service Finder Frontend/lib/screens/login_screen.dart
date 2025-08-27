import 'package:cat_image_app/constants/language_code.dart';
import 'package:cat_image_app/screens/forgot_password_screen.dart';
import 'package:cat_image_app/screens/main_screen.dart';
import 'package:cat_image_app/screens/register_screen.dart';
import 'package:cat_image_app/services/auth_service.dart';
import 'package:cat_image_app/services/content_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isLoading = false;
  bool showPassword = false;
  bool rememberMe = false;
  String? errorMessage;
  bool isContentLoading = true;
  String? contentError;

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

  Future<void> loginUser() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final res = await AuthService.login(
      emailController.text,
      passwordController.text,
      rememberMe: rememberMe,
    );

    setState(() => isLoading = false);

    if (res.containsKey('user')) {
      final user = res['user'];
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MainScreen(
            userId: user['id'],
            userEmail: user['email'],
            userName: user['name'],
          ),
        ),
      );
    } else {
      setState(() => errorMessage = res['error'] ?? 'Login failed');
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
                              'assets/images/login_screen.png',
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
                                    content.texts['login_title']!,
                                    style: theme.textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 28,
                                      color: theme.textTheme.bodyLarge?.color,
                                    ),
                                  ),
                                  const SizedBox(height: 35),

                                  // Email Field
                                  TextField(
                                    controller: emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    decoration: InputDecoration(
                                      hintText: content.texts['email_label']!,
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
                                      hintText: content.texts['password_label']!,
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

                                  // Remember Me & Forgot Password Row
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      // Remember Me
                                      Flexible(
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Checkbox(
                                              value: rememberMe,
                                              onChanged: (value) {
                                                setState(() {
                                                  rememberMe = value ?? false;
                                                });
                                              },
                                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            ),
                                            Flexible(
                                              child: Text(
                                                content.texts['remember_me']!,
                                                style: TextStyle(
                                                  color: theme.textTheme.bodyMedium?.color,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      
                                      // Forgot Password
                                      Flexible(
                                        child: TextButton( 
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => const ForgotPasswordScreen(),
                                              ),
                                            );
                                          },
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(horizontal: 8),
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          child: Text(
                                            content.texts['forgot_password']!,
                                            style: TextStyle(
                                              color: theme.colorScheme.primary,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),

                                  // Error Message
                                  if (errorMessage != null)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 15),
                                      child: Text(
                                        errorMessage!,
                                        style: const TextStyle(color: Colors.red),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),

                                  // Login Button
                                  SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: ElevatedButton.icon(
                                      onPressed: isLoading ? null : loginUser,
                                      icon: isLoading 
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Icon(Icons.login),
                                      label: isLoading 
                                          ? const Text("Logging in...")
                                          : Text(
                                              content.texts['login_button']!,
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

                                  // Register Link
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const RegisterScreen(),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      content.texts['no_account']!,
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