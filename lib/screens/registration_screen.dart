import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart'; // ✅ required for GoogleFonts
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:wellness_app/config.dart';
import 'package:wellness_app/screens/otp_screen.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key, required this.title});
  final String title;

  @override
  _RegistrationScreenState createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstnameController = TextEditingController();
  final _lastnameController = TextEditingController();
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
      final data = jsonDecode(response.body); // Map
      print("Status code: ${response.body}");

      setState(() {
        _locations = data['locations'] ?? [];
      });
    }
  }

  Future<void> fetchMemberships() async {
    final response = await http.get(
      Uri.parse('${AppConfig.baseUrl}/memberships/'),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body); // Map
      setState(() {
        _memberships = data['memberships'] ?? [];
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
        'first_name': _firstnameController.text,
        'last_name': _lastnameController.text,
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
                  horizontal: screenWidth < 400 ? 20 : 20,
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
                          controller: _firstnameController,
                          decoration: InputDecoration(labelText: 'First Name'),
                          validator: (value) => value == null || value.isEmpty
                              ? 'First name is required'
                              : null,
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: _lastnameController,
                          decoration: InputDecoration(labelText: 'Last Name'),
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
                            height: 40,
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
