import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// ✅ required for GoogleFonts
import 'package:wellness_app/config.dart';
import 'package:wellness_app/screens/login_screen.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.title, required this.email});

  final String title; // ✅ Fix: Add this line
  final String email;

  @override
  _OtpScreenState createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpController = TextEditingController();
  String _message = "";

  Future<void> _verifyOtp() async {
    setState(() {
      _message = ""; // clear previous messages
    });

    final response = await http.post(
      Uri.parse(
        '${AppConfig.baseUrl}/user/verify-otp',
      ), // Replace with your actual URL
      headers: {HttpHeaders.contentTypeHeader: 'application/json'},
      body: jsonEncode({
        'email': widget.email, // <-- Use the email passed to OtpScreen
        'otp': _otpController.text,
      }),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 200) {
      if (!mounted) return;
      setState(() {
        _message = "✅ OTP verified successfully!";
      });
      await Future.delayed(const Duration(seconds: 2)); // Wait 2 seconds

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginScreen(title: 'Login Page'),
        ),
      );
    } else {
      if (!mounted) return;
      setState(() {
        _message = "❌ ${responseData['detail'] ?? 'OTP verification failed'}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(title: Text("Verify OTP")),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 450),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth < 400 ? 20 : 20,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextField(
                  controller: _otpController,
                  decoration: InputDecoration(labelText: 'Enter OTP'),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _verifyOtp,
                  child: Text("Verify OTP"),
                ),
                SizedBox(height: 10),
                Text(_message),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
