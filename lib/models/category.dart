class Category {
  final int id;
  final String categoryCode;
  final String categoryName;
  final String? description;
  final String status;

  Category({
    required this.id,
    required this.categoryCode,
    required this.categoryName,
    this.description,
    required this.status,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      categoryCode: json['category_code']?.toString() ?? '',
      categoryName: json['category_name']?.toString() ?? '',
      description: json['description']?.toString(),
      status: json['status']?.toString() ?? 'Active',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category_code': categoryCode,
      'category_name': categoryName,
      'description': description,
      'status': status,
    };
  }
}
