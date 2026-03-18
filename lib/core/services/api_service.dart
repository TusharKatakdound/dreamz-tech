import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/logger.dart';

class ApiService {
  static const int timeoutSeconds = 15;

  Future<dynamic> post(String url, Map<String, dynamic> body) async {
    try {
      AppLogger.i('POST Request to: $url');
      AppLogger.i('Body: $body');

      final uri = Uri.parse(url);
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: timeoutSeconds));

      AppLogger.i('Response Status: ${response.statusCode}');
      AppLogger.i('Response Body: ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (response.body.isEmpty) return {'success': true};
        try {
          return jsonDecode(response.body);
        } catch (_) {
          return {'success': true, 'data': response.body};
        }
      } else {
        throw Exception(_handleError(response));
      }
    } catch (e) {
      AppLogger.e('API Exception: $e');
      throw Exception(_formatException(e));
    }
  }

  String _handleError(http.Response response) {
    switch (response.statusCode) {
      case 400:
        return 'Invalid credentials or bad request (400)';
      case 401:
        return 'Unauthorized access (401)';
      case 403:
        return 'Forbidden (403)';
      case 404:
        return 'Not found (404)';
      case 500:
        return 'Server error (500)';
      default:
        return 'Unexpected Error: ${response.statusCode}';
    }
  }

  String _formatException(dynamic exception) {
    if (exception.toString().contains('TimeoutException')) {
      return 'Request Timeout. Please try again.';
    } else if (exception.toString().contains('SocketException')) {
      return 'No Internet Connection.';
    }
    return exception.toString().replaceAll('Exception: ', '');
  }
}
