// // // TODO Implement this library.
// // import 'dart:convert';
// // import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// // class AuthStorageService {
// //   final FlutterSecureStorage _storage = const FlutterSecureStorage();

// //   Future<void> saveLoginData(Map<String, dynamic> loginResponse) async {
// //     await _storage.write(
// //       key: 'access_token',
// //       value: loginResponse['access_token'],
// //     );
// //     await _storage.write(key: 'token_type', value: loginResponse['token_type']);
// //     await _storage.write(key: 'user', value: jsonEncode(loginResponse['user']));
// //     await _storage.write(
// //       key: 'location',
// //       value: loginResponse['user']['location'].toString(),
// //     );
// //   }

// //   Future<String?> getAccessToken() async {
// //     return await _storage.read(key: 'access_token');
// //   }

// //   Future<Map<String, dynamic>?> getUser() async {
// //     final userJson = await _storage.read(key: 'user');
// //     if (userJson != null) {
// //       return jsonDecode(userJson);
// //     }
// //     return null;
// //   }

// //   // Get full location (as Map)
// //   Future<Map<String, dynamic>?> getLocation() async {
// //     final locationStr = await _storage.read(key: 'location');

// //     if (locationStr != null) {
// //       final locationMap = jsonDecode(locationStr) as Map<String, dynamic>;
// //       final locationId = locationMap['id'] as int;

// //       print("Location ID: $locationId");
// //     }
// //   }

// //   // Get only locationId
// //   Future<int?> getLocationId() async {
// //     final locationMap = await getLocation();
// //     if (locationMap != null && locationMap['id'] != null) {
// //       return locationMap['id'] as int;
// //     }
// //     return null;
// //   }

// //   Future<void> clearLoginData() async {
// //     await _storage.deleteAll();
// //   }
// // }

// // // auth_storage_service.dart
// // import 'dart:convert';
// // import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// // class AuthStorageService {
// //   static const _kAccessToken = 'access_token';
// //   static const _kTokenType = 'token_type';
// //   static const _kUser = 'user';
// //   static const _kLocation = 'location'; // stores full JSON of location

// //   final FlutterSecureStorage _storage = const FlutterSecureStorage();

// //   // Save everything properly JSON-encoded
// //   Future<void> saveLoginData(Map<String, dynamic> loginResponse) async {
// //     final user = loginResponse['user'] as Map<String, dynamic>?;

// //     await _storage.write(
// //       key: _kAccessToken,
// //       value: loginResponse['access_token'],
// //     );
// //     await _storage.write(key: _kTokenType, value: loginResponse['token_type']);
// //     if (user != null) {
// //       await _storage.write(key: _kUser, value: jsonEncode(user));
// //       // ✅ store full location as JSON (NO toString())
// //       final location = user['location'] as Map<String, dynamic>?;
// //       if (location != null) {
// //         await _storage.write(key: _kLocation, value: jsonEncode(location));
// //       }
// //     }
// //   }

// //   Future<String?> getAccessToken() async => _storage.read(key: _kAccessToken);

// //   Future<Map<String, dynamic>?> getUser() async {
// //     final userJson = await _storage.read(key: _kUser);
// //     if (userJson == null) return null;
// //     try {
// //       return jsonDecode(userJson) as Map<String, dynamic>;
// //     } catch (_) {
// //       return null;
// //     }
// //   }

// //   /// Get full location as a Map
// //   Future<Map<String, dynamic>?> getLocation() async {
// //     final locJson = await _storage.read(key: _kLocation);
// //     if (locJson == null) return null;
// //     try {
// //       final map = jsonDecode(locJson) as Map<String, dynamic>;
// //       return map;
// //     } catch (_) {
// //       // Was previously saved via toString(); cannot decode. Consider re-login/save.
// //       return null;
// //     }
// //   }

// //   /// Convenience: only the location id
// //   Future<int?> getLocationId() async {
// //     final loc = await getLocation();
// //     if (loc == null) return 1;
// //     final id = loc['id'];
// //     if (id is int) return id;
// //     if (id is String) return int.tryParse(id);
// //     return null;
// //   }

// //   Future<void> clearLoginData() async => _storage.deleteAll();
// // }

// import 'dart:convert';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import '../models/auth_response_model.dart';
// import '../models/user_model.dart';
// import '../models/location_model.dart';

// class AuthStorageService {
//   static const _kAccessToken = 'access_token';
//   static const _kTokenType = 'token_type';
//   static const _kUser = 'user';
//   static const _kLocation = 'location';

