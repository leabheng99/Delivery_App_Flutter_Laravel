import 'dart:io';
import 'package:dio/dio.dart';
import '../models/restaurant_model.dart';
import '../core/network/admin_api_client.dart';

class AdminRestaurantRepository {
  final AdminApiClient _apiClient;

  AdminRestaurantRepository(this._apiClient);

  Future<List<Restaurant>> getRestaurants() async {
    final response = await _apiClient.dio.get('restaurants');
    return (response.data as List).map((json) => Restaurant.fromJson(json)).toList();
  }

  Future<Restaurant> createRestaurant(Map<String, dynamic> data, File? imageFile) async {
    if (imageFile != null) {
      data['imageUrl'] = await MultipartFile.fromFile(imageFile.path);
    }
    FormData formData = FormData.fromMap(data);
    final response = await _apiClient.dio.post('restaurants', data: formData);
    return Restaurant.fromJson(response.data);
  }

  Future<Restaurant> updateRestaurant(String id, Map<String, dynamic> data, File? imageFile) async {
    if (imageFile != null) {
      data['imageUrl'] = await MultipartFile.fromFile(imageFile.path);
    }
    data['_method'] = 'PUT';
    FormData formData = FormData.fromMap(data);
    final response = await _apiClient.dio.post('restaurants/$id', data: formData);
    return Restaurant.fromJson(response.data);
  }

  Future<void> deleteRestaurant(String id) async {
    await _apiClient.dio.delete('restaurants/$id');
  }
}
