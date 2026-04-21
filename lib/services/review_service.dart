import '../utils/api_config.dart';
import '../models/review_model.dart';
import 'api_service.dart';

class ReviewService {
  Future<List<ReviewModel>> getReviewsByMaster(int masterId) async {
    try {
      final response = await ApiService.get(
        ApiConfig.reviewsByMaster(masterId),
        includeAuth: false,
      );
      final data = ApiService.handleResponse(response) as List;

      return data.map((json) => ReviewModel.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getMasterRating(int masterId) async {
    try {
      final response = await ApiService.get(
        ApiConfig.masterRating(masterId),
        includeAuth: false,
      );

      return ApiService.handleResponse(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<ReviewModel> addReview(ReviewModel review) async {
    try {
      final response = await ApiService.post(
        ApiConfig.reviews,
        review.toJson(),
      );

      final data = ApiService.handleResponse(response);
      return ReviewModel.fromJson(data);
    } catch (e) {
      rethrow;
    }
  }
}
