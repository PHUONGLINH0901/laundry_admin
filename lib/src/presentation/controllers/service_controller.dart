import 'dart:convert';

import 'package:laundry_admin/src/api/api_client.dart';

class ServiceController {
  Future<List<dynamic>> getAllServices() async {
    final response = await ApiClient.get('/services');

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body);
      return body['data']; // ✅ CHỈ LẤY LIST
    } else {
      throw Exception("Error");
    }
  }


  Future<bool> addService(Map<String, dynamic> data) async {
    try {
      final response = await ApiClient.post('/add/services', data);
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateServiceFull(String id, int newPrice, List<String> tags) async {
    try {
      final response = await ApiClient.put('/services/$id', {
        "service_weight": newPrice,
        "service_tags": tags
      });
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}