import 'category.dart';

class Product {
  final int id;
  final int categoryId;
  final Category? category;
  final String productCode;
  final String productName;
  final String? description;
  final double? costPrice;
  final double? sellingPrice;
  final int stockQty;
  final String? barcode;
  final String? image;
  final String status;

  Product({
    required this.id,
    required this.categoryId,
    this.category,
    required this.productCode,
    required this.productName,
    this.description,
    this.costPrice,
    this.sellingPrice,
    required this.stockQty,
    this.barcode,
    this.image,
    required this.status,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      categoryId: json['category_id'] is int ? json['category_id'] : int.tryParse(json['category_id']?.toString() ?? '0') ?? 0,
      category: json['category'] != null ? Category.fromJson(json['category']) : null,
      productCode: json['product_code']?.toString() ?? '',
      productName: json['product_name']?.toString() ?? '',
      description: json['description']?.toString(),
      costPrice: json['cost_price'] != null ? double.tryParse(json['cost_price'].toString()) : null,
      sellingPrice: json['selling_price'] != null ? double.tryParse(json['selling_price'].toString()) : null,
      stockQty: json['stock_qty'] != null ? (json['stock_qty'] is int ? json['stock_qty'] : int.tryParse(json['stock_qty'].toString()) ?? 0) : 0,
      barcode: json['barcode']?.toString(),
      image: json['image']?.toString(),
      status: json['status']?.toString() ?? 'Active',
    );
  }
}
