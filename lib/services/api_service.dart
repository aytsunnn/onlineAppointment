import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/api_config.dart';

class ApiService {
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  static Future<Map<String, String>> getHeaders(
      {bool includeAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
    };

    if (includeAuth) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  static Future<http.Response> get(String url,
      {bool includeAuth = true}) async {
    final headers = await getHeaders(includeAuth: includeAuth);
    return await http.get(Uri.parse(url), headers: headers);
  }

  static Future<http.Response> post(String url, Map<String, dynamic> body,
      {bool includeAuth = true}) async {
    try {
      final headers = await getHeaders(includeAuth: includeAuth);
      debugPrint('🌐 POST Request to: $url');
      debugPrint('📤 Request body: ${jsonEncode(body)}');

      final response = await http
          .post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      )
          .timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Превышено время ожидания ответа от сервера');
        },
      );

      debugPrint('📥 Response status: ${response.statusCode}');
      return response;
    } on SocketException {
      throw Exception('Нет подключения к интернету. Проверьте соединение.');
    } on HttpException {
      throw Exception('Не удалось подключиться к серверу');
    } on FormatException {
      throw Exception('Неверный формат ответа от сервера');
    } catch (e) {
      debugPrint('❌ POST request error: $e');
      rethrow;
    }
  }

  static Future<http.Response> put(String url, Map<String, dynamic> body,
      {bool includeAuth = true}) async {
    final headers = await getHeaders(includeAuth: includeAuth);
    return await http.put(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );
  }

  static Future<http.Response> patch(String url, Map<String, dynamic> body,
      {bool includeAuth = true}) async {
    final headers = await getHeaders(includeAuth: includeAuth);
    return await http.patch(
      Uri.parse(url),
      headers: headers,
      body: jsonEncode(body),
    );
  }

  static Future<http.Response> delete(String url,
      {bool includeAuth = true}) async {
    final headers = await getHeaders(includeAuth: includeAuth);
    return await http.delete(Uri.parse(url), headers: headers);
  }

  static dynamic handleResponse(http.Response response) {
    debugPrint('🔍 Handling response with status: ${response.statusCode}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        debugPrint('⚠️ Empty response body');
        return null;
      }

      try {
        final decoded = jsonDecode(response.body);
        debugPrint('✅ Response decoded successfully');
        return decoded;
      } catch (e) {
        debugPrint('❌ Failed to decode response: $e');
        throw Exception('Ошибка обработки ответа сервера');
      }
    } else {
      debugPrint('❌ Error response: ${response.body}');

      try {
        final error = jsonDecode(response.body);
        final errorMessage =
            error['error']?['message'] ?? error['message'] ?? 'Ошибка сервера';
        throw Exception(errorMessage);
      } catch (e) {
        if (e is Exception && e.toString().contains('Exception:')) {
          rethrow;
        }
        throw Exception('Ошибка сервера (${response.statusCode})');
      }
    }
  }
}
