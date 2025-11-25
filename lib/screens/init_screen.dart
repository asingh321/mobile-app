import 'package:flutter/material.dart';
import '../services/auth_storage_service.dart'; // adjust path if needed

class InitScreen extends StatefulWidget {
  const InitScreen({super.key});

  @override
  State<InitScreen> createState() => _InitScreenState();
}

class _InitScreenState extends State<InitScreen> {
  final AuthStorageService _authStorage = AuthStorageService();

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final token = await _authStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      // User is logged in → go to home
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      // User not logged in → go to login
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Loading screen while checking login status
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
