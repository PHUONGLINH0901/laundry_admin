import 'package:laundry_admin/src/api/api_client.dart';

class RevenueController {
  Future<dynamic> getTotalRevenues() async {
    final response = await ApiClient.get('/revenues');
    return response.statusCode == 200 ? response.body : throw Exception("Error");
  }
}