//   final FlutterSecureStorage _storage = const FlutterSecureStorage();

//   Future<void> saveLoginData(AuthResponse auth) async {
//     await _storage.write(key: _kAccessToken, value: auth.accessToken);
//     await _storage.write(key: _kTokenType, value: auth.tokenType);
//     await _storage.write(key: _kUser, value: jsonEncode(auth.user.toJson()));
//     await _storage.write(
//       key: _kLocation,
//       value: jsonEncode(auth.user.location.toJson()),
//     );
//   }

//   Future<String?> getAccessToken() async => _storage.read(key: _kAccessToken);

//   Future<User?> getUser() async {
//     final userJson = await _storage.read(key: _kUser);
//     print("DEBUG: Stored user JSON => $userJson"); // 👈 add this

//     if (userJson == null) return null;
//     return User.fromJson(jsonDecode(userJson));
//   }

//   Future<Location?> getLocation() async {
//     final locJson = await _storage.read(key: _kLocation);
//     if (locJson == null) return null;
//     return Location.fromJson(jsonDecode(locJson));
//   }

//   Future<int?> getLocationId() async {
//     final loc = await getLocation();
//     return loc?.id;
//   }

//   Future<void> clearLoginData() async => _storage.deleteAll();
// }

import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';
import '../models/location_model.dart';

class AuthStorageService {
  static const _kAccessToken = 'access_token';
  static const _kTokenType = 'token_type';
  static const _kUser = 'user';
  static const _kLocation = 'location';
  static const _kUserId = 'user_id';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  /// Save login data after successful authentication
  Future<void> saveLoginData(AuthResponse auth) async {
    await _storage.write(key: _kAccessToken, value: auth.accessToken);
    await _storage.write(key: _kTokenType, value: auth.tokenType);

    // Save user
    await _storage.write(key: _kUser, value: jsonEncode(auth.user.toJson()));

    // Save userId separately for convenience
    await _storage.write(key: _kUserId, value: auth.user.id.toString());

    // Save location safely
    await _storage.write(
      key: _kLocation,
      value: jsonEncode(auth.user.location.toJson()),
    );
  }

  /// Update the stored User object (full JSON with all fields)
  Future<void> updateUser(User user) async {
    print("update user ---------------- start");
    try {
      await _storage.write(key: _kUser, value: jsonEncode(user.toJson()));
      await _storage.write(key: _kUserId, value: user.id.toString());

      await _storage.write(
        key: _kLocation,
        value: jsonEncode(user.location.toJson()),
      );

      print("✅ Full User updated in secure storage");
    } catch (e) {
      print("❌ Failed to update stored user: $e");
    }
  }

  /// Access Token
  Future<String?> getAccessToken() async => _storage.read(key: _kAccessToken);

  /// Restore User
  Future<User?> getUser() async {
    final userJson = await _storage.read(key: _kUser);
    if (userJson == null) return null;
    try {
      return User.fromJson(jsonDecode(userJson));
    } catch (e) {
      print("❌ Error decoding stored user: $e");
      return null;
    }
  }

  /// Restore Location
  Future<Location?> getLocation() async {
    final locJson = await _storage.read(key: _kLocation);
    if (locJson == null) return null;
    try {
      return Location.fromJson(jsonDecode(locJson));
    } catch (e) {
      print("❌ Error decoding stored location: $e");
      return null;
    }
  }

  /// Convenience: only locationId
  Future<int?> getLocationId() async {
    final loc = await getLocation();
    return loc?.id;
  }

  // in auth_storage_service.dart
  // Future<int?> getUserId() async {
  //   final user = await getUser();
  //   return user?.id;
  // }

  // Future<int?> getUserId() async {
  //   final idStr = await _storage.read(key: _kUserId);
  //   return idStr != null ? int.tryParse(idStr) : null;
  // }
  Future<int?> getUserId() async {
    final idStr = await _storage.read(key: _kUserId);
    return idStr != null ? int.tryParse(idStr) : null;
  }

  Future<void> debugPrintStorage() async {
    final allData = await _storage.readAll();
    print("🔐 Secure Storage Contents:");
    allData.forEach((key, value) {
      print("$key => $value");
    });
  }

  /// Clear all login-related data
  Future<void> clearLoginData() async {
    try {
      await _storage.deleteAll();
      print("✅ Secure storage cleared (logout)");
    } catch (e) {
      print("❌ Failed to clear storage: $e");
    }
  }
}
