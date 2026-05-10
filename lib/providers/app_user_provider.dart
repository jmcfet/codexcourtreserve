import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import 'auth_api_provider.dart';

class AppUserProvider extends ChangeNotifier {
  AppUserProvider({AuthApiProvider? authApiProvider})
      : _currentUser = const AppUser(
          name: 'Jordan Lee',
          email: 'jordan.lee@example.com',
          role: AppRole.user,
        ),
        _authApiProvider = authApiProvider ?? AuthApiProvider();

  AppUser _currentUser;
  final AuthApiProvider _authApiProvider;
  bool _isAuthenticating = false;
  String? _loginError;

  AppUser get currentUser => _currentUser;
  bool get isAuthenticating => _isAuthenticating;
  String? get loginError => _loginError;

  Future<bool> login({
    required String userName,
    required String password,
  }) async {
    final trimmedUserName = userName.trim();
    if (trimmedUserName.isEmpty || password.isEmpty) {
      _loginError = 'Enter a user name and password.';
      notifyListeners();
      return false;
    }

    _isAuthenticating = true;
    _loginError = null;
    notifyListeners();

    try {
      final token = await _authApiProvider.requestToken(
        userName: trimmedUserName,
        password: password,
      );
      _currentUser = _currentUser.copyWith(
        name: token.userName,
        email: token.email,
        role: token.role,
        accessToken: token.accessToken,
        tokenType: token.tokenType,
        tokenExpiresAt: token.expiresAt,
      );
      return true;
    } catch (error) {
      _loginError = error.toString();
      return false;
    } finally {
      _isAuthenticating = false;
      notifyListeners();
    }
  }

  void setRole(AppRole role) {
    if (_currentUser.role == role) {
      return;
    }
    _currentUser = _currentUser.copyWith(role: role);
    notifyListeners();
  }

  @override
  void dispose() {
    _authApiProvider.close();
    super.dispose();
  }
}
