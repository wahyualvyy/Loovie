import 'package:loovie_app/core/models/daily_note.dart';
import 'package:loovie_app/core/network/api_client.dart';

class DailyNoteRepository {
  final ApiClient _apiClient;

  DailyNoteRepository(this._apiClient);

  /// Get all daily notes
  Future<List<DailyNote>> getDailyNotes(
      {DateTime? fromDate, DateTime? toDate}) async {
    final response = await _apiClient.dio.get(
      '/daily-notes',
      queryParameters: {
        if (fromDate != null) 'from_date': fromDate.toIso8601String(),
        if (toDate != null) 'to_date': toDate.toIso8601String(),
      },
    );
    final data = response.data['data'] as List?;
    return (data ?? []).map((item) => DailyNote.fromJson(item)).toList();
  }

  /// Get single daily note
  Future<DailyNote> getDailyNote(int id) async {
    final response = await _apiClient.dio.get('/daily-notes/$id');
    return DailyNote.fromJson(response.data['data'] ?? response.data);
  }

  /// Create daily note
  Future<DailyNote> createDailyNote({
    required String title,
    required String description,
    required List<Map<String, dynamic>> items,
    DateTime? noteDate,
  }) async {
    final response = await _apiClient.dio.post(
      '/daily-notes',
      data: {
        'title': title,
        'description': description,
        'items': items,
        'note_date': (noteDate ?? DateTime.now()).toIso8601String(),
      },
    );
    return DailyNote.fromJson(response.data['data'] ?? response.data);
  }

  /// Update daily note
  Future<DailyNote> updateDailyNote(
    int id, {
    required String title,
    required String description,
    required List<Map<String, dynamic>> items,
  }) async {
    final response = await _apiClient.dio.put(
      '/daily-notes/$id',
      data: {
        'title': title,
        'description': description,
        'items': items,
      },
    );
    return DailyNote.fromJson(response.data['data'] ?? response.data);
  }

  /// Delete daily note
  Future<void> deleteDailyNote(int id) async {
    await _apiClient.dio.delete('/daily-notes/$id');
  }

  /// Upload photo for daily note
  Future<String> uploadPhoto(int noteId, String filePath) async {
    // TODO: Implement multipart upload
    throw UnimplementedError();
  }
}

