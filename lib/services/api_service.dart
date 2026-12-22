import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/library_title.dart';
import './session_service.dart';

class ApiException implements Exception {
  final String message;

  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const String _configuredBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2/OnlineLibraryApi';
    }
    return 'http://localhost/OnlineLibraryApi';
  }

  static Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final headers = await _headers(includeJsonContentType: true);
    final response = await http
        .post(
          Uri.parse('$baseUrl/$path'),
          headers: headers,
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));
    return _decode(response);
  }

  static Future<Map<String, dynamic>> _get(String path) async {
    final headers = await _headers();
    final response = await http
        .get(Uri.parse('$baseUrl/$path'), headers: headers)
        .timeout(const Duration(seconds: 15));
    return _decode(response);
  }

  static Future<Map<String, String>> _headers({
    bool includeJsonContentType = false,
  }) async {
    final headers = <String, String>{};
    if (includeJsonContentType) {
      headers['Content-Type'] = 'application/json';
    }
    final token = await SessionService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Map<String, dynamic> _decode(http.Response response) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      throw const ApiException('The server returned an invalid response.');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('The server response format is invalid.');
    }
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['status'] != 'success') {
      throw ApiException(
        decoded['message']?.toString() ?? 'The request could not be completed.',
      );
    }
    return decoded;
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    return _post('auth/login.php', {'email': email, 'password': password});
  }

  static Future<void> logout() async {
    await _post('auth/logout.php', {});
  }

  static Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    return _post('auth/register.php', {
      'full_name': fullName,
      'email': email,
      'password': password,
    });
  }

  static Future<Map<String, dynamic>> requestPasswordReset(String email) async {
    return _post('auth/request_password_reset.php', {'email': email});
  }

  static Future<Map<String, dynamic>> resetPassword(
    String token,
    String password,
  ) async {
    return _post('auth/reset_password.php', {
      'token': token,
      'password': password,
    });
  }

  static Future<List<LibraryTitle>> getTitles({
    String search = '',
    String category = 'All',
  }) async {
    final params = <String>[];
    if (search.trim().isNotEmpty) {
      params.add('search=${Uri.encodeQueryComponent(search.trim())}');
    }
    if (category != 'All') {
      params.add('category=${Uri.encodeQueryComponent(category)}');
    }
    final suffix = params.isEmpty ? '' : '?${params.join('&')}';
    final body = await _get('titles.php$suffix');
    final data = body['data'];
    if (data is! List) {
      throw const ApiException('No title data was returned.');
    }
    final titles = data
        .whereType<Map>()
        .map((item) => LibraryTitle.fromJson(Map<String, dynamic>.from(item)))
        .toList();
    return titles;
  }

  static Future<List<LibraryTitle>> getStaffTitles() async {
    final body = await _get('staff/catalog.php');
    final data = body['data'];
    if (data is! List) {
      throw const ApiException('No staff catalog data was returned.');
    }
    return data
        .whereType<Map>()
        .map((item) => LibraryTitle.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<List<Map<String, dynamic>>> getLibrarians() async {
    final body = await _get('admin/librarians.php');
    final data = body['data'];
    if (data is! List) {
      throw const ApiException('No librarian account data was returned.');
    }
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> createLibrarian({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await _post('admin/librarians.php', {
      'full_name': fullName,
      'email': email,
      'password': password,
    });
  }

  static Future<void> setTitleBorrowingEnabled(
    int titleId,
    bool enabled,
  ) async {
    await _post('staff/catalog.php', {
      'title_id': titleId,
      'borrowing_enabled': enabled,
    });
  }

  static Future<List<Map<String, dynamic>>> getLoans(int userId) async {
    final body = await _get('loans.php?user_id=$userId');
    final data = body['data'];
    if (data is! List) {
      throw const ApiException('No loan data was returned.');
    }
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<List<Map<String, dynamic>>> getHolds(int userId) async {
    final body = await _get('holds.php?user_id=$userId');
    final data = body['data'];
    if (data is! List) {
      throw const ApiException('No hold data was returned.');
    }
    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<Map<String, dynamic>> getAccount(int userId) async {
    final body = await _get('account.php?user_id=$userId');
    final data = body['data'];
    if (data is! Map) {
      throw const ApiException('No account data was returned.');
    }
    return Map<String, dynamic>.from(data);
  }

  static Future<Map<String, dynamic>> borrow(int userId, int titleId) async {
    return _post('actions.php', {
      'action': 'borrow',
      'user_id': userId,
      'title_id': titleId,
    });
  }

  static Future<Map<String, dynamic>> joinWaitlist(
    int userId,
    int titleId,
  ) async {
    return _post('actions.php', {
      'action': 'hold',
      'user_id': userId,
      'title_id': titleId,
    });
  }

  static Future<Map<String, dynamic>> renewLoan(int userId, int loanId) async {
    return _post('actions.php', {
      'action': 'renew',
      'user_id': userId,
      'loan_id': loanId,
    });
  }

  static Future<Map<String, dynamic>> returnLoan(int userId, int loanId) async {
    return _post('actions.php', {
      'action': 'return',
      'user_id': userId,
      'loan_id': loanId,
    });
  }
}
