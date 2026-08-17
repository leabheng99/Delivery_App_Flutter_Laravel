import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/network/admin_api_client.dart';
import '../repositories/admin_category_repository.dart';
import '../repositories/admin_product_repository.dart';
import '../repositories/admin_restaurant_repository.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/restaurant_model.dart';
import '../models/delivery.dart';
import '../models/user.dart';

final adminApiClientProvider = Provider((ref) => AdminApiClient());

final adminCategoryRepositoryProvider = Provider((ref) {
  return AdminCategoryRepository(ref.watch(adminApiClientProvider));
});

final adminProductRepositoryProvider = Provider((ref) {
  return AdminProductRepository(ref.watch(adminApiClientProvider));
});

final adminRestaurantRepositoryProvider = Provider((ref) {
  return AdminRestaurantRepository(ref.watch(adminApiClientProvider));
});

// Category State
final categoriesProvider = FutureProvider.autoDispose<List<Category>>((ref) async {
  final repo = ref.watch(adminCategoryRepositoryProvider);
  return repo.getCategories();
});

// Product State
final productsProvider = FutureProvider.autoDispose<List<Product>>((ref) async {
  final repo = ref.watch(adminProductRepositoryProvider);
  return repo.getProducts();
});

// Restaurant State
final restaurantsProvider = FutureProvider.autoDispose<List<Restaurant>>((ref) async {
  final repo = ref.watch(adminRestaurantRepositoryProvider);
  return repo.getRestaurants();
});

// Admin Orders State
final adminOrdersProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final client = ref.watch(adminApiClientProvider);
  final response = await client.dio.get('orders');
  return response.data['orders'] as List<dynamic>;
});

// Deliveries State
final deliveriesProvider = FutureProvider.autoDispose<List<Delivery>>((ref) async {
  final client = ref.watch(adminApiClientProvider);
  final response = await client.dio.get('deliveries');
  return (response.data as List).map((json) => Delivery.fromJson(json)).toList();
});

class AdminDeliveryRepository {
  final AdminApiClient client;
  AdminDeliveryRepository(this.client);

  Future<Delivery> createDelivery(Delivery delivery) async {
    final response = await client.dio.post('deliveries', data: delivery.toJson());
    return Delivery.fromJson(response.data);
  }

  Future<Delivery> updateDelivery(int id, Delivery delivery) async {
    final response = await client.dio.put('deliveries/$id', data: delivery.toJson());
    return Delivery.fromJson(response.data);
  }

  Future<void> deleteDelivery(int id) async {
    await client.dio.delete('deliveries/$id');
  }
}

final adminDeliveryRepositoryProvider = Provider((ref) {
  return AdminDeliveryRepository(ref.watch(adminApiClientProvider));
});

// Users State
final usersProvider = FutureProvider.family.autoDispose<List<User>, String>((ref, role) async {
  final client = ref.watch(adminApiClientProvider);
  final response = await client.dio.get('users', queryParameters: {'role': role});
  return (response.data as List).map((json) => User.fromJson(json)).toList();
});

class AdminUserRepository {
  final AdminApiClient client;
  AdminUserRepository(this.client);

  Future<User> createUser(Map<String, dynamic> data) async {
    final response = await client.dio.post('users', data: data);
    return User.fromJson(response.data);
  }

  Future<User> updateUser(int id, Map<String, dynamic> data) async {
    final response = await client.dio.put('users/$id', data: data);
    return User.fromJson(response.data);
  }

  Future<void> deleteUser(int id) async {
    await client.dio.delete('users/$id');
  }
}

final adminUserRepositoryProvider = Provider((ref) {
  return AdminUserRepository(ref.watch(adminApiClientProvider));
});
