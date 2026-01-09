import 'dart:convert';
import 'package:laundry_admin/src/api/api_client.dart';
import 'package:flutter/foundation.dart';

class OrderController {

  Future<List<dynamic>> getAllOrders() async {
    final response = await ApiClient.get('/orders');

    if (response.statusCode != 200) {
      throw Exception("Error fetching orders");
    }

    final body = jsonDecode(response.body);

    if (body is! Map || body['data'] is! List) {
      throw Exception("Invalid orders format");
    }

    return body['data'] as List<dynamic>;
  }


  Future<bool> createOrder(Map<String, dynamic> data) async {
    try {
      final response = await ApiClient.post('/add/orders', data);
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      debugPrint("Create Order Error: $e");
      return false;
    }
  }

  Future<bool> updateOrderStatus(String orderId, String newStatus) async {
    try {
      final response = await ApiClient.put(
        '/orders/$orderId/status',
        {"status": newStatus},
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Update Error: $e");
      return false;
    }
  }
}
