// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:flutter_dotenv/flutter_dotenv.dart';
//
// class ApiClient {
//   static String get baseUrl {
//     final url = dotenv.env['BASE_URL'] ?? 'URL_NOT_FOUND';
//     print('BASE_URL => $url');
//     return url;
//   }
//
//   // ================== GET ==================
//   static Future<http.Response> get(String endpoint) async {
//     final fullUrl = '$baseUrl$endpoint';
//
//     print('==============================');
//     print('GET API => $fullUrl');
//
//     try {
//       final response = await http
//           .get(
//         Uri.parse(fullUrl),
//         headers: {"Content-Type": "application/json"},
//       )
//           .timeout(const Duration(seconds: 10));
//
//       _debugResponse(response);
//       return response;
//     } catch (e) {
//       print('GET ERROR => $e');
//       rethrow;
//     }
//   }
//
//   // ================== POST ==================
//   static Future<http.Response> post(
//       String endpoint,
//       Map<String, dynamic> body,
//       ) async {
//     final fullUrl = '$baseUrl$endpoint';
//
//     print('==============================');
//     print('POST API => $fullUrl');
//     print('BODY => $body');
//
//     try {
//       final response = await http
//           .post(
//         Uri.parse(fullUrl),
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode(body),
//       )
//           .timeout(const Duration(seconds: 10));
//
//       _debugResponse(response);
//       return response;
//     } catch (e) {
//       print('POST ERROR => $e');
//       rethrow;
//     }
//   }
//
//   // ================== PUT ==================
//   static Future<http.Response> put(
//       String endpoint,
//       Map<String, dynamic> body,
//       ) async {
//     final fullUrl = '$baseUrl$endpoint';
//
//     print('==============================');
//     print('PUT API => $fullUrl');
//     print('BODY => $body');
//
//     try {
//       final response = await http
//           .put(
//         Uri.parse(fullUrl),
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode(body),
//       )
//           .timeout(const Duration(seconds: 10));
//
//       _debugResponse(response);
//       return response;
//     } catch (e) {
//       print('PUT ERROR => $e');
//       rethrow;
//     }
//   }
//
//   // ================== PATCH ==================
//   static Future<http.Response> patch(
//       String endpoint,
//       Map<String, dynamic> body,
//       ) async {
//     final fullUrl = '$baseUrl$endpoint';
//
//     print('==============================');
//     print('PATCH API => $fullUrl');
//     print('BODY => $body');
//
//     try {
//       final response = await http
//           .patch(
//         Uri.parse(fullUrl),
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode(body),
//       )
//           .timeout(const Duration(seconds: 10));
//
//       _debugResponse(response);
//       return response;
//     } catch (e) {
//       print('PATCH ERROR => $e');
//       rethrow;
//     }
//   }
//
//   // ================== DEBUG ==================
//   static void _debugResponse(http.Response response) {
//     print('STATUS CODE => ${response.statusCode}');
//     print('CONTENT-TYPE => ${response.headers['content-type']}');
//     print('RESPONSE BODY =>');
//     print(response.body);
//     print('==============================');
//   }
// }
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../features/admin_session.dart';

class ApiClient {
  // ================== BASE URL ==================
  static String get baseUrl {
    final url = dotenv.env['BASE_URL'] ?? 'URL_NOT_FOUND';
    print('BASE_URL => $url');
    return url;
  }

  // ================== HEADERS (QUAN TRỌNG) ==================
  static Map<String, String> _headers() {
    return {
      "Content-Type": "application/json",
      if (AdminSession().token != null)
        "Authorization": "Bearer ${AdminSession().token}",
    };
  }

  // ================== GET ==================
  static Future<http.Response> get(String endpoint) async {
    final fullUrl = '$baseUrl$endpoint';

    print('==============================');
    print('GET API => $fullUrl');
    print('TOKEN => ${AdminSession().token}');

    try {
      final response = await http
          .get(
        Uri.parse(fullUrl),
        headers: _headers(),
      )
          .timeout(const Duration(seconds: 10));

      _debugResponse(response);
      return response;
    } catch (e) {
      print('GET ERROR => $e');
      rethrow;
    }
  }

  // ================== POST ==================
  static Future<http.Response> post(
      String endpoint,
      Map<String, dynamic> body,
      ) async {
    final fullUrl = '$baseUrl$endpoint';

    print('==============================');
    print('POST API => $fullUrl');
    print('TOKEN => ${AdminSession().token}');
    print('BODY => $body');

    try {
      final response = await http
          .post(
        Uri.parse(fullUrl),
        headers: _headers(),
        body: jsonEncode(body),
      )
          .timeout(const Duration(seconds: 10));

      _debugResponse(response);
      return response;
    } catch (e) {
      print('POST ERROR => $e');
      rethrow;
    }
  }

  // ================== PUT ==================
  static Future<http.Response> put(
      String endpoint,
      Map<String, dynamic> body,
      ) async {
    final fullUrl = '$baseUrl$endpoint';

    print('==============================');
    print('PUT API => $fullUrl');
    print('TOKEN => ${AdminSession().token}');
    print('BODY => $body');

    try {
      final response = await http
          .put(
        Uri.parse(fullUrl),
        headers: _headers(),
        body: jsonEncode(body),
      )
          .timeout(const Duration(seconds: 10));

      _debugResponse(response);
      return response;
    } catch (e) {
      print('PUT ERROR => $e');
      rethrow;
    }
  }

  // ================== PATCH ==================
  static Future<http.Response> patch(
      String endpoint,
      Map<String, dynamic> body,
      ) async {
    final fullUrl = '$baseUrl$endpoint';

    print('==============================');
    print('PATCH API => $fullUrl');
    print('TOKEN => ${AdminSession().token}');
    print('BODY => $body');

    try {
      final response = await http
          .patch(
        Uri.parse(fullUrl),
        headers: _headers(),
        body: jsonEncode(body),
      )
          .timeout(const Duration(seconds: 10));

      _debugResponse(response);
      return response;
    } catch (e) {
      print('PATCH ERROR => $e');
      rethrow;
    }
  }

  // ================== DEBUG ==================
  static void _debugResponse(http.Response response) {
    print('STATUS CODE => ${response.statusCode}');
    print('CONTENT-TYPE => ${response.headers['content-type']}');
    print('RESPONSE BODY =>');
    print(response.body);
    print('==============================');
  }
}
