import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// ✅ required for GoogleFonts
import 'package:wellness_app/config.dart';
import 'package:wellness_app/screens/reset_password_screen.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key, required this.title});

  final String title; // ✅ Fix: Add this line

  @override
  _ForgetPasswordState createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPasswordScreen> {
  final _emailController = TextEditingController();
  String _message = "";

  Future<void> _sendResetLink() async {
    if (_emailController.text.isEmpty) {
      setState(() {
        _message = "❌ Email is required";
      });
      return;
    }

    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/user/forget-password'),
      headers: {HttpHeaders.contentTypeHeader: 'application/json'},
      body: jsonEncode({'email': _emailController.text}),
    );

    jsonDecode(response.body);

    if (response.statusCode == 200) {
      if (!mounted) return; // Prevent errors if widget was disposed
      setState(() {
        _message = "✅ Reset link sent to ${_emailController.text}";
      });

      await Future.delayed(const Duration(seconds: 2)); // Wait 2 seconds
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResetPasswordScreen(
            title: 'Reset Password',
            email: _emailController.text, // <-- Pass email
          ),
        ),
      );
    } else {
      if (!mounted) return; // Prevent errors if widget was disposed
      final error = jsonDecode(response.body);

      setState(() {
        _message = "❌ ${error['message'] ?? 'Failed to send reset link'}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(title: Text('Forget Password')),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 450),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth < 400 ? 20 : 20,
            ),

            child: SingleChildScrollView(
              child: Form(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Enter your email to receive a password reset link",
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20),

                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(labelText: 'Email'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Email is required';
                        }
                        final emailRegex = RegExp(
                          r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                        );
                        if (!emailRegex.hasMatch(value)) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _sendResetLink,
                      child: Text("Send Reset Link"),
                    ),

                    SizedBox(height: 20),
                    Text(_message, style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
