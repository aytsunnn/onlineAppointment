import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/time_slot.dart';
import '../utils/api_config.dart';
import 'api_service.dart';

class SlotService {
  // Получить доступные слоты для мастера на определенную дату
  static Future<List<String>> getAvailableSlots({
    required int masterId,
    required int serviceId,
    required DateTime date,
  }) async {
    try {
      final dateString = date.toIso8601String().split('T')[0];
      final url =
          '${ApiConfig.baseUrl}/slots/available?master_id=$masterId&service_id=$serviceId&date=$dateString';

      debugPrint('🔍 Fetching available slots from: $url');

      final response = await ApiService.get(url);
      final data = ApiService.handleResponse(response);

      if (data != null && data['slots'] != null) {
        final slots =
            (data['slots'] as List).map((slot) => slot.toString()).toList();
        debugPrint('✅ Found ${slots.length} available slots');
        return slots;
      }

      return [];
    } catch (e) {
      debugPrint('❌ Error fetching available slots: $e');
      rethrow;
    }
  }

  // Получить расписание мастера
  static Future<List<Map<String, dynamic>>> getMasterSchedule(
      int masterId) async {
    try {
      final url = '${ApiConfig.baseUrl}/slots/schedule/$masterId';

      debugPrint('🔍 Fetching master schedule from: $url');

      final response = await ApiService.get(url);
      final data = ApiService.handleResponse(response);

      if (data != null && data is List) {
        return List<Map<String, dynamic>>.from(data);
      }

      return [];
    } catch (e) {
      debugPrint('❌ Error fetching master schedule: $e');
      rethrow;
    }
  }

  // Создать или обновить расписание мастера
  static Future<Map<String, dynamic>> createOrUpdateSchedule({
    required int masterId,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    bool isActive = true,
  }) async {
    try {
      final url = '${ApiConfig.baseUrl}/slots/schedule';

      final body = {
        'master_id': masterId,
        'day_of_week': dayOfWeek,
        'start_time': startTime,
        'end_time': endTime,
        'is_active': isActive,
      };

      debugPrint('📤 Creating/updating schedule: $body');

      final response = await ApiService.post(url, body);
      final data = ApiService.handleResponse(response);

      debugPrint('✅ Schedule created/updated successfully');
      return data;
    } catch (e) {
      debugPrint('❌ Error creating/updating schedule: $e');
      rethrow;
    }
  }

  // Добавить перерыв/выходной для мастера
  static Future<Map<String, dynamic>> createBreak({
    required int masterId,
    required DateTime breakDate,
    required String startTime,
    required String endTime,
    String? reason,
  }) async {
    try {
      final url = '${ApiConfig.baseUrl}/slots/breaks';

      final body = {
        'master_id': masterId,
        'break_date': breakDate.toIso8601String().split('T')[0],
        'start_time': startTime,
        'end_time': endTime,
        if (reason != null) 'reason': reason,
      };

      debugPrint('📤 Creating break: $body');

      final response = await ApiService.post(url, body);
      final data = ApiService.handleResponse(response);

      debugPrint('✅ Break created successfully');
      return data;
    } catch (e) {
      debugPrint('❌ Error creating break: $e');
      rethrow;
    }
  }

  // Получить услуги мастера
  static Future<List<Map<String, dynamic>>> getMasterServices(
      int masterId) async {
    try {
      final url = '${ApiConfig.baseUrl}/slots/master-services/$masterId';

      debugPrint('🔍 Fetching master services from: $url');

      final response = await ApiService.get(url);
      final data = ApiService.handleResponse(response);

      if (data != null && data is List) {
        return List<Map<String, dynamic>>.from(data);
      }

      return [];
    } catch (e) {
      debugPrint('❌ Error fetching master services: $e');
      rethrow;
    }
  }

  // Добавить услугу мастеру
  static Future<Map<String, dynamic>> addServiceToMaster({
    required int masterId,
    required int serviceId,
  }) async {
    try {
      final url = '${ApiConfig.baseUrl}/slots/master-services';

      final body = {
        'master_id': masterId,
        'service_id': serviceId,
      };

      debugPrint('📤 Adding service to master: $body');

      final response = await ApiService.post(url, body);
      final data = ApiService.handleResponse(response);

      debugPrint('✅ Service added to master successfully');
      return data;
    } catch (e) {
      debugPrint('❌ Error adding service to master: $e');
      rethrow;
    }
  }

  // Получить мастеров по услуге
  static Future<List<Map<String, dynamic>>> getMastersByService(
      int serviceId) async {
    try {
      final url = '${ApiConfig.baseUrl}/slots/masters-by-service/$serviceId';

      debugPrint('🔍 Fetching masters by service from: $url');

      final response = await ApiService.get(url);
      final data = ApiService.handleResponse(response);

      if (data != null && data is List) {
        return List<Map<String, dynamic>>.from(data);
      }

      return [];
    } catch (e) {
      debugPrint('❌ Error fetching masters by service: $e');
      rethrow;
    }
  }

  // Преобразовать строку времени в DateTime для конкретной даты
  static DateTime parseTimeSlot(DateTime date, String timeSlot) {
    final parts = timeSlot.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    return DateTime(date.year, date.month, date.day, hour, minute);
  }
}
