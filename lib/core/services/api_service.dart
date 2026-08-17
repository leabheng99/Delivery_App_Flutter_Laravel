import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/category_model.dart';
import '../../models/restaurant_model.dart';
import '../../models/food_model.dart';
import 'auth_service.dart';

class ApiService {
  static String get baseUrl {
    // This IP is automatically updated by start_server.bat
    return 'http://192.168.217.41:8000/api';
  }

  static Future<List<FoodCategory>> getCategories() async {
    final response = await http.get(Uri.parse('$baseUrl/categories'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => FoodCategory(
        id: json['id']?.toString() ?? '',
        name: json['category_name']?.toString() ?? json['name']?.toString() ?? 'Category',
        iconUrl: json['iconUrl']?.toString() ?? 'https://cdn-icons-png.flaticon.com/512/3075/3075977.png',
      )).toList();
    } else {
      throw Exception('Failed to load categories');
    }
  }

  static Future<List<Restaurant>> getRestaurants() async {
    final response = await http.get(Uri.parse('$baseUrl/restaurants'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Restaurant(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Restaurant',
        imageUrl: json['imageUrl']?.toString() ?? 'https://images.unsplash.com/photo-1514933651103-005eec06c04b?w=500&q=80',
        rating: double.tryParse(json['rating']?.toString() ?? '0') ?? 0.0,
        deliveryTime: json['deliveryTime']?.toString() ?? '30 min',
        distance: double.tryParse(json['distance']?.toString() ?? '0') ?? 0.0,
        deliveryFee: double.tryParse(json['deliveryFee']?.toString() ?? '0') ?? 0.0,
        categories: json['categories'] != null ? List<String>.from(json['categories']) : [],
      )).toList();
    } else {
      throw Exception('Failed to load restaurants');
    }
  }

  static Future<List<Food>> getFoods() async {
    final response = await http.get(Uri.parse('$baseUrl/foods'));
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Food(
        id: json['id']?.toString() ?? '',
        restaurantId: json['restaurantId']?.toString() ?? json['restaurant_id']?.toString() ?? '1',
        name: json['name']?.toString() ?? json['product_name']?.toString() ?? 'Food',
        description: json['description']?.toString() ?? '',
        imageUrl: json['imageUrl']?.toString() ?? json['image']?.toString() ?? 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=500&q=80',
        price: double.tryParse(json['price']?.toString() ?? json['selling_price']?.toString() ?? '0') ?? 0.0,
        oldPrice: double.tryParse(json['oldPrice']?.toString() ?? json['cost_price']?.toString() ?? ''),
        rating: double.tryParse(json['rating']?.toString() ?? '0') ?? 0.0,
        stockQty: int.tryParse(json['stock_qty']?.toString() ?? '0') ?? 0,
        ingredients: json['ingredients'] != null ? List<String>.from(json['ingredients']) : [],
        extraToppings: json['extraToppings'] != null ? List<String>.from(json['extraToppings']) : [],
      )).toList();
    } else {
      throw Exception('Failed to load foods');
    }
  }

  static Future<List<Food>> getFavorites() async {
    if (AuthService.token == null) return [];
    
    final response = await http.get(
      Uri.parse('$baseUrl/favorites'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer ${AuthService.token}',
      }
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((item) {
        final foodJson = item['food'];
        return Food(
          id: foodJson['id']?.toString() ?? '',
          restaurantId: foodJson['restaurant_id']?.toString() ?? '1',
          name: foodJson['product_name']?.toString() ?? 'Food',
          description: foodJson['description']?.toString() ?? '',
          imageUrl: foodJson['image']?.toString() ?? 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=500&q=80',
          price: double.tryParse(foodJson['selling_price']?.toString() ?? '0') ?? 0.0,
          oldPrice: double.tryParse(foodJson['cost_price']?.toString() ?? ''),
          rating: double.tryParse(foodJson['rating']?.toString() ?? '0') ?? 0.0,
          stockQty: int.tryParse(foodJson['stock_qty']?.toString() ?? '0') ?? 0,
          ingredients: foodJson['ingredients'] != null ? List<String>.from(foodJson['ingredients']) : [],
          extraToppings: foodJson['extraToppings'] != null ? List<String>.from(foodJson['extraToppings']) : [],
        );
      }).toList();
    } else {
      throw Exception('Failed to load favorites');
    }
  }

  static Future<bool> toggleFavorite(String foodId) async {
    if (AuthService.token == null) return false;
    
    final response = await http.post(
      Uri.parse('$baseUrl/favorites/toggle'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${AuthService.token}',
      },
      body: json.encode({'food_id': foodId})
    );
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['is_favorite'] == true;
    }
    return false;
  }
}
