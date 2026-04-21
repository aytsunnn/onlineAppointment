import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _user;
  String? _token;
  bool _isLoading = true;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      _token = await ApiService.getToken();
      if (_token != null) {
        _user = await _authService.getCurrentUser();
      }
    } catch (e) {
      _user = null;
      _token = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    try {
      final result = await _authService.signIn(email, password);
      _user = result['user'];
      _token = result['token'];
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
    String? phone,
  }) async {
    try {
      final result = await _authService.signUp(
        email: email,
        password: password,
        name: name,
        role: role,
        phone: phone,
      );
      _user = result['user'];
      _token = result['token'];
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _token = null;
    notifyListeners();
  }
}
