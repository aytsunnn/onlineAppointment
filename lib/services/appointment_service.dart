import '../utils/api_config.dart';
import '../models/appointment_model.dart';
import 'api_service.dart';

class AppointmentService {
  Future<List<AppointmentModel>> getMyAppointments() async {
    try {
      final response = await ApiService.get(ApiConfig.myAppointments);
      final data = ApiService.handleResponse(response) as List;

      return data.map((json) => AppointmentModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<AppointmentModel> createAppointment({
    required String token,
    required int serviceId,
    required int masterId,
    required DateTime appointmentDate,
    String? notes,
  }) async {
    try {
      final response = await ApiService.post(
        ApiConfig.appointments,
        {
          'service_id': serviceId,
          'master_id': masterId,
          'appointment_date': appointmentDate.toIso8601String(),
          'notes': notes,
        },
      );

      final data = ApiService.handleResponse(response);
      return AppointmentModel.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<AppointmentModel> createAppointmentFromModel(
      AppointmentModel appointment) async {
    try {
      final response = await ApiService.post(
        ApiConfig.appointments,
        appointment.toJson(),
      );

      final data = ApiService.handleResponse(response);
      return AppointmentModel.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<AppointmentModel> updateAppointmentStatus(
      int id, String status) async {
    try {
      final response = await ApiService.patch(
        ApiConfig.appointmentStatus(id),
        {'status': status},
      );

      final data = ApiService.handleResponse(response);
      return AppointmentModel.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> cancelAppointment(int id) async {
    try {
      final response = await ApiService.delete(ApiConfig.cancelAppointment(id));
      ApiService.handleResponse(response);
    } catch (e) {
      rethrow;
    }
  }
}
