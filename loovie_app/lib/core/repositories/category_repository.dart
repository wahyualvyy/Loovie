import 'package:loovie_app/core/models/category.dart';
import 'package:loovie_app/core/network/api_client.dart';

class CategoryRepository {
  final ApiClient _apiClient;

  CategoryRepository(this._apiClient);

  Future<List<Category>> getCategories() async {
    try {
      final response = await _apiClient.dio.get('/categories');
      final categories = (response.data['data'] as List)
          .map((json) => Category.fromJson(json as Map<String, dynamic>))
          .toList();
      return categories;
    } catch (e) {
      throw Exception('Failed to fetch categories: $e');
    }
  }

  Future<List<Category>> getCategoriesByType(String type) async {
    try {
      final response = await _apiClient.dio.get('/categories?type=$type');
      final categories = (response.data['data'] as List)
          .map((json) => Category.fromJson(json as Map<String, dynamic>))
          .toList();
      return categories;
    } catch (e) {
      throw Exception('Failed to fetch $type categories: $e');
    }
  }
}
