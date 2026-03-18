import '../../core/constants/api_constants.dart';
import '../../core/services/api_service.dart';

class AuthProvider {
  final ApiService _apiService;

  AuthProvider(this._apiService);

  Future<dynamic> login(String username, String password) async {
    final endpoint = '${ApiConstants.baseUrl}${ApiConstants.loginEndpoint}';
    final result = await _apiService.post(endpoint, {
      'username': username,
      'password': password,
    });
    return result;
  }
}
