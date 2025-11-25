class Location {
  final int id;
  final String name;
  final String shortName;
  final String address;
  final String city;
  final String state;
  final String country;
  final String zipCode;
  final String email;

  Location({
    required this.id,
    required this.name,
    required this.shortName,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.zipCode,
    required this.email,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      id: json['id'],
      name: json['name'],
      shortName: json['short_name'],
      address: json['address'],
      city: json['city'],
      state: json['state'],
      country: json['country'],
      zipCode: json['zip_code'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "short_name": shortName,
    "address": address,
    "city": city,
    "state": state,
    "country": country,
    "zip_code": zipCode,
    "email": email,
  };
}
