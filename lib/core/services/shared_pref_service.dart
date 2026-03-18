import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefService {
  static const String keyUsername = 'key_username';
  static const String keyLoginTime = 'key_login_time';
  static const String keyIsLoggedIn = 'key_is_logged_in';

  Future<void> saveUserSession(String username, DateTime loginTime) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyUsername, username);
    await prefs.setString(keyLoginTime, loginTime.toIso8601String());
    await prefs.setBool(keyIsLoggedIn, true);
  }

  Future<Map<String, String>?> getUserSession() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(keyIsLoggedIn) ?? false;
    if (!isLoggedIn) return null;

    final username = prefs.getString(keyUsername);
    final loginTime = prefs.getString(keyLoginTime);

    if (username != null && loginTime != null) {
      return {
        'username': username,
        'loginTime': loginTime,
      };
    }
    return null;
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(keyUsername);
    await prefs.remove(keyLoginTime);
    await prefs.remove(keyIsLoggedIn);
  }
}
