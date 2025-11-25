import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:wellness_app/models/user_model.dart';
import 'package:wellness_app/screens/user_screen.dart';
import 'package:wellness_app/services/auth_storage_service.dart';
import 'package:wellness_app/components/custom_menu_scaffold.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:wellness_app/services/stripe_service.dart';
import 'package:wellness_app/config.dart';
import 'package:http/http.dart' as http;

class HomeScreen extends StatefulWidget {
  final String title;

  const HomeScreen({super.key, required this.title});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthStorageService _authStorage = AuthStorageService();
  User? _user; // ✅ make nullable
  String? clientSecret;
  bool loading = true;
  String? message;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _createSetupIntent();
  }

  bool _dialogShown = false;

  Future<void> _loadUserData() async {
    final user = await _authStorage.getUser();
    if (user == null && mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen(title: 'Login')),
      );
    } else {
      setState(() {
        _user = user;
      });

      if (!_dialogShown && (_user?.bankVerified == false)) {
        _dialogShown = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showBankVerificationDialog();
        });
      }
    }
  }

  Future<void> _createSetupIntent() async {
    try {
      final stripeService = StripeService();
      final secret = await stripeService.createSetupIntent();

      if (secret == null) {
        throw Exception("Failed to create SetupIntent");
      }

      setState(() {
        clientSecret = secret;
        loading = false;
      });
    } catch (e) {
      setState(() {
        message = "Error creating setup intent: $e";
        loading = false;
      });
    }
  }

  Future<void> _handleAddCard() async {
    if (clientSecret == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Setup Intent not created. Please try again."),
        ),
      );
      return;
    }

    try {
      // 1️⃣ Init Payment Sheet
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          setupIntentClientSecret: clientSecret!,
          merchantDisplayName: 'Wellness App',
        ),
      );

      // 2️⃣ Present Payment Sheet
      await Stripe.instance.presentPaymentSheet();

      // 3️⃣ Retrieve SetupIntent to get payment_method_id
      final setupIntent = await Stripe.instance.retrieveSetupIntent(
        clientSecret!,
      );
      final paymentMethodId = setupIntent.paymentMethodId;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Card added successfully")));

      await _confirmCard(paymentMethodId); // pass it here
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  Future<void> _confirmCard(String paymentMethodId) async {
    try {
      final url = Uri.parse('${AppConfig.baseUrl}/payment/confirm-card');
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "user_id": _user!.id,
          "payment_method_id": paymentMethodId,
        }),
      );
      final resJson = jsonDecode(res.body);
      print("🔎 Confirm Response: $resJson");

      if (res.statusCode == 200) {
        // ✅ Step 1: Fetch updated user
        final userUrl = Uri.parse('${AppConfig.baseUrl}/user/${_user!.id}');
        final userRes = await http.get(userUrl);
        final userJson = jsonDecode(userRes.body);
        print("🔎 User Response: $userJson");

        if (userRes.statusCode == 200) {
          try {
            // ✅ FIX: use the correct key
            final data = userJson['user'];
            print("👤 Extracted User Data: $data");

            final updatedUser = User.fromJson(data);
            print(
              "✅ User parsed: ${updatedUser.firstName} ${updatedUser.lastName}",
            );

            final storage = AuthStorageService();
            await storage.updateUser(updatedUser);

            print("✅ User updated in storage");

            setState(() {
              message = "Card linked successfully & user updated!";
              loading = false;
              _user = updatedUser;
              _dialogShown = false;
            });
          } catch (e, stack) {
            print("❌ Failed to parse or update user: $e");
            print(stack);
            setState(() {
              message = "Failed to update user: $e";
              loading = false;
            });
          }
        } else {
          setState(() {
            message = "Card linked, but failed to fetch user: ${userRes.body}";
            loading = false;
          });
        }
      } else {
        setState(() {
          message = "Failed: ${res.body}";
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        message = "Error: $e";
        loading = false;
      });
    }
  }

  void _showBankVerificationDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Card Verification Required"),
        content: const Text(
          "Add a card to enjoy seamless payments for memberships and services. It’s quick, secure, and hassle-free.",
        ),
        actions: [
          ElevatedButton(
            onPressed: _handleAddCard,
            child: const Text("Add Card"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomMenuScaffold(
      title: 'Home',
      body: _user == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Welcome, ${_user!.firstName} ${_user!.lastName}"),
                  const SizedBox(height: 8),
                  Text("Email: ${_user!.email}"),
                  const SizedBox(height: 8),
                  Text("Membership: ${_user!.membership.membershipType}"),
                  Text("Location: ${_user!.location.city}"),
                ],
              ),
            ),
    );
  }
}
