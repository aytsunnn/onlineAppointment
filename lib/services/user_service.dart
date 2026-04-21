import '../utils/api_config.dart';
import '../models/user_model.dart';
import 'api_service.dart';

class UserService {
  Future<List<UserModel>> getMasters() async {
    try {
      final response = await ApiService.get(ApiConfig.masters);
      final data = ApiService.handleResponse(response) as List;

      return data.map((json) => UserModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }
}
