import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:wellness_app/services/auth_storage_service.dart';
import 'package:wellness_app/config.dart';

// class StripeService {
//   Future<String?> createSetupIntent() async {
//     print("Fetch userId from storage");
//     // Fetch userId from storage
//     final authStorage = AuthStorageService();
//     final userId = await authStorage.getUserId();
//     if (userId == null) {
//       print("❌ No userId found in storage");
//       throw Exception("User ID not found in storage");
//     } else {
//       print("✅ User ID from storage: $userId");
//     }

//     final url = Uri.parse(
//       "${AppConfig.baseUrl}/payment/add-card?user_id=$userId",
//     );

//     try {
//       final response = await http.post(url);
//       print(response);
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         return data['client_secret']; // return client_secret
//       } else {
//         print("Error: ${response.body}");
//         return null;
//       }
//     } catch (e) {
//       print("Exception: $e");
//       return null;
//     }
//   }
// }

class StripeService {
  Future<String?> createSetupIntent() async {
    print("🔍 Fetching user from storage...");
    final authStorage = AuthStorageService();
    final user = await authStorage.getUser();

    if (user == null) {
      print("❌ No user found in storage");
      throw Exception("User not found in storage");
    }

    final int userId = user.id;
    print("✅ Got userId: $userId");

    final url = Uri.parse(
      "${AppConfig.baseUrl}/payment/add-card?user_id=$userId", // 👈 correctly interpolated
    );

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({"user_id": userId}), // 👈 body also has user_id
      );

      print("📡 Response status: ${response.statusCode}");
      print("📡 Response body: ${response.body}");

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['client_secret']; // Adjust key if backend differs
      } else {
        print("❌ Error response: ${response.body}");
        return null;
      }
    } catch (e) {
      print("⚠️ Exception: $e");
      return null;
    }
  }
}
