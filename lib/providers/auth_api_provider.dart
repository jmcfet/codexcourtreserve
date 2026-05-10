import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/app_user.dart';

class AuthApiProvider {
  AuthApiProvider({
    http.Client? client,
    Uri? tokenEndpoint,
  })  : _client = client ?? http.Client(),
        tokenEndpoint = tokenEndpoint ?? Uri.https('landingstennis.com', '/Token');

  final http.Client _client;
  final Uri tokenEndpoint;

  Future<AuthToken> requestToken({
    required String userName,
    required String password,
  }) async {
    final response = await _client.post(
      tokenEndpoint,
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'grant_type': 'password',
        'username': userName,
        'password': password,
      },
    );

    final decoded = _decodeResponse(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthException(
        _readString(decoded, const ['error_description', 'message', 'error']) ??
            'Login failed with HTTP ${response.statusCode}.',
      );
    }

    final accessToken = _readString(decoded, const ['access_token', 'accessToken']);
    if (accessToken == null || accessToken.isEmpty) {
      throw const AuthException('Token endpoint did not return an access token.');
    }

    final expiresInSeconds = int.tryParse(
      _readString(decoded, const ['expires_in', 'expiresIn']) ?? '',
    );

    return AuthToken(
      accessToken: accessToken,
      tokenType: _readString(decoded, const ['token_type', 'tokenType']) ?? 'Bearer',
      userName: _readString(decoded, const [
            'userName',
            'username',
            'name',
            'displayName',
          ]) ??
          userName,
      email: _readString(decoded, const ['email', 'emailAddress']) ??
          _emailFromUserName(userName),
      role: _roleFromToken(decoded),
      expiresAt: expiresInSeconds == null
          ? null
          : DateTime.now().add(Duration(seconds: expiresInSeconds)),
    );
  }

  void close() {
    _client.close();
  }

  Map<String, dynamic> _decodeResponse(String body) {
    if (body.trim().isEmpty) {
      return const {};
    }
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      return const {};
    }
    return const {};
  }

  static AppRole _roleFromToken(Map<String, dynamic> json) {
    final roleValue = _readString(json, const [
      'role',
      'roles',
      'userRole',
      'user_type',
    ]);
    if (roleValue != null && roleValue.toLowerCase().contains('admin')) {
      return AppRole.admin;
    }
    return AppRole.user;
  }

  static String? _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key] ?? _readCaseInsensitive(json, key);
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return null;
  }

  static Object? _readCaseInsensitive(Map<String, dynamic> json, String key) {
    final normalizedKey = key.toLowerCase();
    for (final entry in json.entries) {
      if (entry.key.toLowerCase() == normalizedKey) {
        return entry.value;
      }
    }
    return null;
  }

  static String _emailFromUserName(String userName) {
    if (userName.contains('@')) {
      return userName;
    }
    final handle = userName.toLowerCase().replaceAll(' ', '.');
    return '$handle@example.com';
  }
}

class AuthToken {
  const AuthToken({
    required this.accessToken,
    required this.tokenType,
    required this.userName,
    required this.email,
    required this.role,
    this.expiresAt,
  });

  final String accessToken;
  final String tokenType;
  final String userName;
  final String email;
  final AppRole role;
  final DateTime? expiresAt;
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
