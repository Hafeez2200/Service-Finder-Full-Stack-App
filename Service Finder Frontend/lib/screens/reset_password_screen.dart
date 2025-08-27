import 'dart:convert';
import 'package:cat_image_app/constants/base_url.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;


class ResetPasswordScreen extends StatefulWidget {
  final String email;

  const ResetPasswordScreen({required this.email, super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final tokenController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();
  bool isLoading = false;
  String? error;

  Future<void> resetPassword() async {
    setState(() {
      isLoading = true;
      error = null;
    });

    final response = await http.post(
      Uri.parse('$BASE_URL/reset-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': widget.email,
        'token': tokenController.text,
        'new_password': passwordController.text,
        'new_password_confirmation': confirmController.text,
      }),
    );

    setState(() => isLoading = false);

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset successful')),
      );
      Navigator.popUntil(context, (route) => route.isFirst);
    } else {
      setState(() {
        error = jsonDecode(response.body)['message'] ?? 'Reset failed';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text('Reset password for ${widget.email}'),
            const SizedBox(height: 16),
            TextField(controller: tokenController, decoration: InputDecoration(labelText: 'Token')),
            TextField(controller: passwordController, decoration: InputDecoration(labelText: 'New Password'), obscureText: true),
            TextField(controller: confirmController, decoration: InputDecoration(labelText: 'Confirm Password'), obscureText: true),
            const SizedBox(height: 16),
            if (error != null) Text(error!, style: TextStyle(color: Colors.red)),
            ElevatedButton(
              onPressed: isLoading ? null : resetPassword,
              child: isLoading
                  ? CircularProgressIndicator()
                  : const Text('Reset Password'),
            ),
          ],
        ),
      ),
    );
  }
}
