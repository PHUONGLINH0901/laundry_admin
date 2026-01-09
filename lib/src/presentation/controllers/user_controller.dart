import 'package:laundry_admin/src/api/api_client.dart';

class UserController {
  Future<dynamic> getAllUsers() async {
    final response = await ApiClient.get('/users');
    return response.statusCode == 200 ? response.body : throw Exception("Error");
  }

Future<bool> addUser(Map<String, dynamic> userData) async {
    try {
      final response = await ApiClient.post('/add/users', userData);
      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateUser(String id, Map<String, dynamic> updatedData) async {
    try {
      final response = await ApiClient.put('/updated/users/$id', updatedData);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}