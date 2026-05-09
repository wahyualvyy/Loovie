import 'package:loovie_app/core/models/work_log.dart';
import 'package:loovie_app/core/network/api_client.dart';

class WorkLogRepository {
  final ApiClient _apiClient;

  WorkLogRepository(this._apiClient);

  /// Get all work logs
  Future<List<WorkLog>> getWorkLogs(
      {DateTime? fromDate, DateTime? toDate}) async {
    final response = await _apiClient.dio.get(
      '/work-logs',
      queryParameters: {
        if (fromDate != null) 'from_date': fromDate.toIso8601String(),
        if (toDate != null) 'to_date': toDate.toIso8601String(),
      },
    );
    final data = response.data['data'] as List?;
    return (data ?? []).map((item) => WorkLog.fromJson(item)).toList();
  }

  /// Get single work log
  Future<WorkLog> getWorkLog(int id) async {
    final response = await _apiClient.dio.get('/work-logs/$id');
    return WorkLog.fromJson(response.data['data'] ?? response.data);
  }

  /// Create work log
  Future<WorkLog> createWorkLog({
    required String description,
    required DateTime startTime,
    DateTime? endTime,
    String? projectTag,
    DateTime? logDate,
  }) async {
    final response = await _apiClient.dio.post(
      '/work-logs',
      data: {
        'description': description,
        'start_time': startTime.toIso8601String(),
        if (endTime != null) 'end_time': endTime.toIso8601String(),
        if (projectTag != null) 'project_tag': projectTag,
        'log_date': (logDate ?? DateTime.now()).toIso8601String(),
      },
    );
    return WorkLog.fromJson(response.data['data'] ?? response.data);
  }

  /// Update work log
  Future<WorkLog> updateWorkLog(
    int id, {
    required String description,
    required DateTime startTime,
    DateTime? endTime,
    String? projectTag,
  }) async {
    final response = await _apiClient.dio.put(
      '/work-logs/$id',
      data: {
        'description': description,
        'start_time': startTime.toIso8601String(),
        if (endTime != null) 'end_time': endTime.toIso8601String(),
        if (projectTag != null) 'project_tag': projectTag,
      },
    );
    return WorkLog.fromJson(response.data['data'] ?? response.data);
  }

  /// Delete work log
  Future<void> deleteWorkLog(int id) async {
    await _apiClient.dio.delete('/work-logs/$id');
  }

  /// Get weekly summary
  Future<Map<String, dynamic>> getWeeklySummary(
      {required DateTime weekStart}) async {
    final response = await _apiClient.dio.get(
      '/work-logs/summary/weekly',
      queryParameters: {
        'week_start': weekStart.toIso8601String(),
      },
    );
    return response.data['data'] ?? {};
  }
}

