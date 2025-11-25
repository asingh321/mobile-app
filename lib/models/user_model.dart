import 'location_model.dart';
import 'membership_model.dart';

class User {
  final int id;
  final String firstName;
  final String lastName;
  final String address;
  final String city;
  final String state;
  final String country;
  final String zipCode;
  final String email;
  final String phone;
  final Location location;
  final Membership membership;
  final bool? bankVerified; // ✅ new field

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.zipCode,
    required this.email,
    required this.phone,
    required this.location,
    required this.membership,
    this.bankVerified, // ✅ optional
  });

  /// ✅ parse only the nested `user` from API response
  factory User.fromApiResponse(Map<String, dynamic> json) {
    return User.fromJson(json['user']);
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      zipCode: json['zip_code'],
      email: json['email'],
      phone: json['phone'],
      location: Location.fromJson(json['location']),
      membership: Membership.fromJson(json['membership']),
      bankVerified: json['bank_verified'] == null
          ? null
          : (json['bank_verified'] is bool
                ? json['bank_verified']
                : json['bank_verified'].toString().toLowerCase() == 'true'),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "first_name": firstName,
    "last_name": lastName,
    "address": address,
    "city": city,
    "state": state,
    "country": country,
    "zip_code": zipCode,
    "email": email,
    "phone": phone,
    "location": location.toJson(),
    "membership": membership.toJson(),
    "bank_verified": bankVerified,
  };
}
