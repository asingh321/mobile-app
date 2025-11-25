import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// ✅ required for GoogleFonts
import 'package:wellness_app/config.dart';
import 'package:wellness_app/screens/login_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    required this.title,
    required this.email,
  });

  final String title;
  final String email;

  @override
  _ResetPasswordScreen createState() => _ResetPasswordScreen();
}

class _ResetPasswordScreen extends State<ResetPasswordScreen> {
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  String _message = "";

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_clearErrorOnChange);
    _confirmPasswordController.addListener(_clearErrorOnChange);
  }

  void _clearErrorOnChange() {
    if (_message.isNotEmpty) {
      setState(() => _message = "");
    }
  }

  @override
  void dispose() {
    _otpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtpAndResetPassword() async {
    setState(() => _message = "");

    if (_otpController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      setState(() => _message = "❌ All fields are required");
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() => _message = "❌ Passwords do not match");
      return;
    }

    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/user/reset-password'),
      headers: {HttpHeaders.contentTypeHeader: 'application/json'},
      body: jsonEncode({
        'email': widget.email,
        'otp': _otpController.text,
        'password': _passwordController.text,
      }),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      if (!mounted) return;
      setState(() => _message = "✅ Password reset successfully!");
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(title: 'Login Page'),
        ),
      );
    } else {
      if (!mounted) return;
      setState(
        () =>
            _message = "❌ ${responseData['detail'] ?? 'Password reset failed'}",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 450),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth < 400 ? 20 : 20,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Enter OTP sent to ${widget.email}"),
                const SizedBox(height: 20),

                TextField(
                  controller: _otpController,
                  decoration: const InputDecoration(labelText: 'Enter OTP'),
                ),
                const SizedBox(height: 20),

                TextField(
                  controller: _passwordController,
                  obscureText: !_passwordVisible,
                  decoration: InputDecoration(
                    labelText: 'New Password',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _passwordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _passwordVisible = !_passwordVisible;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                TextField(
                  controller: _confirmPasswordController,
                  obscureText: !_confirmPasswordVisible,
                  decoration: InputDecoration(
                    labelText: 'Confirm Password',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _confirmPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _confirmPasswordVisible = !_confirmPasswordVisible;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _verifyOtpAndResetPassword,
                  child: const Text("Reset Password"),
                ),
                const SizedBox(height: 20),

                Text(
                  _message,
                  style: TextStyle(
                    color: _message.startsWith("✅") ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
