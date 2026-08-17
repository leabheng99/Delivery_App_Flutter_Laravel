import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';
import 'auth_service.dart';

class OrderService {
  static Future<Map<String, dynamic>> placeOrder({
    required double totalAmount,
    required String deliveryAddress,
    required String paymentMethod,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final token = AuthService.token;
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/orders'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'total_amount': totalAmount,
          'delivery_address': deliveryAddress,
          'payment_method': paymentMethod,
          'items': items,
        }),
      ).timeout(const Duration(seconds: 30));

      final data = json.decode(response.body);

      if (response.statusCode == 201) {
        return {'success': true, 'order_id': data['order_id']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to place order.'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  static Future<Map<String, dynamic>> validateStock({
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      final token = AuthService.token;
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.post(
        Uri.parse('${ApiService.baseUrl}/orders/validate-stock'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'items': items}),
      ).timeout(const Duration(seconds: 15));

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to validate stock.'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  static Future<List<dynamic>> getOrders() async {
    try {
      final token = AuthService.token;
      if (token == null) return [];

      final response = await http.get(
        Uri.parse('${ApiService.baseUrl}/orders'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['orders'] ?? [];
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}
