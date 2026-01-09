// import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import 'package:laundry_admin/src/api/api_client.dart';
// import 'package:laundry_admin/src/features/admin_session.dart';
//
// class AuthAdminController {
//
//   static Future<Map<String, dynamic>> login(String username, String password) async {
//     try {
//       String encodedUser = base64.encode(utf8.encode(username));
//       String encodedPass = base64.encode(utf8.encode(password));
//       final response = await ApiClient.post(
//         '/login',
//         {
//           'username': encodedUser,
//           'password': encodedPass,
//         },
//       );
//
//       final data = jsonDecode(response.body);
//
//       if (response.statusCode == 200) {
//         if (data['data'] != null) {
//           AdminSession().adminData = data['data'];
//         }
//
//         return {
//           'success': true,
//           'message': data['message'] ?? 'Thành công',
//           'data': data['data']
//         };
//       } else {
//         return {
//           'success': false,
//           'message': data['message'] ?? 'Tài khoản hoặc mật khẩu không chính xác'
//         };
//       }
//     } catch (e) {
//       return {
//         'success': false,
//         'message': 'Lỗi kết nối: ${e.toString()}'
//       };
//     }
//   }
// }
import 'dart:convert';
import 'package:laundry_admin/src/api/api_client.dart';
import 'package:laundry_admin/src/features/admin_session.dart';

class AuthAdminController {

  static Future<Map<String, dynamic>> login(
      String username,
      String password,
      ) async {
    try {
      // 1. Encode base64 (đúng với backend)
      final encodedUser = base64.encode(utf8.encode(username));
      final encodedPass = base64.encode(utf8.encode(password));

      // 2. Call API
      final response = await ApiClient.post(
        '/login',
        {
          'username': encodedUser,
          'password': encodedPass,
        },
      );

      final body = jsonDecode(response.body);

      // 3. Login OK
      if (response.statusCode == 200 && body['success'] == true) {

        // 🔥 QUAN TRỌNG: lưu token
        AdminSession().token = body['token'];

        // lưu admin info
        AdminSession().adminData = body['data'];

        return {
          'success': true,
          'message': body['message'] ?? 'Đăng nhập thành công',
          'data': body['data'],
        };
      }

      // 4. Login fail
      return {
        'success': false,
        'message': body['message'] ?? 'Sai tài khoản hoặc mật khẩu',
      };

    } catch (e) {
      return {
        'success': false,
        'message': 'Lỗi kết nối: $e',
      };
    }
  }
}
