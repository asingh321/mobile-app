// class Membership {
//   final int id;
//   final String membershipType;
//   final double membershipPrice;

//   Membership({
//     required this.id,
//     required this.membershipType,
//     required this.membershipPrice,
//   });

//   factory Membership.fromJson(Map<String, dynamic> json) {
//     return Membership(
//       id: json['id'],
//       membershipType: json['membership_type'],
//       membershipPrice: (json['membership_price'] as num).toDouble(),
//     );
//   }

//   Map<String, dynamic> toJson() => {
//     "id": id,
//     "membership_type": membershipType,
//     "membership_price": membershipPrice,
//   };
// }

class Membership {
  final int id;
  final String membershipType;
  final double membershipPrice;

  Membership({
    required this.id,
    required this.membershipType,
    required this.membershipPrice,
  });

  factory Membership.fromJson(Map<String, dynamic> json) {
    return Membership(
      id: json['id'] ?? 0,
      membershipType: json['membership_type'] ?? "Unknown", // safe fallback
      membershipPrice: (json['membership_price'] ?? 0)
          .toDouble(), // safe fallback
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "membership_type": membershipType,
    "membership_price": membershipPrice,
  };
}
