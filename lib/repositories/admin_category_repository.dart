import 'package:dio/dio.dart';
import '../models/category.dart';
import '../core/network/admin_api_client.dart';

class AdminCategoryRepository {
  final AdminApiClient _apiClient;

  AdminCategoryRepository(this._apiClient);

  Future<List<Category>> getCategories({int page = 1, String? search}) async {
    final response = await _apiClient.dio.get('categories', queryParameters: {
      'page': page,
      if (search != null) 'search': search,
    });
    
    final List data = response.data['data'];
    return data.map((json) => Category.fromJson(json)).toList();
  }

  Future<Category> createCategory(Category category) async {
    final response = await _apiClient.dio.post('categories', data: category.toJson());
    return Category.fromJson(response.data['data']);
  }

  Future<Category> updateCategory(int id, Category category) async {
    final response = await _apiClient.dio.put('categories/$id', data: category.toJson());
    return Category.fromJson(response.data['data']);
  }

  Future<void> deleteCategory(int id) async {
    await _apiClient.dio.delete('categories/$id');
  }
}
