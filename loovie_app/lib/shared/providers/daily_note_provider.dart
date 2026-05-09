import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loovie_app/core/models/daily_note.dart';
import 'package:loovie_app/core/repositories/daily_note_repository.dart';
import 'package:loovie_app/shared/providers/auth_provider.dart';

final dailyNoteRepositoryProvider = Provider<DailyNoteRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return DailyNoteRepository(apiClient);
});

final dailyNotesProvider =
    FutureProvider.family<List<DailyNote>, DailyNoteFilter>(
        (ref, filter) async {
  final repo = ref.watch(dailyNoteRepositoryProvider);
  return repo.getDailyNotes(fromDate: filter.fromDate, toDate: filter.toDate);
});

final dailyNoteStateProvider =
    StateNotifierProvider<DailyNoteNotifier, DailyNoteState>((ref) {
  final repo = ref.watch(dailyNoteRepositoryProvider);
  return DailyNoteNotifier(repo);
});

class DailyNoteFilter {
  final DateTime? fromDate;
  final DateTime? toDate;

  DailyNoteFilter({
    this.fromDate,
    this.toDate,
  });
}

class DailyNoteState {
  final bool isLoading;
  final String? error;

  DailyNoteState({
    this.isLoading = false,
    this.error,
  });

  DailyNoteState copyWith({
    bool? isLoading,
    String? error,
  }) {
    return DailyNoteState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class DailyNoteNotifier extends StateNotifier<DailyNoteState> {
  final DailyNoteRepository _repo;

  DailyNoteNotifier(this._repo) : super(DailyNoteState());

  Future<void> createDailyNote({
    required String title,
    required String description,
    required List<Map<String, dynamic>> items,
    DateTime? noteDate,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.createDailyNote(
        title: title,
        description: description,
        items: items,
        noteDate: noteDate,
      );
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateDailyNote(
    int id, {
    required String title,
    required String description,
    required List<Map<String, dynamic>> items,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.updateDailyNote(
        id,
        title: title,
        description: description,
        items: items,
      );
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteDailyNote(int id) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.deleteDailyNote(id);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

