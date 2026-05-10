import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/member.dart';

abstract class MemberDatabaseProvider {
  Future<List<Member>> getMembers();

  void close();
}

class LandingTennisMemberDatabaseProvider implements MemberDatabaseProvider {
  LandingTennisMemberDatabaseProvider({
    http.Client? client,
    Uri? endpoint,
  })  : _client = client ?? http.Client(),
        endpoint =
            endpoint ?? Uri.https('landingstennis.com', '/api/Account/getUsers');

  final http.Client _client;
  final Uri endpoint;

  @override
  Future<List<Member>> getMembers() async {
    final response = await _client.get(
      endpoint,
      headers: const {
        'Accept': 'application/json',
      },
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MemberDatabaseException(
        'Member API returned HTTP ${response.statusCode}.',
      );
    }

    final decoded = jsonDecode(response.body);
    final rows = _extractRows(decoded);
    return rows
        .map(Member.fromJson)
        .where((member) => member.name.isNotEmpty)
        .toList();
  }

  @override
  void close() {
    _client.close();
  }

  List<Map<String, dynamic>> _extractRows(Object? decoded) {
    if (decoded is List) {
      return decoded.whereType<Map<String, dynamic>>().toList();
    }

    if (decoded is Map<String, dynamic>) {
      for (final key in const ['users', 'data', 'result', 'items', 'members']) {
        final value = decoded[key];
        if (value is List) {
          return value.whereType<Map<String, dynamic>>().toList();
        }
      }
    }

    throw const MemberDatabaseException('Member API response was not a user list.');
  }
}

class MemberDatabaseException implements Exception {
  const MemberDatabaseException(this.message);

  final String message;

  @override
  String toString() => message;
}
