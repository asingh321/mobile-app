import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_fonts/google_fonts.dart'; // ✅ required for GoogleFonts
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:wellness_app/screens/home_screen.dart';
import 'package:wellness_app/config.dart';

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
      return; // Don't proceed if form is invalid
    }
    setState(() {
      _message = ""; // clear previous messages
    });

    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/user/login'), // For Android emulator
      headers: {HttpHeaders.contentTypeHeader: 'application/json'},
      body: jsonEncode({
        'email': _emailController.text,
        'password': _passwordController.text,
      }),
    );

    if (response.statusCode == 200) {
      final responseData = jsonDecode(response.body);

      // Store token and user securely
      await storage.write(
        key: 'access_token',
        value: responseData['access_token'],
      );
      await storage.write(key: 'token_type', value: responseData['token_type']);
      await storage.write(key: 'user', value: jsonEncode(responseData['user']));
      await storage.write(
        key: 'location',
        value: jsonEncode(responseData['user']['location'].toString()),
      );

      if (!mounted) return;

      setState(() {
        _message = "✅ Login successful!";
      });

      // Show message briefly, then navigate
      await Future.delayed(const Duration(seconds: 1));

      // Inside your login success logic:
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(title: 'Home'),
        ),
      );
    } else {
      if (!mounted) return;

      setState(() {
        _message = "❌ Invalid credentials";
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
                horizontal: screenWidth < 400 ? 12 : 20,
              ),
              child: Form(
                key: _formKey,
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset('assets/logo.png', height: 200),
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
                              builder: (context) => RegistrationScreen(
                                title: 'Registration Page',
                              ),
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
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key, required this.title});
  final String title;

  @override
  _RegistrationScreenState createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullnameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _countryController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  List<dynamic> _locations = [];
  List<dynamic> _memberships = [];

  int? _selectedLocationId;
  int? _selectedMembershipId;

  String _message = "";

  @override
  void initState() {
    super.initState();
    fetchLocations();
    fetchMemberships();
  }

  Future<void> fetchLocations() async {
    final response = await http.get(
      Uri.parse('${AppConfig.baseUrl}/locations/'),
    );
    if (response.statusCode == 200) {
      setState(() {
        _locations = jsonDecode(response.body);
      });
    }
  }

  Future<void> fetchMemberships() async {
    final response = await http.get(
      Uri.parse('${AppConfig.baseUrl}/memberships/'),
    );
    if (response.statusCode == 200) {
      setState(() {
        _memberships = jsonDecode(response.body);
      });
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedLocationId == null || _selectedMembershipId == null) {
      setState(() {
        _message = "❌ Please select both Location and Membership";
      });
      return;
    }

    setState(() {
      _message = "";
    });

    final response = await http.post(
      Uri.parse('${AppConfig.baseUrl}/user/register'),
      headers: {HttpHeaders.contentTypeHeader: 'application/json'},
      body: jsonEncode({
        'full_name': _fullnameController.text,
        'address': _addressController.text,
        'city': _cityController.text,
        'state': _stateController.text,
        'country': _countryController.text,
        'zip_code': _zipCodeController.text,
        'email': _emailController.text,
        'phone': _phoneController.text,
        'password': _passwordController.text,
        'memberships_id': _selectedMembershipId,
        'locations_id': _selectedLocationId,
      }),
    );

    final responseData = jsonDecode(response.body);

    if (response.statusCode == 201) {
      if (!mounted) return;
      setState(() {
        _message = "✅ ${responseData['message']}";
      });
      await Future.delayed(const Duration(seconds: 2));
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => OtpScreen(
            title: 'OTP Verification',
            email: _emailController.text, // <-- Pass email
          ),
        ),
      );
    } else {
      if (!mounted) return;
      setState(() {
        _message =
            "❌ Registration failed: ${responseData['detail'] ?? 'Unknown error'}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(title: Text("Register")),
      body: Scrollbar(
        thumbVisibility: true,
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 450),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth < 400 ? 12 : 20,
                ),
                child: Form(
                  key: _formKey,
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: 30),

                        // 🔽 Locations Dropdown
                        DropdownButtonFormField2<int>(
                          value: _selectedLocationId,
                          decoration: const InputDecoration(
                            labelText: 'Choose Location',
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                          ),
                          isExpanded: true,
                          dropdownStyleData: DropdownStyleData(
                            maxHeight: 200, // 💡 Limit dropdown height
                            padding: EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            scrollbarTheme: ScrollbarThemeData(
                              thickness: WidgetStateProperty.all(4),
                              thumbVisibility: WidgetStateProperty.all(true),
                            ),
                          ),
                          items: _locations.map<DropdownMenuItem<int>>((
                            location,
                          ) {
                            return DropdownMenuItem<int>(
                              value: location['id'],
                              child: Text(
                                location['name']?.toString() ?? 'Unknown',
                                style: GoogleFonts.poppins(fontSize: 16),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedLocationId = value;
                            });
                          },
                          validator: (value) =>
                              value == null ? 'Please select a location' : null,
                        ),

                        SizedBox(height: 10),
                        DropdownButtonFormField2<int>(
                          value: _selectedMembershipId,
                          decoration: const InputDecoration(
                            labelText: 'Choose Membership',
                            border: OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                          ),
                          isExpanded: true,
                          dropdownStyleData: DropdownStyleData(
                            maxHeight: 200, // 💡 Limit dropdown height
                            padding: EdgeInsets.symmetric(vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            scrollbarTheme: ScrollbarThemeData(
                              thickness: WidgetStateProperty.all(4),
                              thumbVisibility: WidgetStateProperty.all(true),
                            ),
                          ),
                          items: _memberships.map<DropdownMenuItem<int>>((
                            membership,
                          ) {
                            return DropdownMenuItem<int>(
                              value: membership['id'],
                              child: Text(
                                membership['membership_type'],
                                style: GoogleFonts.poppins(fontSize: 16),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedMembershipId = value;
                            });
                          },
                          validator: (value) => value == null
                              ? 'Please select a membership'
                              : null,
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: _fullnameController,
                          decoration: InputDecoration(labelText: 'Full Name'),
                          validator: (value) => value == null || value.isEmpty
                              ? 'Full name is required'
                              : null,
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: _addressController,
                          decoration: InputDecoration(labelText: 'Address'),
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: _cityController,
                          decoration: InputDecoration(labelText: 'City'),
                          validator: (value) => value == null || value.isEmpty
                              ? 'City is required'
                              : null,
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: _stateController,
                          decoration: InputDecoration(labelText: 'State'),
                          validator: (value) => value == null || value.isEmpty
                              ? 'State is required'
                              : null,
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: _countryController,
                          decoration: InputDecoration(labelText: 'Country'),
                          validator: (value) => value == null || value.isEmpty
                              ? 'Country is required'
                              : null,
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: _zipCodeController,
                          decoration: InputDecoration(labelText: 'Zip Code'),
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(labelText: 'Email'),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email is required';
                            }
                            final emailRegex = RegExp(
                              r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
                            );
                            if (!emailRegex.hasMatch(value.trim())) {
                              return 'Enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: _phoneController,
                          decoration: InputDecoration(labelText: 'Phone'),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Phone number is required';
                            }
                            final phoneRegex = RegExp(r'^\+?[0-9]{10,15}$');
                            if (!phoneRegex.hasMatch(value)) {
                              return 'Enter a valid phone number';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: InputDecoration(labelText: 'Password'),
                          validator: (value) =>
                              value == null || value.length < 6
                              ? 'Password must be at least 6 characters'
                              : null,
                        ),

                        SizedBox(height: 20),
                        Align(
                          alignment: Alignment.center,
                          child: SizedBox(
                            width: 150,
                            height: 35,
                            child: ElevatedButton(
                              onPressed: _register,
                              child: Text("Register"),
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          _message,
                          style: TextStyle(color: Colors.red),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
              horizontal: screenWidth < 400 ? 12 : 20,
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

    final responseData = jsonDecode(response.body);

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
      setState(() {
        _message = "❌ ${responseData['detail'] ?? 'Failed to send reset link'}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Forget Password')),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 450),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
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
              horizontal: screenWidth < 400 ? 12 : 20,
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
