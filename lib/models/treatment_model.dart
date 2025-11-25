class Service {
  final int id;
  final String name;
  final String description;
  final double price;
  final double? guestPrice;
  final String category; // ✅ added
  final int durationMinutes;
  final int cleanupMinutes;
  final int locationId;
  final bool isActive; // ✅ added
  final bool isDeleted; // ✅ added

  Service({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.guestPrice,
    required this.category,
    required this.durationMinutes,
    required this.cleanupMinutes,
    required this.locationId,
    required this.isActive,
    required this.isDeleted,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      guestPrice: json['guest_price'] != null
          ? (json['guest_price'] as num).toDouble()
          : null,
      category: json['category'] ?? '',
      durationMinutes: json['duration_minutes'] ?? 0,
      cleanupMinutes: json['cleanup_minutes'] ?? 0,
      locationId: json['location_id'] ?? 0,
      isActive: json['is_active'] ?? false,
      isDeleted: json['is_deleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "description": description,
      "price": price,
      "guest_price": guestPrice,
      "category": category,
      "duration_minutes": durationMinutes,
      "cleanup_minutes": cleanupMinutes,
      "location_id": locationId,
      "is_active": isActive,
      "is_deleted": isDeleted,
    };
  }
}
