class Restaurant {
  final String id;
  final String name;
  final String imageUrl;
  final double rating;
  final String deliveryTime;
  final double distance;
  final double deliveryFee;
  final List<String> categories;

  Restaurant({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.deliveryTime,
    required this.distance,
    required this.deliveryFee,
    required this.categories,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString() ?? '',
      rating: double.tryParse(json['rating']?.toString() ?? '0') ?? 0.0,
      deliveryTime: json['deliveryTime']?.toString() ?? '',
      distance: double.tryParse(json['distance']?.toString() ?? '0') ?? 0.0,
      deliveryFee: double.tryParse(json['deliveryFee']?.toString() ?? '0') ?? 0.0,
      categories: json['categories'] != null ? List<String>.from(json['categories']) : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'imageUrl': imageUrl,
      'rating': rating,
      'deliveryTime': deliveryTime,
      'distance': distance,
      'deliveryFee': deliveryFee,
      'categories': categories,
    };
  }
}
