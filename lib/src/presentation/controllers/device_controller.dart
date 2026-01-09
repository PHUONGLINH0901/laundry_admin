import 'package:laundry_admin/src/api/api_client.dart';

class DeviceController {
  Future<dynamic> getAllDevices() async {
    final response = await ApiClient.get('/devices');
    return response.statusCode == 200 ? response.body : throw Exception("Error");
  }
}