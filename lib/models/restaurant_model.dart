class RestaurantModel {
  final String id;
  final String name;
  final String address;
  final double lat;
  final double lng;
  final String imageUrl;
  final String openTime;
  final String closeTime;
  final String ownerId;
  final String phone;
  final String category;
  final double rating;
  final bool isOpen;

  RestaurantModel({
    required this.id,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.imageUrl,
    required this.openTime,
    required this.closeTime,
    required this.ownerId,
    required this.phone,
    required this.category,
    this.rating = 0.0,
    this.isOpen = true,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json, String id) {
    return RestaurantModel(
      id: id,
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      lat: (json['lat'] ?? 47.9077).toDouble(),
      lng: (json['lng'] ?? 106.8832).toDouble(),
      imageUrl: json['imageUrl'] ?? '',
      openTime: json['openTime'] ?? '09:00',
      closeTime: json['closeTime'] ?? '22:00',
      ownerId: json['ownerId'] ?? '',
      phone: json['phone'] ?? '',
      category: json['category'] ?? 'Бусад',
      rating: (json['rating'] ?? 0.0).toDouble(),
      isOpen: json['isOpen'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'address': address,
      'lat': lat,
      'lng': lng,
      'imageUrl': imageUrl,
      'openTime': openTime,
      'closeTime': closeTime,
      'ownerId': ownerId,
      'phone': phone,
      'category': category,
      'rating': rating,
      'isOpen': isOpen,
    };
  }
}