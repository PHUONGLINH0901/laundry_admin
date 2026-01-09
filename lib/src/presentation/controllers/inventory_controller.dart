import 'dart:convert';
import 'package:laundry_admin/src/api/api_client.dart';

class InventoryController {
  
  Future<dynamic> getInventory() async {
    try {
      final response = await ApiClient.get('/inventory');
      if (response.statusCode == 200) {
        return response.body;
      } else {
        throw Exception("Lấy danh sách vật tư thất bại");
      }
    } catch (e) {
      throw Exception("Lỗi kết nối: $e");
    }
  }

  Future<bool> addInventory(String jsonData) async {
    try {
      final Map<String, dynamic> body = json.decode(jsonData);
      
      final response = await ApiClient.post('/created/inventory', body);
      
      return response.statusCode == 201; 
    } catch (e) {
      return false;
    }
  }
}