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
}
