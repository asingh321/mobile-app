class Service {
  final int id;
  final String name;
  final String description;
  final double price;
  final String category; // ✅ Add this
  final int durationMinutes;
  final int cleanupMinutes;
  final int locationId;
  final bool isActive;
  final bool isDeleted;

  Service({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category, // ✅ Add this
    required this.durationMinutes,
    required this.cleanupMinutes,
    required this.locationId,
    required this.isActive,
    required this.isDeleted,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      category: json['category'] ?? '', // ✅ Map from JSON
      durationMinutes: json['duration_minutes'] ?? 0,
      cleanupMinutes: json['cleanup_minutes'] ?? 0,
      locationId: json['location_id'] ?? 0,
      isActive: json['is_active'] ?? false,
      isDeleted: json['is_deleted'] ?? false,
    );
  }
}
