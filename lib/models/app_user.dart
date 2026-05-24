enum AppRole { user, admin }

class AppUser {
  const AppUser({
    required this.name,
    required this.email,
    required this.role,
    this.accessToken,
    this.tokenType,
    this.tokenExpiresAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: _roleFromName(json['role']?.toString() ?? AppRole.user.name),
      accessToken: json['accessToken']?.toString(),
      tokenType: json['tokenType']?.toString(),
      tokenExpiresAt: json['tokenExpiresAt'] == null
          ? null
          : DateTime.parse(json['tokenExpiresAt'].toString()),
    );
  }

  final String name;
  final String email;
  final AppRole role;
  final String? accessToken;
  final String? tokenType;
  final DateTime? tokenExpiresAt;

  bool get isAdmin => role == AppRole.admin;
  bool get isAuthenticated => accessToken != null && accessToken!.isNotEmpty;

  AppUser copyWith({
    String? name,
    String? email,
    AppRole? role,
    String? accessToken,
    String? tokenType,
    DateTime? tokenExpiresAt,
  }) {
    return AppUser(
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      accessToken: accessToken ?? this.accessToken,
      tokenType: tokenType ?? this.tokenType,
      tokenExpiresAt: tokenExpiresAt ?? this.tokenExpiresAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'name': name,
      'email': email,
      'role': role.name,
      'accessToken': accessToken,
      'tokenType': tokenType,
      'tokenExpiresAt': tokenExpiresAt?.toIso8601String(),
    };
  }

  static AppRole _roleFromName(String name) {
    return AppRole.values.firstWhere(
      (role) => role.name == name,
      orElse: () => AppRole.user,
    );
  }
}
