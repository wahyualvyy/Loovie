import 'package:loovie_app/core/network/api_client.dart';

class DashboardRepository {
  final ApiClient _apiClient;

  DashboardRepository(this._apiClient);

  /// Get dashboard summary (income, expense, balance)
  Future<Map<String, dynamic>> getSummary({required DateTime fromDate}) async {
    final response = await _apiClient.dio.get(
      '/dashboard/summary',
      queryParameters: {
        'from_date': fromDate.toIso8601String(),
      },
    );
    return response.data['data'] ?? {};
  }

  /// Get weekly comparison (this week vs last week)
  Future<Map<String, dynamic>> getWeeklyComparison() async {
    final response = await _apiClient.dio.get('/dashboard/weekly-comparison');
    return response.data['data'] ?? {};
  }

  /// Get category breakdown
  Future<List<Map<String, dynamic>>> getCategoryBreakdown({
    required DateTime fromDate,
    required DateTime toDate,
  }) async {
    final response = await _apiClient.dio.get(
      '/dashboard/category-breakdown',
      queryParameters: {
        'from_date': fromDate.toIso8601String(),
        'to_date': toDate.toIso8601String(),
      },
    );
    final data = response.data['data'] as List?;
    return (data ?? []).cast<Map<String, dynamic>>();
  }

  /// Get monthly trend
  Future<List<Map<String, dynamic>>> getMonthlyTrend({
    int? months = 6,
  }) async {
    final response = await _apiClient.dio.get(
      '/dashboard/monthly-trend',
      queryParameters: {
        'months': months,
      },
    );
    final data = response.data['data'] as List?;
    return (data ?? []).cast<Map<String, dynamic>>();
  }
}

