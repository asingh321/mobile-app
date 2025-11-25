import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:wellness_app/config.dart';
import 'package:wellness_app/screens/slot_screen.dart';
import 'package:wellness_app/services/auth_storage_service.dart';
import 'package:wellness_app/models/service_model.dart';

class TreatmentScreen extends StatefulWidget {
  const TreatmentScreen({super.key});

  @override
  State<TreatmentScreen> createState() => _TreatmentScreenState();
}

class _TreatmentScreenState extends State<TreatmentScreen> {
  late Future<List<Service>> futureServices;

  // Future<List<Service>> fetchServices() async {
  //   final authService = AuthStorageService();
  //   final user = await authService.getUser();

  //   if (user == null) {
  //     throw Exception("User not logged in");
  //   }

  //   final membershipType = user.membership.membershipType;
  //   final userId = user.id;

  //   // ✅ Decide API URL based on membership_type
  //   String url;
  //   if (membershipType.toLowerCase() == "guest") {
  //     url = '${AppConfig.baseUrl}/services';
  //     print("👤 Guest user → API: $url");
  //   } else {
  //     url = '${AppConfig.baseUrl}/services?user_id=$userId';
  //     print("👤 Logged-in member → API: $url");
  //   }

  //   final response = await http.get(
  //     Uri.parse(url),
  //     headers: {"accept": "application/json"},
  //   );

  //   if (response.statusCode == 200) {
  //     final List<dynamic> data = jsonDecode(response.body);

  //     // Map JSON to Service objects
  //     final allServices = data.map((json) => Service.fromJson(json)).toList();

  //     // Filter only services where category == "treatment"
  //     final treatmentServices = allServices
  //         .where((service) => service.category.toLowerCase() == "treatment")
  //         .toList();

  //     return treatmentServices;
  //   } else {
  //     throw Exception('Failed to load services');
  //   }
  // }

  Future<List<Service>> fetchServices() async {
    final authService = AuthStorageService();
    final user = await authService.getUser();

    if (user == null) {
      throw Exception("User not logged in");
    }

    final membershipType = user.membership.membershipType;
    final userId = user.id;

    // ✅ Decide API URL based on membership_type
    String url;
    if (membershipType.toLowerCase() == "guest") {
      url = '${AppConfig.baseUrl}/services';
      print("👤 Guest user → API: $url");
    } else {
      url = '${AppConfig.baseUrl}/services?user_id=$userId';
      print("👤 Logged-in member → API: $url");
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {"accept": "application/json"},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = jsonDecode(response.body);

      // ✅ Extract only the `services` list
      final List<dynamic> data = jsonResponse['services'] ?? [];

      // Map JSON to Service objects
      final allServices = data.map((json) => Service.fromJson(json)).toList();

      // Filter only services where category == "treatment"
      final treatmentServices = allServices
          .where((service) => service.category.toLowerCase() == "treatment")
          .toList();

      return treatmentServices;
    } else {
      throw Exception('Failed to load services: ${response.statusCode}');
    }
  }

  @override
  void initState() {
    super.initState();
    futureServices = fetchServices();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Service>>(
        future: futureServices,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No services available"));
          } else {
            final services = snapshot.data!;
            return ListView.builder(
              itemCount: services.length,
              itemBuilder: (context, index) {
                final service = services[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: ListTile(
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(service.name),
                        Text(
                          "\$${service.price}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.deepPurple,
                          ),
                        ),
                      ],
                    ),
                    subtitle: Text(service.description),
                    onTap: () async {
                      final locationId = await AuthStorageService()
                          .getLocationId();
                      if (locationId == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Invalid location ID. Please re-login.',
                            ),
                          ),
                        );
                        return;
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SlotScreen(
                            serviceId: service.id,
                            locationId: locationId,
                            initialDate: DateTime.now(),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
