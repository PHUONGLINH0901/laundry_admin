import 'package:laundry_admin/src/api/api_client.dart';

class AdminController {
  Future<dynamic> getAllAdmins() async {
    final response = await ApiClient.get('/users');
    return response.statusCode == 200 ? response.body : throw Exception("Error");
  }
}