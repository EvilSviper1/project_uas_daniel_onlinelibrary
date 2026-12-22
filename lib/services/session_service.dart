import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const _userIdKey = 'online_library_user_id';
  static const _fullNameKey = 'online_library_full_name';
  static const _emailKey = 'online_library_email';
  static const _accessTokenKey = 'online_library_access_token';
  static const _roleKey = 'online_library_role';

  static Future<void> saveUser({
    required int userId,
    required String fullName,
    required String email,
    required String accessToken,
    required String role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userIdKey, userId);
    await prefs.setString(_fullNameKey, fullName);
    await prefs.setString(_emailKey, email);
    await prefs.setString(_accessTokenKey, accessToken);
    await prefs.setString(_roleKey, role);
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  static Future<String?> getFullName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_fullNameKey);
  }

  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_accessTokenKey);
  }

  static Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await prefs.remove(_fullNameKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_accessTokenKey);
    await prefs.remove(_roleKey);
  }
}
