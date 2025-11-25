import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:wellness_app/config.dart';

class ProfileScreen extends StatefulWidget {
  final String title;
  final int userId;

  const ProfileScreen({super.key, required this.title, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loading = true;
  bool _saving = false;
  Map<String, dynamic>? _user;

  // Controllers for editable fields
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _zipController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchUser();
  }

  Future<void> _fetchUser() async {
    final url = Uri.parse("${AppConfig.baseUrl}/user/${widget.userId}");
    final res = await http.get(url, headers: {"accept": "application/json"});

    if (res.statusCode == 200) {
      final jsonData = jsonDecode(res.body);
      final userData = jsonData["data"];

      setState(() {
        _user = userData;
        _loading = false;

        // Fill controllers
        _fullNameController.text = userData["full_name"] ?? "";
        _emailController.text = userData["email"] ?? "";
        _phoneController.text = userData["phone"] ?? "";
        _addressController.text = userData["address"] ?? "";
        _cityController.text = userData["city"] ?? "";
        _stateController.text = userData["state"] ?? "";
        _countryController.text = userData["country"] ?? "";
        _zipController.text = userData["zip_code"] ?? "";
      });
    } else {
      setState(() {
        _loading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to load user data")));
    }
  }

  Future<void> _updateUser() async {
    setState(() => _saving = true);

    final url = Uri.parse("${AppConfig.baseUrl}/user/${widget.userId}");
    final body = {
      "full_name": _fullNameController.text,
      "address": _addressController.text,
      "city": _cityController.text,
      "state": _stateController.text,
      "country": _countryController.text,
      "zip_code": _zipController.text,
      "email": _emailController.text,
      "phone": _phoneController.text,
      "user_status": _user?["user_status"] ?? "user",
      "location": {
        "name": "",
        "short_name": "",
        "address": "",
        "city": "",
        "state": "",
        "country": "",
        "zip_code": "",
        "email": "",
        "latitude": "",
        "longitude": "",
        "registration_fees": 0,
        "monthly_fees": 0,
        "yearly_fees": 0,
        "id": _user?["locations_id"] ?? 0,
      },
      "membership": {
        "id": _user?["memberships_id"] ?? 0,
        "membership_type": "",
        "membership_price": 0,
      },
    };

    final res = await http.put(
      url,
      headers: {
        "accept": "application/json",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );

    setState(() => _saving = false);

    if (res.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile updated successfully")),
      );
      _fetchUser();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Update failed: ${res.body}")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildTextField("Full Name", _fullNameController),
                  _buildTextField("Email", _emailController),
                  _buildTextField("Phone", _phoneController),
                  _buildTextField("Address", _addressController),
                  _buildTextField("City", _cityController),
                  _buildTextField("State", _stateController),
                  _buildTextField("Country", _countryController),
                  _buildTextField("ZIP Code", _zipController),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _saving ? null : _updateUser,
                    child: _saving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text("Save Changes"),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
