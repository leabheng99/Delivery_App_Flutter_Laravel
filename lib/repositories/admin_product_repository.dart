import 'dart:io';
import 'package:dio/dio.dart';
import '../models/product.dart';
import '../core/network/admin_api_client.dart';

class AdminProductRepository {
  final AdminApiClient _apiClient;

  AdminProductRepository(this._apiClient);

  Future<List<Product>> getProducts({int page = 1, String? search, int? categoryId}) async {
    final response = await _apiClient.dio.get('products', queryParameters: {
      'page': page,
      if (search != null) 'search': search,
      if (categoryId != null) 'category_id': categoryId,
    });
    
    final List data = response.data['data'];
    return data.map((json) => Product.fromJson(json)).toList();
  }

  Future<Product> createProduct(Map<String, dynamic> data, File? imageFile) async {
    if (imageFile != null) {
      data['image'] = await MultipartFile.fromFile(imageFile.path);
    }
    
    FormData formData = FormData.fromMap(data);
    final response = await _apiClient.dio.post('products', data: formData);
    return Product.fromJson(response.data['data']);
  }

  Future<Product> updateProduct(int id, Map<String, dynamic> data, File? imageFile) async {
    if (imageFile != null) {
      data['image'] = await MultipartFile.fromFile(imageFile.path);
    }
    
    // Laravel requires _method=PUT for multipart/form-data
    data['_method'] = 'PUT';
    FormData formData = FormData.fromMap(data);
    
    final response = await _apiClient.dio.post('products/$id', data: formData);
    return Product.fromJson(response.data['data']);
  }

  Future<void> deleteProduct(int id) async {
    await _apiClient.dio.delete('products/$id');
  }

  Future<void> recordStockMovement(int productId, int quantity, String type) async {
    await _apiClient.dio.post('stocks', data: {
      'product_id': productId,
      'quantity': quantity,
      'type': type,
    });
  }
}
