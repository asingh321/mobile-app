import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// ✅ required for GoogleFonts
import 'package:wellness_app/screens/forget_password_screen.dart';
import 'package:wellness_app/screens/home_screen.dart';
import 'package:wellness_app/config.dart';
import 'package:wellness_app/screens/registration_screen.dart';
import 'package:wellness_app/models/auth_response_model.dart';
import 'package:wellness_app/services/auth_storage_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.title});

  final String title; // ✅ Fix: Add this line

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _message = "";
  final storage = FlutterSecureStorage(); // Secure storage

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _message = "";
    });

    print("➡️ Sending login request to: ${AppConfig.baseUrl}/user/login");

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}/user/login'),
        headers: {HttpHeaders.contentTypeHeader: 'application/json'},
        body: jsonEncode({
          'email': _emailController.text,
          'password': _passwordController.text,
        }),
      );

      print("⬅️ Response status: ${response.statusCode}");
      print("⬅️ Response body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final authResponse = AuthResponse.fromJson(data);

        // Save via service
        await AuthStorageService().saveLoginData(authResponse);

        // Store token and user securely
        await storage.write(
          key: 'access_token',
          value: authResponse.accessToken,
        );
        await storage.write(key: 'token_type', value: authResponse.tokenType);
        await storage.write(
          key: 'user',
          value: jsonEncode(authResponse.user.toJson()),
        );
        await storage.write(
          key: 'location',
          value: jsonEncode(authResponse.user.location.toJson()),
        );

        if (!mounted) return;

        setState(() {
          _message = "✅ ${authResponse.message}";
        });

        await Future.delayed(const Duration(seconds: 1));

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const HomeScreen(title: 'Home'),
          ),
        );
      } else {
        final error = jsonDecode(response.body);
        if (!mounted) return;
        setState(() {
          _message = "❌ ${error['detail'] ?? 'Login failed'}";
        });
      }
    } catch (e) {
      print("🔥 Login request failed: $e");
      if (!mounted) return;
      setState(() {
        _message = "⚠️ Connection error: $e";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 450),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth < 400 ? 20 : 20,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  // ✅ Remove IntrinsicHeight
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 150.0),
                      child: Image.asset('assets/logo.png', height: 200),
                    ),
                    SizedBox(height: 50),

                    // Email Field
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
                    SizedBox(height: 16),

                    // Password Field
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(labelText: 'Password'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password is required';
                        }
                        return null;
                      },
                    ),

                    // Forgot Password
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ForgetPasswordScreen(
                                title: 'Forget Password',
                              ),
                            ),
                          );
                        },
                        child: Text(
                          "Forgot password?",
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3949AB),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),

                    // Login Button
                    Align(
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: 150,
                        height: 40,
                        child: ElevatedButton(
                          onPressed: _login,
                          style: ElevatedButton.styleFrom(
                            textStyle: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          child: Text("Login"),
                        ),
                      ),
                    ),

                    SizedBox(height: 10),
                    Text(_message),

                    // Register Link
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                RegistrationScreen(title: 'Registration Page'),
                          ),
                        );
                      },
                      child: Text(
                        "Don't have an account? Register here",
                        style: TextStyle(
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3949AB),
                        ),
                      ),
                    ),
                    SizedBox(height: 20), // optional extra spacing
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
