import 'dart:convert';
import 'package:cat_image_app/constants/base_url.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'reset_password_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();
  bool isLoading = false;
  String? error;

  Future<void> sendResetEmail() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    final response = await http.post(
      Uri.parse('$BASE_URL/forgot-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': emailController.text}),
    );

    print('Status: ${response.statusCode}');
    print('Response body: ${response.body}');

    setState(() => isLoading = false);

    if (response.statusCode == 200) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(email: emailController.text),
        ),
      );
    } else {
      try {
        final decoded = jsonDecode(response.body);
        setState(() {
          error = decoded['message'] ?? 'Failed to send reset email.';
        });
      } catch (e) {
        setState(() {
          error = 'Unexpected response from server:\n${response.body}';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = theme.iconTheme.color;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Forgot Password')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text('Enter your email to receive a reset code.'),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'Email',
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
              ),
            ),
            const SizedBox(height: 16),
            if (error != null)
              Text(error!, style: TextStyle(color: Colors.red)),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark
                    ? const Color.fromARGB(255, 47, 46, 46)
                    : Colors.grey,
              ),
              onPressed: isLoading ? null : sendResetEmail,
              child: isLoading
                  ? CircularProgressIndicator()
                  : const Text('Send Reset Email'),
            ),
          ],
        ),
      ),
    );
  }
}
