import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.initial;
  User? _user;
  String? _errorMessage;

  AuthStatus get status => _status;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  final _authService = AuthService();

  Future<void> checkAuth() async {
    final token = await ApiService.getToken();
    _status = token != null ? AuthStatus.authenticated : AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    final result = await _authService.login(email, password);
    if (result['success']) {
      _user = result['user'];
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    }
    _errorMessage = result['message'];
    _status = AuthStatus.error;
    notifyListeners();
    return false;
  }

  Future<bool> register(String name, String email, String password) async {
  _status = AuthStatus.loading;
  _errorMessage = null;
  notifyListeners();

  final result = await _authService.register(name, email, password);
  if (result['success']) {
    _user = result['user'];
    // Backend return token saat register, langsung masuk
    _status = AuthStatus.authenticated;
    notifyListeners();
    return true;
  }
  _errorMessage = result['message'];
  _status = AuthStatus.error;
  notifyListeners();
  return false;
}

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
