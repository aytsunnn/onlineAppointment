import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../utils/api_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class AuthService {
  Future<Map<String, dynamic>> signIn(String email, String password) async {
    try {
      debugPrint('🔐 AuthService: Attempting login for $email');
      debugPrint('🌐 API URL: ${ApiConfig.login}');

      final response = await ApiService.post(
        ApiConfig.login,
        {'email': email, 'password': password},
        includeAuth: false,
      );

      debugPrint('📡 Response status: ${response.statusCode}');
      debugPrint('📦 Response body: ${response.body}');

      final data = ApiService.handleResponse(response);

      if (data['token'] == null) {
        throw Exception('Токен не получен от сервера');
      }

      if (data['user'] == null) {
        throw Exception('Данные пользователя не получены от сервера');
      }

      // Save token
      await ApiService.saveToken(data['token']);
      debugPrint('✅ Token saved successfully');

      return {
        'user': UserModel.fromJson(data['user']),
        'token': data['token'],
      };
    } catch (e) {
      debugPrint('❌ AuthService signIn error: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
    String? phone,
  }) async {
    try {
      debugPrint('📝 AuthService: Attempting registration for $email');
      debugPrint('🌐 API URL: ${ApiConfig.register}');

      final response = await ApiService.post(
        ApiConfig.register,
        {
          'email': email,
          'password': password,
          'name': name,
          'role': role,
          'phone': phone,
        },
        includeAuth: false,
      );

      debugPrint('📡 Response status: ${response.statusCode}');
      debugPrint('📦 Response body: ${response.body}');

      final data = ApiService.handleResponse(response);

      if (data['token'] == null) {
        throw Exception('Токен не получен от сервера');
      }

      if (data['user'] == null) {
        throw Exception('Данные пользователя не получены от сервера');
      }

      // Save token
      await ApiService.saveToken(data['token']);
      debugPrint('✅ Token saved successfully');

      return {
        'user': UserModel.fromJson(data['user']),
        'token': data['token'],
      };
    } catch (e) {
      debugPrint('❌ AuthService signUp error: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    await ApiService.removeToken();
  }

  Future<UserModel?> getCurrentUser() async {
    try {
      final token = await ApiService.getToken();
      if (token == null) return null;

      final response = await ApiService.get(ApiConfig.currentUser);
      final data = ApiService.handleResponse(response);

      return UserModel.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  Future<bool> isLoggedIn() async {
    final token = await ApiService.getToken();
    return token != null;
  }
}
