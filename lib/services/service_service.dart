import '../utils/api_config.dart';
import '../models/service_model.dart';
import 'api_service.dart';

class ServiceService {
  Future<List<ServiceModel>> getServices() async {
    try {
      final response =
          await ApiService.get(ApiConfig.services, includeAuth: false);
      final data = ApiService.handleResponse(response) as List;

      return data.map((json) => ServiceModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<ServiceModel> getServiceById(int id) async {
    try {
      final response =
          await ApiService.get(ApiConfig.serviceById(id), includeAuth: false);
      final data = ApiService.handleResponse(response);

      return ServiceModel.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<ServiceModel> addService(ServiceModel service) async {
    try {
      final response = await ApiService.post(
        ApiConfig.services,
        service.toJson(),
      );

      final data = ApiService.handleResponse(response);
      return ServiceModel.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<ServiceModel> updateService(int id, ServiceModel service) async {
    try {
      final response = await ApiService.put(
        ApiConfig.serviceById(id),
        service.toJson(),
      );

      final data = ApiService.handleResponse(response);
      return ServiceModel.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteService(int id) async {
    try {
      final response = await ApiService.delete(ApiConfig.serviceById(id));
      ApiService.handleResponse(response);
    } catch (e) {
      rethrow;
    }
  }
}
